/*
  Portfolio extension: Layoff event analysis
  SQL dialect: MySQL 8.0+

  Dataset: layoffs.csv from AlexTheAnalyst's MySQL YouTube repository
  https://github.com/AlexTheAnalyst/MySQL-YouTube-Series/blob/main/layoffs.csv
  Course reference: Alex The Analyst's 2026 Data Analyst Bootcamp
  https://www.youtube.com/watch?v=cnjhHZNJEDk

  Prerequisite: Import the CSV and run the course cleaning workflow first.
  The cleaned table world_layoffs.layoffs_staging2 must exist, and its `date`
  column must have DATE type. percentage_laid_off may be TEXT.

  The queries below start with basic aggregates and move gradually to GROUP BY,
  CASE, HAVING, and date functions. They are read-only and do not change data.
*/

USE world_layoffs;

/* --------------------------------------------------------------------------
   1. Simple dataset overview
   Question: how many cleaned records and companies are in the table, and what
   date range and known layoff total does the dataset cover?
*/
SELECT
    COUNT(*) AS cleaned_records,
    COUNT(DISTINCT company) AS distinct_companies,
    MIN(`date`) AS first_event_date,
    MAX(`date`) AS last_event_date,
    SUM(total_laid_off) AS known_total_layoffs
FROM world_layoffs.layoffs_staging2;

/* --------------------------------------------------------------------------
   2. Average layoffs per reported record by industry
   Question: which industries have the largest average number of layoffs per
   record? The course already sums layoffs by industry; this query adds the
   average and record count to put each total in context.

   Industries with fewer than 10 records are left out so a very small group
   does not dominate the average.
*/
SELECT
    industry,
    COUNT(*) AS records_with_known_layoff_count,
    COUNT(DISTINCT company) AS distinct_companies,
    SUM(total_laid_off) AS known_total_layoffs,
    ROUND(AVG(total_laid_off), 1) AS average_layoffs_per_record
FROM world_layoffs.layoffs_staging2
WHERE industry IS NOT NULL
  AND total_laid_off IS NOT NULL
GROUP BY industry
HAVING COUNT(*) >= 10
ORDER BY average_layoffs_per_record DESC,
         known_total_layoffs DESC
LIMIT 10;

/* --------------------------------------------------------------------------
   3. Severe reported layoffs by company stage
   Question: among records with a reported percentage, what share says that
   at least 50% of the workforce was laid off?

   The percentage is stored as a fraction: 0.50 means 50%. Only stages with at
   least 20 records containing a percentage are shown. Results describe
   reported records, not all companies at that stage.
*/
SELECT
    COALESCE(NULLIF(TRIM(stage), ''), 'Not reported') AS company_stage,
    COUNT(*) AS records_with_reported_percentage,
    COUNT(DISTINCT company) AS distinct_companies,
    SUM(
        CASE
            WHEN CAST(percentage_laid_off AS DECIMAL(8, 4)) >= 0.50 THEN 1
            ELSE 0
        END
    ) AS records_reporting_at_least_50_percent,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN CAST(percentage_laid_off AS DECIMAL(8, 4)) >= 0.50 THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        1
    ) AS share_at_least_50_percent
FROM world_layoffs.layoffs_staging2
WHERE NULLIF(TRIM(percentage_laid_off), '') IS NOT NULL
GROUP BY COALESCE(NULLIF(TRIM(stage), ''), 'Not reported')
HAVING COUNT(*) >= 20
ORDER BY share_at_least_50_percent DESC,
         records_with_reported_percentage DESC;

/* --------------------------------------------------------------------------
   4. Companies with reports on multiple dates
   Question: which companies appear in the data on at least two distinct
   layoff dates? COUNT(DISTINCT date) counts dates rather than duplicate rows
   from the same company on the same day.
*/
SELECT
    company,
    COUNT(DISTINCT `date`) AS distinct_layoff_dates,
    SUM(total_laid_off) AS known_total_layoffs,
    MIN(`date`) AS first_reported_date,
    MAX(`date`) AS last_reported_date
FROM world_layoffs.layoffs_staging2
WHERE `date` IS NOT NULL
GROUP BY company
HAVING COUNT(DISTINCT `date`) >= 2
ORDER BY distinct_layoff_dates DESC,
         known_total_layoffs DESC
LIMIT 25;

/* --------------------------------------------------------------------------
   5. Layoff patterns by quarter
   Question: how many records and companies, and how many known layoffs, are
   reported in each quarter?

   Quarters with no dated records do not appear in the source dataset and are
   not added as zero-activity quarters here.
*/
SELECT
    YEAR(`date`) AS event_year,
    QUARTER(`date`) AS event_quarter,
    COUNT(*) AS records,
    COUNT(DISTINCT company) AS distinct_companies,
    SUM(total_laid_off) AS known_total_layoffs,
    ROUND(AVG(total_laid_off), 1) AS average_layoffs_per_record
FROM world_layoffs.layoffs_staging2
WHERE `date` IS NOT NULL
GROUP BY YEAR(`date`), QUARTER(`date`)
ORDER BY event_year, event_quarter;
