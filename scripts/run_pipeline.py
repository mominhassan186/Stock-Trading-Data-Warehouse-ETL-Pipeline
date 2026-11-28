"""Master runner: load raw CSVs into staging, then execute SQL transformations."""
from pathlib import Path
import duckdb

ROOT = Path(__file__).resolve().parents[1]
DB_PATH = ROOT / "stock_trading.duckdb"
RAW_DIR = ROOT / "data" / "raw"

SOURCE_FILES = {
    "customers": "customers.csv",
    "accounts": "accounts.csv",
    "stocks": "stocks.csv",
    "trades": "trades.csv",
}

SQL_STEPS = [
    "01_create_schemas.sql",
    "02_create_dw_tables.sql",
    "03_load_dw.sql",
    "04_create_marts.sql",
]


def load_staging(con: duckdb.DuckDBPyConnection) -> None:
    """Replace staging tables with the latest source CSV extracts."""
    for table_name, file_name in SOURCE_FILES.items():
        csv_path = RAW_DIR / file_name
        if not csv_path.exists():
            raise FileNotFoundError(
                f"Missing source file: {csv_path}. "
                "Run `python scripts/generate_data.py` first."
            )
        # read_csv_auto infers source column types. Staging is a landing layer.
        con.execute(
            f"CREATE OR REPLACE TABLE stg.{table_name} AS "
            "SELECT * FROM read_csv_auto(?)",
            [str(csv_path)],
        )
        count = con.execute(f"SELECT COUNT(*) FROM stg.{table_name}").fetchone()[0]
        print(f"  Loaded stg.{table_name}: {count} rows")


def execute_sql_steps(con: duckdb.DuckDBPyConnection) -> None:
    for file_name in SQL_STEPS:
        sql_path = ROOT / "sql" / file_name
        print(f"Running {file_name} ...")
        con.execute(sql_path.read_text(encoding="utf-8"))


def print_summary(con: duckdb.DuckDBPyConnection) -> None:
    print("\nPipeline summary")
    for table in ["dw.fact_trade", "mart.daily_trading",
                  "mart.customer_activity", "mart.stock_performance"]:
        count = con.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
        print(f"  {table}: {count} rows")

    print("\nTop stocks by gross traded value:")
    result = con.execute("""
        SELECT symbol, gross_traded_value
        FROM mart.stock_performance
        ORDER BY gross_traded_value DESC
        LIMIT 5
    """).df()
    print(result.to_string(index=False))


def main() -> None:
    print(f"Connecting to {DB_PATH.name}")
    con = duckdb.connect(str(DB_PATH))
    try:
        con.execute((ROOT / "sql" / "01_create_schemas.sql").read_text(encoding="utf-8"))
        print("Loading raw CSV files into staging...")
        load_staging(con)
        execute_sql_steps(con)
        print_summary(con)
        print("\nPipeline completed.")
    finally:
        con.close()


if __name__ == "__main__":
    main()
