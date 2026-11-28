# Stock Trading Data Warehouse & ETL Pipeline

A hands-on learning project inspired by the methodology used in Lukas's Data Engineering Bootcamp. The business domain is stock trading rather than job postings.

## What this project does

It takes raw CSV files about customers, accounts, stocks and executed trades, loads them into a staging layer, transforms them into a dimensional data warehouse, and creates analytical data marts.

**Pipeline:** Raw CSV → Staging → Star-schema warehouse → Data marts → SQL analysis

## Technology

- Python: pipeline orchestration, file handling and validation
- DuckDB: local analytical database (`stock_trading.duckdb`)
- SQL: DDL, DML, dimensional modelling, transformations and marts
- Pandas: optional inspection of generated data
- Git/GitHub: version control

## Project structure

```text
stock-trading-data-warehouse/
├── data/
│   └── raw/                  # Small synthetic CSV files for practice
├── docs/
│   └── DATA_DICTIONARY.md
├── scripts/
│   ├── generate_data.py      # Rebuild synthetic input CSVs
│   └── run_pipeline.py       # Master pipeline runner
├── sql/
│   ├── 01_create_schemas.sql
│   ├── 02_create_dw_tables.sql
│   ├── 03_load_dw.sql
│   ├── 04_create_marts.sql
│   └── 05_validation.sql
├── tests/
│   └── test_expectations.sql
├── requirements.txt
├── .gitignore
└── README.md
```

## 1. Setup

Open this folder in VS Code. In the terminal, run:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

On Windows PowerShell, activate with:

```powershell
.venv\Scripts\Activate.ps1
```

## 2. Run the pipeline

The zip already includes small sample CSVs. Run:

```bash
python scripts/run_pipeline.py
```

The runner executes the SQL scripts in order and creates `stock_trading.duckdb` in the project root.

To regenerate the synthetic source files first:

```bash
python scripts/generate_data.py
python scripts/run_pipeline.py
```

The sample data is fictional and is not real brokerage or market data.

## 3. Understand the layers

### Raw files
The CSV files represent source-system extracts. We deliberately keep them as source data and do not edit them during warehouse transformations.

### Staging (`stg`)
Staging tables are close to the source format. They provide a landing area where we can inspect incoming records before loading the warehouse.

### Data warehouse (`dw`)
The warehouse uses a star-schema style model:

- `dim_customer`: one row per customer
- `dim_account`: one row per trading account
- `dim_stock`: one row per listed stock
- `dim_date`: one row per calendar date
- `fact_trade`: one row per executed trade

**Fact table grain:** one row represents one executed trade. This grain is the central modelling decision. A trade with status `CANCELLED` is not loaded into `fact_trade`.

### Data marts (`mart`)
- `daily_trading`: trade count, shares traded, gross traded value and commissions by day and stock
- `customer_activity`: trading activity by customer
- `stock_performance`: trading activity by stock

## 4. Important learning concepts

| Concept | Where to study it |
|---|---|
| DDL (`CREATE SCHEMA`, `CREATE TABLE`) | `sql/01` and `sql/02` |
| DML (`INSERT INTO ... SELECT`) | `sql/03` |
| Staging / raw layer | `scripts/run_pipeline.py` |
| Star schema / grain | `sql/02` and `docs/DATA_DICTIONARY.md` |
| Surrogate keys | Dimension table definitions |
| CTEs | `sql/03` and `sql/04` |
| Aggregations / data marts | `sql/04` |
| Idempotency | `NOT EXISTS` in `sql/03`; marts use `CREATE OR REPLACE` |
| Data quality checks | `sql/05` and `tests/` |
| Orchestration | `scripts/run_pipeline.py` |

## 5. Re-running and incremental loading

The pipeline is designed to be safe to rerun with the same source files:

- Staging tables are replaced from the current CSV extracts.
- Dimension records are inserted only when their business key is not already present.
- `fact_trade` inserts only trade IDs that do not already exist.
- Marts are rebuilt from the warehouse.

This is a simple incremental pattern for learning. It does not yet handle source corrections, deletes, late-arriving dimensions, or full SCD Type 2 history. Those are useful future enhancements.

To practise incremental loading:
1. Run the pipeline once.
2. Add a new, valid row to `data/raw/trades.csv` with a unique `trade_id`.
3. Run the pipeline again.
4. Query `dw.fact_trade` and confirm the new trade appears once.
5. Run it a third time and confirm it is still present only once.

## 6. Useful queries

Open DuckDB from Python:

```python
import duckdb

con = duckdb.connect("stock_trading.duckdb")
print(con.sql("SELECT * FROM mart.daily_trading ORDER BY trade_date").df())
```

Or run these queries in a Python file or DuckDB SQL client:

```sql
-- Total executed trades
SELECT COUNT(*) FROM dw.fact_trade;

-- Trading value by stock
SELECT
    s.symbol,
    SUM(f.quantity * f.price) AS gross_traded_value
FROM dw.fact_trade AS f
JOIN dw.dim_stock AS s ON f.stock_key = s.stock_key
GROUP BY s.symbol
ORDER BY gross_traded_value DESC;

-- Daily trading activity
SELECT *
FROM mart.daily_trading
ORDER BY trade_date, symbol;
```

## 7. Suggested practice tasks

Do not just read the finished code. Try to explain each SQL statement in your own words.

1. Change the sample data generator to create 1,000 trades.
2. Add a `sector` column to `dim_stock` and include it in a mart.
3. Create a `monthly_trading` mart using `DATE_TRUNC`.
4. Add a data quality check for negative trade quantity or price.
5. Add an `order` source file and model order lifecycle separately from executed trades.
6. Add a Python log file with pipeline start time, end time and row counts.
7. Implement SCD Type 2 for customer address changes.
8. Add a proper date dimension with month, quarter, year and weekday attributes.

## 8. Important notes

This is a portfolio-grade learning foundation, not a production brokerage platform. It uses synthetic data, a local DuckDB file and a deliberately small architecture. A real trading system would need stronger security, access controls, auditability, source reconciliation, monitoring, orchestration, schema evolution and carefully defined financial controls.

**Recommended learning workflow:** Read one SQL file at a time, predict what it will do, run the pipeline, inspect the tables, and then modify the code yourself.
# Stock-Trading-Data-Warehouse-ETL-Pipeline
