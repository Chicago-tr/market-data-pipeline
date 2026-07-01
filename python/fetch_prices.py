import pandas as pd
import requests
from pathlib import Path
from io import StringIO

API_KEY = "YOUR_API_KEY"
SYMBOLS = ["AAPL"]

out = []

for symbol in SYMBOLS:
    url = "https://www.alphavantage.co/query"
    params = {
        "function": "TIME_SERIES_DAILY",
        "symbol": symbol,
        "outputsize": "compact",
        "apikey": API_KEY,
        "datatype": "csv",
    }

    r = requests.get(url, params=params, timeout=30)
    r.raise_for_status()

    if "Thank you for using Alpha Vantage" in r.text or "premium endpoint" in r.text.lower():
        raise RuntimeError(f"Alpha Vantage returned an error for {symbol}:\n{r.text}")

    df = pd.read_csv(StringIO(r.text))
    df["ticker"] = symbol
    out.append(df)

final_df = pd.concat(out, ignore_index=True)
Path("data/raw").mkdir(parents=True, exist_ok=True)
final_df.to_csv("data/raw/prices_raw.csv", index=False)
print("Saved data/raw/prices_raw.csv")