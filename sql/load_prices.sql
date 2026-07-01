DROP TABLE IF EXISTS dbo.price_import;
GO

CREATE TABLE dbo.price_import (
    trade_date    DATE NOT NULL,
    open_price    DECIMAL(18,4) NULL,
    high_price    DECIMAL(18,4) NULL,
    low_price     DECIMAL(18,4) NULL,
    close_price   DECIMAL(18,4) NULL,
    volume        BIGINT NULL,
    ticker        VARCHAR(20) NOT NULL
);
GO

BULK INSERT dbo.price_import
FROM '/var/opt/mssql/data/prices_clean.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a',
    TABLOCK
);
GO

INSERT INTO dbo.stg_price_raw (
    ticker, trade_date, open_price, high_price, low_price, close_price, volume, source_file
)
SELECT
    ticker, trade_date, open_price, high_price, low_price, close_price, volume, 'prices_clean.csv'
FROM dbo.price_import;
GO

EXEC dbo.usp_validate_price_data;
GO

EXEC dbo.usp_load_price_bars;
GO