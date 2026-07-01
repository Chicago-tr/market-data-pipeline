import pandas as pd
import pyodbc

df = pd.read_csv("data/processed/prices_clean.csv")
df["trade_date"] = pd.to_datetime(df["trade_date"]).dt.date

conn = pyodbc.connect(
    "DRIVER={ODBC Driver 18 for SQL Server};"
    "SERVER=127.0.0.1,1433;"
    "DATABASE=MarketData;"
    "UID=sa;"
    "PWD=ExamplePass123;"
    "TrustServerCertificate=yes;"
)

cursor = conn.cursor()
cursor.execute("TRUNCATE TABLE dbo.stg_price_raw;")
conn.commit()

rows = df[["ticker", "trade_date", "open_price", "high_price", "low_price", "close_price", "volume"]].itertuples(index=False, name=None)

insert_sql = """
INSERT INTO dbo.stg_price_raw
(ticker, trade_date, open_price, high_price, low_price, close_price, volume, source_file)
VALUES (?, ?, ?, ?, ?, ?, ?, ?)
"""

batch = []
for row in rows:
    batch.append((*row, "prices_clean.csv"))
    if len(batch) >= 1000:
        cursor.executemany(insert_sql, batch)
        conn.commit()
        batch = []

if batch:
    cursor.executemany(insert_sql, batch)
    conn.commit()

cursor.close()
conn.close()
print("Loaded prices_clean.csv into dbo.stg_price_raw")