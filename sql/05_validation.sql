-- Validation queries. A healthy run should return zero for the first checks.
SELECT 'duplicate_trade_ids' AS check_name, COUNT(*) AS failures
FROM (
    SELECT trade_id
    FROM dw.fact_trade
    GROUP BY trade_id
    HAVING COUNT(*) > 1
);

SELECT 'invalid_trade_measures' AS check_name, COUNT(*) AS failures
FROM dw.fact_trade
WHERE quantity <= 0 OR price <= 0 OR commission < 0;

SELECT 'orphaned_dimension_keys' AS check_name, COUNT(*) AS failures
FROM dw.fact_trade f
LEFT JOIN dw.dim_customer c ON f.customer_key = c.customer_key
LEFT JOIN dw.dim_account a ON f.account_key = a.account_key
LEFT JOIN dw.dim_stock s ON f.stock_key = s.stock_key
LEFT JOIN dw.dim_date d ON f.date_key = d.date_key
WHERE c.customer_key IS NULL
   OR a.account_key IS NULL
   OR s.stock_key IS NULL
   OR d.date_key IS NULL;

SELECT 'warehouse_trade_count' AS metric, COUNT(*) AS value
FROM dw.fact_trade;

SELECT 'daily_mart_row_count' AS metric, COUNT(*) AS value
FROM mart.daily_trading;
