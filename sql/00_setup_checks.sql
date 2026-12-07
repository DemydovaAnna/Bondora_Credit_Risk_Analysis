-- ============================================================
-- File:     00_setup_checks.sql
-- Project:  Bondora Loan Portfolio: Performance & Credit Risk Analysis
-- Purpose:  Check that the four tables were loaded into BigQuery correctly
--           and that SQL results match the Python analysis.
-- Dataset:  Bondora (BigQuery sandbox, location EU)
-- Tables:   loans, borrowers, loan_defaults, countries
--           (created in the notebook, section 14; uploaded from data/processed/)
-- ============================================================


-- ------------------------------------------------------------
-- 0. One-time fix (already applied; keep commented out).
--    BigQuery named the columns of `countries` string_field_0 and
--    string_field_1, because all its values are text. This statement
--    recreates the table with proper column names.
-- ------------------------------------------------------------
-- CREATE OR REPLACE TABLE Bondora.countries AS
-- SELECT string_field_0 AS country_code,
--        string_field_1 AS country_name
-- FROM Bondora.countries
-- WHERE string_field_0 <> 'country_code';


-- ------------------------------------------------------------
-- 1. Check: column names and data types of all four tables.
-- ------------------------------------------------------------
SELECT table_name, column_name, data_type
FROM Bondora.INFORMATION_SCHEMA.COLUMNS
ORDER BY table_name, ordinal_position;


-- ------------------------------------------------------------
-- 2. Check: joins between loans, countries and loan_defaults.
--    Counts loans per country in the analysis sample and how many of
--    them have a recorded default date. The LEFT JOIN keeps loans
--    without a default.
-- ------------------------------------------------------------
SELECT c.country_name,
       COUNT(*) AS loans,
       COUNTIF(d.LoanId IS NOT NULL) AS with_default_date
FROM Bondora.loans AS l
JOIN Bondora.countries AS c ON l.Country = c.country_code
LEFT JOIN Bondora.loan_defaults AS d ON l.LoanId = d.LoanId
WHERE l.analysis_sample
GROUP BY c.country_name
ORDER BY loans DESC;


-- ------------------------------------------------------------
-- 3. Check: 12-month default rate, SQL vs Python.
--    default_12m = 1 if a default occurred less than 365 days after
--    issuance, 0 if not, and NULL if the loan has no full 365-day
--    observation window (so it is excluded from the rate).
-- ------------------------------------------------------------
WITH base AS (
  SELECT l.LoanId,
         CASE
           WHEN NOT l.full_12m_window THEN NULL
           WHEN d.days_to_default < 365 THEN 1
           ELSE 0
         END AS default_12m
  FROM Bondora.loans AS l
  LEFT JOIN Bondora.loan_defaults AS d ON l.LoanId = d.LoanId
  WHERE l.analysis_sample
)
SELECT COUNT(default_12m) AS loans_full_window,
       ROUND(100 * AVG(default_12m), 1) AS default_12m_pct
FROM base;
