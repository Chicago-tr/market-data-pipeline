DECLARE @Ticker VARCHAR(20) = 'AAPL';
DECLARE @StartDate DATE = '2024-01-01';
DECLARE @EndDate   DATE = '2024-12-31';

SELECT
    c.calendar_date,
    c.day_name,
    c.is_trading_day
FROM dbo.dim_calendar c
LEFT JOIN dbo.fact_price_bar p
    ON p.trade_date = c.calendar_date
LEFT JOIN dbo.dim_symbol s
    ON s.symbol_id = p.symbol_id
    AND s.ticker = @Ticker
WHERE c.calendar_date BETWEEN @StartDate AND @EndDate
  AND c.is_trading_day = 1
  AND s.symbol_id IS NULL
ORDER BY c.calendar_date;