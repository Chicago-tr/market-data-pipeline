INSERT INTO dbo.dim_symbol (ticker, company_name, exchange, sector, is_active)
VALUES
    ('AAPL', 'Apple Inc.', 'NASDAQ', 'Technology', 1),
    ('NVDA', 'NVIDIA Corporation', 'NASDAQ', 'Technology', 1),
    ('SPY', 'SPDR S&P 500 ETF Trust', 'NYSE Arca', 'ETF', 1),
    ('QQQ', 'Invesco QQQ Trust', 'NASDAQ', 'ETF', 1);
GO