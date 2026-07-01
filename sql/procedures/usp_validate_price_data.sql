CREATE OR ALTER PROCEDURE dbo.usp_validate_price_data
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;

        INSERT INTO dbo.etl_load_log (process_name, source_file, row_count, status, message,
        started_at, finished_at
        )
        SELECT 'usp_validate_price_data',
                'prices_clean.csv',
                COUNT(*),
                'STARTED',
                'Validation started',
                SYSDATETIME(),
                NULL
        FROM dbo.stg_price_raw;

        INSERT INTO dbo.etl_load_log (process_name, source_file, row_count, status, message,
        started_at, finished_at
        )
        SELECT 'usp_validate_price_data',
                'prices_clean.csv',
                1,
                'ERROR',
                CASE
                    WHEN r.open_price IS NULL THEN 'Missing open price'
                    WHEN r.high_price IS NULL THEN 'Missing high price'
                    WHEN r.low_price IS NULL THEN 'Missing low price'
                    WHEN r.close_price IS NULL THEN 'Missing close price'
                    WHEN r.volume IS NULL THEN 'Missing volume'
                    WHEN r.open_price < 0 OR r.high_price < 0 OR r.low_price < 0 OR r.close_price < 0 THEN 'Negative price value'
                    WHEN r.volume < 0 THEN 'Negative volume'
                    WHEN r.high_price < r.low_price THEN 'High price is below low price'
                    ELSE 'Unknown validation issue'
                END,
                SYSDATETIME(),
                SYSDATETIME()
        FROM dbo.stg_price_raw r
        WHERE
            r.open_price IS NULL
            OR r.high_price IS NULL
            OR r.low_price IS NULL
            OR r.close_price IS NULL
            OR r.volume IS NULL
            OR r.open_price < 0
            OR r.high_price < 0
            OR r.low_price < 0
            OR r.close_price < 0
            OR r.volume < 0
            OR r.high_price < r.low_price;
        
        UPDATE dbo.etl_load_log
        SET status = 'COMPLETED',
            message = 'Validation completed',
            finished_at = SYSDATETIME()
        WHERE process_name = 'usp_validate_price_data'
            AND status = 'STARTED'
            AND finished_at IS NULL;

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END;
GO