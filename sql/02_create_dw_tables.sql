-- DDL: warehouse tables.
-- Dimension keys are warehouse-generated surrogate keys.
CREATE TABLE IF NOT EXISTS dw.dim_customer (
    customer_key BIGINT PRIMARY KEY,
    customer_id VARCHAR UNIQUE,
    full_name VARCHAR,
    country VARCHAR,
    signup_date DATE
);

CREATE TABLE IF NOT EXISTS dw.dim_account (
    account_key BIGINT PRIMARY KEY,
    account_id VARCHAR UNIQUE,
    customer_id VARCHAR,
    account_type VARCHAR,
    opened_date DATE
);

CREATE TABLE IF NOT EXISTS dw.dim_stock (
    stock_key BIGINT PRIMARY KEY,
    symbol VARCHAR UNIQUE,
    company_name VARCHAR,
    exchange VARCHAR,
    sector VARCHAR
);

CREATE TABLE IF NOT EXISTS dw.dim_date (
    date_key INTEGER PRIMARY KEY,
    full_date DATE UNIQUE,
    year INTEGER,
    month INTEGER,
    day INTEGER,
    quarter INTEGER,
    day_name VARCHAR
);

-- Grain: exactly one row per executed trade.
CREATE TABLE IF NOT EXISTS dw.fact_trade (
    trade_id VARCHAR PRIMARY KEY,
    customer_key BIGINT,
    account_key BIGINT,
    stock_key BIGINT,
    date_key INTEGER,
    side VARCHAR,
    quantity BIGINT,
    price DECIMAL(18, 4),
    commission DECIMAL(18, 4),
    executed_at TIMESTAMP
);
