-- ============================================================
-- File:     01_loan_issuance.sql
-- Question: 1. How did loan issuance change over time and across countries?
-- Tables:   loans, countries
-- Sample:   ALL loans (2009-2021, all four countries); 2021 is a partial
--           year (loans issued until 19 July 2021).
-- Techniques: GROUP BY, JOIN, window functions (LAG, SUM OVER)
-- Note:     Amounts are as recorded in the data (currency and unit not
--           confirmed by the documentation).
-- ============================================================


-- ------------------------------------------------------------
-- 1a. Loans issued per year with year-over-year change.
--     Shows how total issuance developed over time. LAG() takes the value
--     from the previous year; SAFE_DIVIDE avoids a division by zero.
-- ------------------------------------------------------------
WITH yearly AS (
  SELECT loan_year,
         COUNT(*) AS loans,
         ROUND(SUM(Amount)) AS total_amount,
         ROUND(AVG(Amount)) AS avg_amount
  FROM Bondora.loans
  GROUP BY loan_year
)
SELECT loan_year,
       loans,
       total_amount,
       avg_amount,
       ROUND(100 * SAFE_DIVIDE(loans - LAG(loans) OVER (ORDER BY loan_year),
                               LAG(loans) OVER (ORDER BY loan_year)), 1) AS loans_yoy_pct
FROM yearly
ORDER BY loan_year;


-- ------------------------------------------------------------
-- 1b. Loans issued per year and country, with the country's share of
--     each year's issuance (window function SUM() OVER (PARTITION BY year)).
--     Shows when each country entered the portfolio and how the mix changed.
-- ------------------------------------------------------------
SELECT l.loan_year,
       c.country_name,
       COUNT(*) AS loans,
       ROUND(SUM(l.Amount)) AS total_amount,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY l.loan_year), 1) AS share_of_year_pct
FROM Bondora.loans AS l
JOIN Bondora.countries AS c ON l.Country = c.country_code
GROUP BY l.loan_year, c.country_name
ORDER BY l.loan_year, c.country_name;


-- ------------------------------------------------------------
-- 1c. Loans issued per month from 2019 to July 2021.
--     Shows monthly issuance and helps examine the 2020 decline.
--     2021 data are available only until 19 July.
-- ------------------------------------------------------------
SELECT
    FORMAT_DATE('%Y-%m', LoanDate) AS issue_month,
    COUNT(*) AS loans
FROM Bondora.loans
WHERE LoanDate >= DATE '2019-01-01'
  AND LoanDate < DATE '2021-07-20'
GROUP BY issue_month
ORDER BY issue_month;