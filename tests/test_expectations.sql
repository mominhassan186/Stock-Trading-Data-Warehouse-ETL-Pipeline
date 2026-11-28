-- Run after the pipeline. Each query should return the expected result.
-- 1. No duplicate trade identifiers.
SELECT COUNT(*) = COUNT(DISTINCT trade_id) AS no_duplicate_trade_ids
FROM dw.fact_trade;

-- 2. All warehouse fact rows are executed trades (the staging status is not retained
-- in the fact table; the load filter is in sql/03_load_dw.sql).
-- 3. Measures are valid.
SELECT COUNT(*) = 0 AS all_trade_measures_valid
FROM dw.fact_trade
WHERE quantity <= 0 OR price <= 0 OR commission < 0;

-- 4. Mart gross traded value should reconcile to the warehouse.
SELECT
    (SELECT SUM(quantity * price) FROM dw.fact_trade)
    =
    (SELECT SUM(gross_traded_value) FROM mart.daily_trading)
    AS daily_mart_reconciles_to_fact;
