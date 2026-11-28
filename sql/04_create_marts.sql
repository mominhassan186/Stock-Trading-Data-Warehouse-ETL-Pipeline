-- Data marts: rebuildable analytical tables.
CREATE OR REPLACE TABLE mart.daily_trading AS
SELECT
    d.full_date AS trade_date,
    s.symbol,
    s.company_name,
    COUNT(*) AS trade_count,
    SUM(f.quantity) AS shares_traded,
    SUM(f.quantity * f.price) AS gross_traded_value,
    SUM(f.commission) AS total_commission
FROM dw.fact_trade f
JOIN dw.dim_date d ON f.date_key = d.date_key
JOIN dw.dim_stock s ON f.stock_key = s.stock_key
GROUP BY d.full_date, s.symbol, s.company_name;

CREATE OR REPLACE TABLE mart.customer_activity AS
SELECT
    c.customer_id,
    c.full_name,
    c.country,
    COUNT(*) AS trade_count,
    SUM(f.quantity) AS shares_traded,
    SUM(f.quantity * f.price) AS gross_traded_value,
    SUM(f.commission) AS total_commission
FROM dw.fact_trade f
JOIN dw.dim_customer c ON f.customer_key = c.customer_key
GROUP BY c.customer_id, c.full_name, c.country;

CREATE OR REPLACE TABLE mart.stock_performance AS
SELECT
    s.symbol,
    s.company_name,
    s.exchange,
    s.sector,
    COUNT(*) AS trade_count,
    SUM(f.quantity) AS shares_traded,
    SUM(f.quantity * f.price) AS gross_traded_value,
    SUM(f.commission) AS total_commission
FROM dw.fact_trade f
JOIN dw.dim_stock s ON f.stock_key = s.stock_key
GROUP BY s.symbol, s.company_name, s.exchange, s.sector;
