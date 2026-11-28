-- DML: load dimensions from staging.
-- NOT EXISTS prevents duplicate business keys when the pipeline is rerun.

INSERT INTO dw.dim_customer
SELECT
    ROW_NUMBER() OVER (ORDER BY customer_id)
      + COALESCE((SELECT MAX(customer_key) FROM dw.dim_customer), 0) AS customer_key,
    customer_id, full_name, country, CAST(signup_date AS DATE)
FROM stg.customers s
WHERE NOT EXISTS (
    SELECT 1 FROM dw.dim_customer d WHERE d.customer_id = s.customer_id
);

INSERT INTO dw.dim_account
SELECT
    ROW_NUMBER() OVER (ORDER BY account_id)
      + COALESCE((SELECT MAX(account_key) FROM dw.dim_account), 0) AS account_key,
    account_id, customer_id, account_type, CAST(opened_date AS DATE)
FROM stg.accounts s
WHERE NOT EXISTS (
    SELECT 1 FROM dw.dim_account d WHERE d.account_id = s.account_id
);

INSERT INTO dw.dim_stock
SELECT
    ROW_NUMBER() OVER (ORDER BY symbol)
      + COALESCE((SELECT MAX(stock_key) FROM dw.dim_stock), 0) AS stock_key,
    symbol, company_name, exchange, sector
FROM stg.stocks s
WHERE NOT EXISTS (
    SELECT 1 FROM dw.dim_stock d WHERE d.symbol = s.symbol
);

-- Build a date dimension from the dates present in staged trades.
INSERT INTO dw.dim_date
WITH distinct_dates AS (
    SELECT DISTINCT CAST(executed_at AS DATE) AS full_date
    FROM stg.trades
    WHERE executed_at IS NOT NULL
),
new_dates AS (
    SELECT full_date
    FROM distinct_dates s
    WHERE NOT EXISTS (
        SELECT 1 FROM dw.dim_date d WHERE d.full_date = s.full_date
    )
)
SELECT
    CAST(STRFTIME(full_date, '%Y%m%d') AS INTEGER) AS date_key,
    full_date,
    EXTRACT(YEAR FROM full_date)::INTEGER,
    EXTRACT(MONTH FROM full_date)::INTEGER,
    EXTRACT(DAY FROM full_date)::INTEGER,
    EXTRACT(QUARTER FROM full_date)::INTEGER,
    STRFTIME(full_date, '%A')
FROM new_dates;

-- Load only executed trades. Resolve source business keys to warehouse surrogate keys.
INSERT INTO dw.fact_trade
WITH prepared_trades AS (
    SELECT
        t.trade_id,
        c.customer_key,
        a.account_key,
        s.stock_key,
        d.date_key,
        UPPER(t.side) AS side,
        CAST(t.quantity AS BIGINT) AS quantity,
        CAST(t.price AS DECIMAL(18, 4)) AS price,
        CAST(t.commission AS DECIMAL(18, 4)) AS commission,
        CAST(t.executed_at AS TIMESTAMP) AS executed_at
    FROM stg.trades t
    JOIN dw.dim_customer c ON t.customer_id = c.customer_id
    JOIN dw.dim_account a ON t.account_id = a.account_id
    JOIN dw.dim_stock s ON t.symbol = s.symbol
    JOIN dw.dim_date d ON CAST(t.executed_at AS DATE) = d.full_date
    WHERE UPPER(t.status) = 'EXECUTED'
      AND TRY_CAST(t.quantity AS BIGINT) > 0
      AND TRY_CAST(t.price AS DECIMAL(18, 4)) > 0
)
SELECT *
FROM prepared_trades p
WHERE NOT EXISTS (
    SELECT 1 FROM dw.fact_trade f WHERE f.trade_id = p.trade_id
);
