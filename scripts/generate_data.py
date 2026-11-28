"""Generate small, fictional CSV source extracts for the learning project."""
from pathlib import Path
import csv
import random
from datetime import datetime, timedelta

ROOT = Path(__file__).resolve().parents[1]
RAW_DIR = ROOT / "data" / "raw"
RAW_DIR.mkdir(parents=True, exist_ok=True)
random.seed(42)


def write_csv(filename, rows):
    path = RAW_DIR / filename
    with path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        writer.writeheader()
        writer.writerows(rows)
    print(f"Wrote {len(rows)} rows -> {path.relative_to(ROOT)}")


customers = [
    {"customer_id": f"C{i:03}", "full_name": name, "country": country,
     "signup_date": (datetime(2023, 1, 1) + timedelta(days=i * 13)).date().isoformat()}
    for i, (name, country) in enumerate([
        ("Ayesha Khan", "Pakistan"), ("Hamza Ali", "Pakistan"),
        ("Sara Ahmed", "UAE"), ("Daniel Smith", "USA"),
        ("Maya Chen", "Singapore"), ("Omar Hassan", "UAE"),
        ("Noah Williams", "UK"), ("Zara Malik", "Pakistan"),
    ], start=1)
]

accounts = [
    {"account_id": f"A{i:03}", "customer_id": customers[i-1]["customer_id"],
     "account_type": "CASH" if i % 2 else "MARGIN",
     "opened_date": (datetime(2023, 2, 1) + timedelta(days=i * 9)).date().isoformat()}
    for i in range(1, 9)
]

stocks = [
    {"symbol": "AAPL", "company_name": "Apple Inc.", "exchange": "NASDAQ", "sector": "Technology"},
    {"symbol": "MSFT", "company_name": "Microsoft Corporation", "exchange": "NASDAQ", "sector": "Technology"},
    {"symbol": "NVDA", "company_name": "NVIDIA Corporation", "exchange": "NASDAQ", "sector": "Technology"},
    {"symbol": "AMZN", "company_name": "Amazon.com Inc.", "exchange": "NASDAQ", "sector": "Consumer Discretionary"},
    {"symbol": "JPM", "company_name": "JPMorgan Chase & Co.", "exchange": "NYSE", "sector": "Financials"},
]

trades = []
start = datetime(2025, 1, 1, 9, 30)
prices = {"AAPL": 225.0, "MSFT": 420.0, "NVDA": 135.0, "AMZN": 220.0, "JPM": 245.0}
symbols = list(prices)
for i in range(1, 61):
    customer_num = random.randint(1, 8)
    symbol = random.choice(symbols)
    quantity = random.choice([1, 2, 5, 10, 15, 20, 50])
    price = round(prices[symbol] * random.uniform(0.985, 1.015), 2)
    executed_at = start + timedelta(days=random.randint(0, 29), minutes=random.randint(0, 390))
    status = "CANCELLED" if i % 13 == 0 else "EXECUTED"
    trades.append({
        "trade_id": f"T{i:05}",
        "account_id": f"A{customer_num:03}",
        "customer_id": f"C{customer_num:03}",
        "symbol": symbol,
        "side": random.choice(["BUY", "SELL"]),
        "quantity": quantity,
        "price": price,
        "commission": round(max(0.50, quantity * price * 0.0005), 2),
        "executed_at": executed_at.isoformat(sep=" "),
        "status": status,
    })

write_csv("customers.csv", customers)
write_csv("accounts.csv", accounts)
write_csv("stocks.csv", stocks)
write_csv("trades.csv", trades)
