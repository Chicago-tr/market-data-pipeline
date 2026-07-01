# SQL Server Data Loader

An SQL Server + Python project that loads cleaned market price data into a staging table, validates the data using T-SQL procedures, and includes a couple analytical views for calculating moving averages and daily returns.

### Overview

The workflow is:

1. Pull price data CSVs from Alphavantage and prepare it for loading into SQL Server
2. Inserts the cleaned file into an SQL Server staging table.
3. Validate the rows with SQL procedures to check for missing or invalid values.
4. Moves validated data into the final target table ready for analysis.
5. Provides reusable analytical views for common calculations.


## Project Structure

- `sql/` - SQL scripts/procedures for table creation and data validation. Seed files and a couple basic views as well.
- `python/` - Python scripts used for pulling and loading the data.
- `data/` - Input or cleaned CSV files.
- `powershell/` - Powershell script to handle the process of pulling -> final table in the database. From there views/analysis scripts can be run manually or added to the end of run_pipeline.ps1. 

- python/load_prices_to_sql.py and powershell/run_pipeline.ps1 contain connection settings to Server
