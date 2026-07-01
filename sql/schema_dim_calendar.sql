CREATE TABLE dbo.dim_calendar (
    calendar_date      DATE NOT NULL PRIMARY KEY,
    [year]             INT NOT NULL,
    [month]            INT NOT NULL,
    [day_of_month]     INT NOT NULL,
    day_name           VARCHAR(20) NOT NULL,
    day_of_week        INT NOT NULL,
    week_of_year       INT NOT NULL,
    is_weekend         BIT NOT NULL,
    is_trading_day     BIT NOT NULL
);
GO