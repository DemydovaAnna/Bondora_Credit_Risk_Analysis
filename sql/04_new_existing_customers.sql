-- ============================================================
-- File:     04_new_existing_customers.sql
-- Question: 4. Do loans to new and existing customers (as flagged by
--           Bondora) differ in default risk?
-- Tables:   loans, loan_defaults
-- Sample:   loans issued 2013-2019 (excluding Slovakia) with a full
--           365-day observation window: 127,106 loans.
-- Measure:  default_12m = 1 if a default occurred less than 365 days
--           after issuance, otherwise 0.
-- Groups:   NewCreditCustomer (Bondora's flag: True = new customer,
--           False = existing customer) and the loan's sequence number
--           among the loans associated with the same username.
-- Techniques: CTEs, window function ROW_NUMBER() OVER (PARTITION BY ...),
--             JOIN, LEFT JOIN, CASE WHEN, GROUP BY
-- Note:     The sequence number is computed over ALL loans in the file
--           (2009-2021) before the sample is selected, so earlier loans
--           of the same username are counted even if they are outside
--           the sample. A username is not proven to be one person.
-- ============================================================


-- ------------------------------------------------------------
-- 4a. 12-month default rate: new vs existing customers.
-- ------------------------------------------------------------
WITH seq AS (
  SELECT LoanId,
         ROW_NUMBER() OVER (PARTITION BY BorrowerID ORDER BY LoanDate, LoanId) AS loan_seq
  FROM Bondora.loans
),
base AS (
  SELECT l.LoanId, l.loan_year, l.NewCreditCustomer, s.loan_seq,
         CASE WHEN d.days_to_default < 365 THEN 1 ELSE 0 END AS default_12m
  FROM Bondora.loans AS l
  JOIN seq AS s ON l.LoanId = s.LoanId
  LEFT JOIN Bondora.loan_defaults AS d ON l.LoanId = d.LoanId
  WHERE l.analysis_sample AND l.full_12m_window AND l.loan_year <= 2019
)
SELECT IF(NewCreditCustomer, 'New customer', 'Existing customer') AS customer_type,
       COUNT(*) AS loans,
       ROUND(100 * AVG(default_12m), 1) AS default_12m_pct
FROM base
GROUP BY customer_type
ORDER BY customer_type;


-- ------------------------------------------------------------
-- 4b. Same comparison by year of issue: is the gap the same every year?
-- ------------------------------------------------------------
WITH seq AS (
  SELECT LoanId,
         ROW_NUMBER() OVER (PARTITION BY BorrowerID ORDER BY LoanDate, LoanId) AS loan_seq
  FROM Bondora.loans
),
base AS (
  SELECT l.LoanId, l.loan_year, l.NewCreditCustomer, s.loan_seq,
         CASE WHEN d.days_to_default < 365 THEN 1 ELSE 0 END AS default_12m
  FROM Bondora.loans AS l
  JOIN seq AS s ON l.LoanId = s.LoanId
  LEFT JOIN Bondora.loan_defaults AS d ON l.LoanId = d.LoanId
  WHERE l.analysis_sample AND l.full_12m_window AND l.loan_year <= 2019
)
SELECT loan_year,
       IF(NewCreditCustomer, 'New customer', 'Existing customer') AS customer_type,
       COUNT(*) AS loans,
       ROUND(100 * AVG(default_12m), 1) AS default_12m_pct
FROM base
GROUP BY loan_year, customer_type
ORDER BY loan_year, customer_type;


-- ------------------------------------------------------------
-- 4c. Bondora's flag vs the loan's sequence number among the loans
--     associated with the same username in the file (1 = first loan,
--     4+ = fourth or later).
--     Shows how the flag relates to repeat borrowing and how the default
--     rate changes with the number of earlier loans.
-- ------------------------------------------------------------
WITH seq AS (
  SELECT LoanId,
         ROW_NUMBER() OVER (PARTITION BY BorrowerID ORDER BY LoanDate, LoanId) AS loan_seq
  FROM Bondora.loans
),
base AS (
  SELECT l.LoanId, l.loan_year, l.NewCreditCustomer, s.loan_seq,
         CASE WHEN d.days_to_default < 365 THEN 1 ELSE 0 END AS default_12m
  FROM Bondora.loans AS l
  JOIN seq AS s ON l.LoanId = s.LoanId
  LEFT JOIN Bondora.loan_defaults AS d ON l.LoanId = d.LoanId
  WHERE l.analysis_sample AND l.full_12m_window AND l.loan_year <= 2019
)
SELECT IF(NewCreditCustomer, 'New customer', 'Existing customer') AS customer_type,
       CASE WHEN loan_seq >= 4 THEN '4+' ELSE CAST(loan_seq AS STRING) END AS loan_number,
       COUNT(*) AS loans,
       ROUND(100 * AVG(default_12m), 1) AS default_12m_pct
FROM base
GROUP BY customer_type, loan_number
ORDER BY customer_type, loan_number;