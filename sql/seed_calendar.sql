DECLARE @StartDate DATE = '2024-01-01';
DECLARE @EndDate   DATE = '2026-12-31';

;WITH DateSeries AS (
    SELECT @StartDate AS calendar_date
    UNION ALL
    SELECT DATEADD(DAY, 1, calendar_date)
    FROM DateSeries
    WHERE calendar_date < @EndDate
)
INSERT INTO dbo.dim_calendar (
    calendar_date,
    [year],
    [month],
    [day_of_month],
    day_name,
    day_of_week,
    week_of_year,
    is_weekend,
    is_trading_day
)
SELECT
    calendar_date,
    YEAR(calendar_date) AS [year],
    MONTH(calendar_date) AS [month],
    DAY(calendar_date) AS day_of_month,
    DATENAME(WEEKDAY, calendar_date) AS day_name,
    DATEPART(WEEKDAY, calendar_date) AS day_of_week,
    DATEPART(WEEK, calendar_date) AS week_of_year,
    CASE
        WHEN DATEPART(WEEKDAY, calendar_date) IN (1, 7) THEN 1
        ELSE 0
    END AS is_weekend,
    CASE
        WHEN DATEPART(WEEKDAY, calendar_date) IN (1, 7) THEN 0
        ELSE 1
    END AS is_trading_day
    -- is_trading_day doesn't account for holidays at the moment
FROM DateSeries
OPTION (MAXRECURSION 0);
GO