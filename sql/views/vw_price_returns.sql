CREATE OR ALTER VIEW dbo.vw_price_returns
AS
SELECT
    s.ticker,
    p.trade_date,
    p.open_price,
    p.high_price,
    p.low_price,
    p.close_price,
    p.volume,
    LAG(p.close_price) OVER (PARTITION BY p.symbol_id ORDER BY p.trade_date) AS prev_close_price,
    CASE
        WHEN LAG(p.close_price) OVER (PARTITION BY p.symbol_id ORDER BY p.trade_date
        ) IS NULL THEN NULL
        WHEN LAG(p.close_price) OVER (
            PARTITION BY p.symbol_id ORDER BY p.trade_date
        ) = 0 THEN NULL
        ELSE
            (p.close_price - LAG(p.close_price) OVER (
                PARTITION BY p.symbol_id
                ORDER BY p.trade_date
            )) / LAG(p.close_price) OVER (
                PARTITION BY p.symbol_id
                ORDER BY p.trade_date
            )
    END AS daily_return
FROM dbo.fact_price_bar p
INNER JOIN dbo.dim_symbol s ON s.symbol_id = p.symbol_id;
GO
