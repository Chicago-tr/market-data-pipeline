$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$sourceFile = Join-Path $root "data/processed/prices_clean.csv"
$archiveDir = Join-Path $root "data/archive"

if (!(Test-Path $archiveDir)) {
    New-Item -ItemType Directory -Path $archiveDir | Out-Null
}

if (Test-Path $sourceFile) {
    $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $archiveFile = Join-Path $archiveDir "prices_clean_$timestamp.csv"

    Move-Item -Path $sourceFile -Destination $archiveFile
    Write-Host "Archived file to $archiveFile"
} else {
    Write-Host "No processed file found to archive."
}