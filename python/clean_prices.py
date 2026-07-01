import pandas as pd
from pathlib import Path

RAW_FILE = Path("data/raw/prices_raw.csv")
CLEAN_FILE = Path("data/processed/prices_clean.csv")

def clean_prices():
    df = pd.read_csv(RAW_FILE)

    df.columns = [c.strip().lower().replace(" ", "_") for c in df.columns]
    # Converts column names from Alpha Vantage to database names
    rename_map = {
        "timestamp": "trade_date",
        "open": "open_price",
        "high": "high_price",
        "low": "low_price",
        "close": "close_price",
        "volume": "volume",
    }
    df = df.rename(columns=rename_map)

    expected = ["ticker", "trade_date", "open_price", "high_price", "low_price", "close_price", "volume"]
    df = df[[c for c in expected if c in df.columns]]

    df["trade_date"] = pd.to_datetime(df["trade_date"], errors="coerce").dt.date

    numeric_cols = ["open_price", "high_price", "low_price", "close_price", "volume"]
    for col in numeric_cols:
        if col in df.columns:
            df[col] = pd.to_numeric(df[col], errors="coerce")

    df = df.dropna(subset=["ticker", "trade_date", "close_price"])
    df = df[df["close_price"] >= 0]

    CLEAN_FILE.parent.mkdir(parents=True, exist_ok=True)
    df.to_csv(CLEAN_FILE, index=False)

if __name__ == "__main__":
    clean_prices()