# Layoff Event Analysis with MySQL

## Project goal

Use SQL to explore layoff records in a public dataset. The questions start with basic summaries and gradually use grouping, averages, `CASE`, `HAVING`, and date functions.

## Data and course sources

- Dataset: [`layoffs.csv`](https://github.com/AlexTheAnalyst/MySQL-YouTube-Series/blob/main/layoffs.csv), from AlexTheAnalyst's public MySQL repository.
- Data-cleaning reference: [Portfolio Project - Data Cleaning.sql](https://github.com/AlexTheAnalyst/MySQL-YouTube-Series/blob/main/Portfolio%20Project%20-%20Data%20Cleaning.sql).
- Learning reference: [Alex The Analyst's 2026 Data Analyst Bootcamp](https://www.youtube.com/watch?v=cnjhHZNJEDk).

The dataset and original cleaning workflow are credited to their source. The SQL file in this project contains a new set of analysis questions.

## How to run

1. Use MySQL Workbench 8.0 or another MySQL 8 client.
2. Import the CSV into the `world_layoffs` schema as the `layoffs` table.
3. Run the linked cleaning workflow to create `world_layoffs.layoffs_staging2` and convert its `date` column to `DATE`.
4. Open and run `Layoff_Analysis_New_Queries.sql`.

The analysis file contains read-only queries. It expects the cleaned table from step 3 and does not change it.

## Queries and difficulty progression

1. **Dataset overview** — `COUNT`, `COUNT DISTINCT`, `MIN`, `MAX`, and `SUM`.
2. **Average layoffs by industry** — `WHERE`, `GROUP BY`, `AVG`, `HAVING`, and `ORDER BY`.
3. **Severe reported layoffs by stage** — `CASE`, `CAST`, and a percentage calculation.
4. **Companies appearing on multiple dates** — `COUNT DISTINCT` and `HAVING`.
5. **Quarterly patterns** — `YEAR`, `QUARTER`, and grouped summary metrics.

## Findings from the supplied CSV

After removing exact duplicate rows and records missing both `total_laid_off` and `percentage_laid_off`, the cleaned data has 1,995 records, 1,633 distinct companies, and 383,659 known layoffs. Dated records span 11 March 2020 through 6 March 2023.

- **Repeat reports:** 279 companies have records on at least two distinct dates. Their dated records include 188,571 known layoffs. Loft appears on six distinct dates; Uber, Swiggy, and WeWork appear on five each.
- **Quarterly totals:** the highest known total is 125,677 in 2023 Q1, followed by 81,186 in 2022 Q4 and 60,141 in 2020 Q2.
- **Average layoffs per record by industry:** Hardware has the highest average among industries with at least 10 records (1,382.8), followed by Consumer (526.8). Hardware is based on 10 records, so interpret its average cautiously.
- **Reported severity by stage:** among records with a reported workforce percentage and at least 20 records per stage, 72.3% of Seed records and 5.8% of Post-IPO records indicate layoffs of at least 50%. These are record-level proportions, not the percentage of all companies at that stage.

These calculations summarize the provided CSV after applying the course cleaning logic. Re-run the queries against your MySQL table and confirm the values match your copy.

## Interpretation limits

The file contains reported layoff events, not a complete census of companies or workers. Missing layoff counts and workforce percentages remain unknown. Repeated rows can describe multiple events for one company. The results are descriptive and do not show that industry or company stage caused layoffs.

## Before publishing

Run the SQL, review the result sets, and add your own short interpretation.

