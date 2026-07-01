$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$pythonScriptfetch = Join-Path $root "python/fetch_prices.py"
$pythonScript = Join-Path $root "python/clean_prices.py"
$pythonScriptLoad = Join-Path $root "python/load_prices_to_sql.py"
$cleanFile = Join-Path $root "data/processed/prices_clean.csv"
$sqlLoadFile = Join-Path $root "sql/procedures/usp_load_price_bars.sql"
$server = "localhost,1433"
$database = "MarketData"
$user = "sa"
$password = "ExamplePass123"

Write-Host "Starting pipeline..."

if (Test-Path $pythonScriptfetch -and Test-Path $pythonScript -and Test-Path $pythonScriptLoad) {
    Write-Host "Running Python fetch, clean, and load script..."
    python $pythonScriptfetch
    python $pythonScript
    python $pythonScriptLoad
} else {
    Write-Host "Python script error"
    exit 1
}

if (Test-Path $cleanFile) {
    Write-Host "Cleaned file found: $cleanFile"
} else {
    Write-Host "Cleaned file not found: $cleanFile"
    exit 1
}

Write-Host "Ready to run SQL load script:"
Write-Host $sqlLoadFile
sqlcmd -S $server -d $database -U $user -P $password -i $sqlLoadFile

Write-Host "Files cleaned and loaded successfully."