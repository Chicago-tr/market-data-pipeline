-- Daily returns for one symbol (AAPL in this case)
SELECT
    ticker,
    trade_date,
    close_price,
    previous_close_price,
    daily_return,
FROM dbo.vw_price_returns
WHERE ticker = 'AAPL'
ORDER BY trade_date;


-- Moving averages for one symbol (AAPL again)
SELECT
    ticker,
    trade_date,
    close_price,
    ma_5_day,
    ma_20_day
FROM dbo.vw_price_moving_averages
WHERE ticker = 'AAPL'
ORDER BY trade_date;

-- Highest volume days in dataset
SELECT TOP 10
    s.ticker,
    p.trade_date,
    p.volume
FROM dbo.fact_price_bar p
INNER JOIN dbo.dim_symbol s
    ON s.symbol_id = p.symbol_id
ORDER BY p.volume DESC;


-- Number rows for a symbol (AAPL) by date
SELECT
    ROW_NUMBER() OVER (
        PARTITION BY p.symbol_id
        ORDER BY p.trade_date
    ) AS row_num,
    s.ticker,
    p.trade_date,
    p.close_price
FROM dbo.fact_price_bar p
INNER JOIN dbo.dim_symbol s
    ON s.symbol_id = p.symbol_id
WHERE s.ticker = 'AAPL'
ORDER BY p.trade_date;