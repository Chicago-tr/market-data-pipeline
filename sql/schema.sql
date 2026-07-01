DROP TABLE IF EXISTS dbo.fact_price_bar;
DROP TABLE IF EXISTS dbo.etl_load_log;
DROP TABLE IF EXISTS dbo.stg_price_raw;
DROP TABLE IF EXISTS dbo.dim_calendar;
DROP TABLE IF EXISTS dbo.dim_symbol;
GO

-- for stable reference data
CREATE TABLE dbo.dim_symbol (
    symbol_id INT IDENTITY(1,1) PRIMARY KEY,
    ticker VARCHAR(20) NOT NULL UNIQUE,
    company_name VARCHAR(200) NOT NULL,
    exchange VARCHAR(50) NULL,
    sector VARCHAR(100) NULL,
    is_active BIT NOT NULL DEFAULT 1
);

-- loose so it can accept imperfect data from CSV or API, will be cleaned later
CREATE TABLE dbo.stg_price_raw (
    raw_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    ticker VARCHAR(20) NOT NULL,
    trade_Date DATE NOT NULL,
    open_price DECIMAL(18, 4) NULL,
    high_price DECIMAL(18, 4) NULL,
    low_price DECIMAL(18, 4) NULL,
    close_price DECIMAL(18, 4) NULL,
    volume BIGINT NULL,
    source_file VARCHAR(260) NULL,
    loaded_at DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

-- cleaned table suitable for queries and alaysis, unique constraint to prevent same-day duplicates
CREATE TABLE dbo.fact_price_bar (
    price_bar_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    symbol_id INT NOT NULL,
    trade_date DATE NOT NULL,
    open_price DECIMAL(18, 4) NOT NULL,
    high_price DECIMAL(18, 4) NOT NULL,
    low_price DECIMAL(18, 4) NOT NULL,
    close_price DECIMAL(18, 4) NOT NULL,
    volume BIGINT NOT NULL,
    created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT UQ_fact_price_bar UNIQUE (symbol_id, trade_date),
    CONSTRAINT FK_fact_price_bar_symbol FOREIGN KEY (symbol_id) REFERENCES dbo.dim_symbol(symbol_id)
);


CREATE TABLE dbo.etl_load_log (
    load_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    process_name VARCHAR(100) NOT NULL,
    source_file VARCHAR(260) NOT NULL,
    row_count INT NULL,
    status VARCHAR(20) NOT NULL,
    message VARCHAR(4000) NULL,
    started_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    finished_at DATETIME2 NULL
);
GO