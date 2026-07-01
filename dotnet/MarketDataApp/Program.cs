using Microsoft.Data.SqlClient;

var connectionString = "Server=localhost;Database=MarketData;Trusted_Connection=True;TrustServerCertificate=True;";
var ticker = "AAPL";

using var connection = new SqlConnection(connectionString);
await connection.OpenAsync();

var sql = @"
SELECT TOP 10
    ticker,
    trade_date,
    close_price,
    previous_close_price,
    daily_return
FROM dbo.vw_price_returns
WHERE ticker = @Ticker
ORDER BY trade_date DESC;
";

using var command = new SqlCommand(sql, connection);
command.Parameters.AddWithValue("@Ticker", ticker);

using var reader = await command.ExecuteReaderAsync();

while (await reader.ReadAsync())
{
    var tradeDate = reader.GetDateTime(1).ToString("yyyy-MM-dd");
    var closePrice = reader.GetDecimal(2);
    var prevClose = reader.IsDBNull(3) ? "NULL" : reader.GetDecimal(3).ToString();
    var dailyReturn = reader.IsDBNull(4) ? "NULL" : reader.GetDecimal(4).ToString();

    Console.WriteLine($"{reader.GetString(0)} {tradeDate} close={closePrice} prev={prevClose} return={dailyReturn}");
}