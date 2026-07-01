CREATE OR ALTER VIEW dbo.vw_price_moving_averages
AS
SELECT
    s.ticker,
    p.trade_date,
    p.close_price,
    AVG(p.close_price) OVER (
        PARTITION BY p.symbol_id
        ORDER BY p.trade_date
        ROWS BETWEEN 4 PRECEDING AND CURRENT ROW
    ) AS ma_5_day,
    AVG(p.close_price) OVER (
        PARTITION BY p.symbol_id
        ORDER BY p.trade_date
        ROWS BETWEEN 19 PRECEDING AND CURRENT ROW
    ) AS ma_20_day
FROM dbo.fact_price_bar p
INNER JOIN dbo.dim_symbol s ON s.symbol_id = p.symbol_id;
GO
