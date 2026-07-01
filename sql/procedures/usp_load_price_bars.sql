CREATE OR ALTER PROCEDURE dbo.usp_load_price_bars
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;

        INSERT INTO dbo.fact_price_bar (symbol_id, trade_date, open_price, high_price, 
        low_price, close_price, volume)
        SELECT s.symbol_id, r.trade_date, r.open_price, r.high_price, r.low_price, 
        r.close_price, r.volume
        FROM dbo.stg_price_raw r
        INNER JOIN dbo.dim_symbol s ON s.ticker = r.ticker
        WHERE r.open_price IS NOT NULL
        AND r.high_price IS NOT NULL
        AND r.low_price IS NOT NULL
        AND r.close_price IS NOT NULL
        AND r.volume IS NOT NULL
        AND NOT EXISTS (
            SELECT 1
            FROM dbo.fact_price_bar f
            WHERE f.symbol_id = s.symbol_id
            AND f.trade_date = r.trade_date
        );

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END;
