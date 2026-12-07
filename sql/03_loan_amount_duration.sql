-- ============================================================
-- File:     03_loan_amount_duration.sql
-- Question: 3. How are loan amount and loan term associated with default?
-- Tables:   loans, loan_defaults
-- Sample:   loans issued 2013-2019 (excluding Slovakia) with a full
--           365-day observation window: 127,106 loans.
-- Measure:  default_12m = 1 if a default occurred less than 365 days
--           after issuance, otherwise 0.
-- Techniques: CTE, LEFT JOIN, CASE WHEN, GROUP BY, AVG over a 0/1 flag
-- Note:     Amount and LoanDuration are used as recorded (units not
--           confirmed by the documentation).
-- ============================================================


-- ------------------------------------------------------------
-- 3a. 12-month default rate by loan amount band.
-- ------------------------------------------------------------
WITH base AS (
  SELECT l.LoanId, l.Amount, l.LoanDuration, l.loan_year,
         CASE WHEN d.days_to_default < 365 THEN 1 ELSE 0 END AS default_12m
  FROM Bondora.loans AS l
  LEFT JOIN Bondora.loan_defaults AS d ON l.LoanId = d.LoanId
  WHERE l.analysis_sample AND l.full_12m_window AND l.loan_year <= 2019
)
SELECT
  CASE
    WHEN Amount < 1000 THEN '1) under 1,000'
    WHEN Amount < 2000 THEN '2) 1,000-1,999'
    WHEN Amount < 3500 THEN '3) 2,000-3,499'
    WHEN Amount < 5000 THEN '4) 3,500-4,999'
    ELSE '5) 5,000 and above'
  END AS amount_band,
  COUNT(*) AS loans,
  ROUND(100 * AVG(default_12m), 1) AS default_12m_pct
FROM base
GROUP BY amount_band
ORDER BY amount_band;


-- ------------------------------------------------------------
-- 3b. 12-month default rate by loan term band.
-- ------------------------------------------------------------
WITH base AS (
  SELECT l.LoanId, l.Amount, l.LoanDuration, l.loan_year,
         CASE WHEN d.days_to_default < 365 THEN 1 ELSE 0 END AS default_12m
  FROM Bondora.loans AS l
  LEFT JOIN Bondora.loan_defaults AS d ON l.LoanId = d.LoanId
  WHERE l.analysis_sample AND l.full_12m_window AND l.loan_year <= 2019
)
SELECT
  CASE
    WHEN LoanDuration <= 24 THEN '1) up to 24'
    WHEN LoanDuration <= 36 THEN '2) 25-36'
    WHEN LoanDuration <= 48 THEN '3) 37-48'
    ELSE '4) 49-60'
  END AS term_band,
  COUNT(*) AS loans,
  ROUND(100 * AVG(default_12m), 1) AS default_12m_pct
FROM base
GROUP BY term_band
ORDER BY term_band;


-- ------------------------------------------------------------
-- 3c. Amount band by year of issue: checks whether the pattern is the
--     same in every year or is driven by the mix of years.
-- ------------------------------------------------------------
WITH base AS (
  SELECT l.LoanId, l.Amount, l.LoanDuration, l.loan_year,
         CASE WHEN d.days_to_default < 365 THEN 1 ELSE 0 END AS default_12m
  FROM Bondora.loans AS l
  LEFT JOIN Bondora.loan_defaults AS d ON l.LoanId = d.LoanId
  WHERE l.analysis_sample AND l.full_12m_window AND l.loan_year <= 2019
)
SELECT
  loan_year,
  CASE
    WHEN Amount < 1000 THEN '1) under 1,000'
    WHEN Amount < 2000 THEN '2) 1,000-1,999'
    WHEN Amount < 3500 THEN '3) 2,000-3,499'
    WHEN Amount < 5000 THEN '4) 3,500-4,999'
    ELSE '5) 5,000 and above'
  END AS amount_band,
  COUNT(*) AS loans,
  ROUND(100 * AVG(default_12m), 1) AS default_12m_pct
FROM base
GROUP BY loan_year, amount_band
ORDER BY loan_year, amount_band;


-- ------------------------------------------------------------
-- 3d. Term band by year of issue: checks whether the term pattern is
--     the same in every year.
-- ------------------------------------------------------------
WITH base AS (
  SELECT l.LoanId, l.LoanDuration, l.loan_year,
         CASE WHEN d.days_to_default < 365 THEN 1 ELSE 0 END AS default_12m
  FROM Bondora.loans AS l
  LEFT JOIN Bondora.loan_defaults AS d ON l.LoanId = d.LoanId
  WHERE l.analysis_sample AND l.full_12m_window AND l.loan_year <= 2019
)
SELECT
  loan_year,
  CASE
    WHEN LoanDuration <= 24 THEN '1) up to 24'
    WHEN LoanDuration <= 36 THEN '2) 25-36'
    WHEN LoanDuration <= 48 THEN '3) 37-48'
    ELSE '4) 49-60'
  END AS term_band,
  COUNT(*) AS loans,
  ROUND(100 * AVG(default_12m), 1) AS default_12m_pct
FROM base
GROUP BY loan_year, term_band
ORDER BY loan_year, term_band;