# Bondora Loan Portfolio: Credit Risk & Recovery Analysis

Analysis of the Bondora peer-to-peer lending portfolio (179,235 loans, 2009–2021): how issuance, defaults and recoveries differ across credit ratings, countries and borrower segments, and what this means for credit risk decisions.

**[Interactive dashboard (Power BI)](https://app.powerbi.com/view?r=eyJrIjoiMTMxZGE5NmItNjcyNi00NzRiLTkyOTQtMzA3ZjhkNDZjZmE5IiwidCI6IjBiMTY4NWRmLWY0ZTktNDg4ZS05N2U1LWZiNjA0NzYxZGQ5YiJ9)** · [Notebook](notebooks/Bondora_Credit_Risk_Analysis.ipynb) · [SQL queries](sql/)

![Portfolio overview](powerbi/screenshots/portfolio_overview.png)
![Recovery and risk deep dive](powerbi/screenshots/recovery_risk_deep_dive.png)

## Business questions
1. How did loan issuance change over time and across countries?
2. How are credit rating and interest rate related to default?
3. How are loan amount and loan term associated with default?
4. Do loans to new and existing customers differ in default risk?
5. How are borrower age and income associated with default?
6. What share of the exposure at default is recovered?
7. How well does recorded interest align with observed default risk by segment?
8. Do countries differ in default risk after adjusting for the year of issue?

## Data
[Bondora Peer to Peer Lending Loan Data (Kaggle)](https://www.kaggle.com/datasets/sid321axn/bondora-peer-to-peer-lending-loan-data): CSV file, 179,235 loans, 112 columns, snapshot as of 20 July 2021. The raw file is not included (see [data/README.md](data/README.md)).

## Tools
- **Python** (pandas, NumPy, SciPy, statsmodels, Matplotlib): data validation, preparation and analysis for Questions 2, 5, 6, 7 and 8.
- **SQL in Google BigQuery**: Questions 1, 3 and 4 (data split into four related tables: loans, borrowers, loan_defaults, countries)
- **Power BI**: two-page dashboard

## Method 
- Default definition: a loan is considered defaulted if it has a recorded DefaultDate. A 12-month default is a default occurring less than 365 days after loan issuance. Only loans with a complete 365-day observation window are included in 12-month default comparisons.
- Loan issuance (Question 1): all 179,235 loans across four countries, covering 2009–2021. The 2021 data covers only part of the year.
- Rating and interest analysis (Questions 2 and 7): 55,839 loans issued in 2019 under rating model version 6.
- Other default-rate analyses (Questions 3, 4, 5 and 8): 127,106 loans issued in 2013–2019 in Estonia, Finland and Spain, with a complete 365-day observation window.
- Recovery analysis (Question 6): 70,183 eligible defaulted loans issued from 2013 onward in the same three countries, including loans issued in 2020–2021.
- Country comparison (Question 8): logistic regression adjusted for year of issue, with cluster-robust standard errors and Wald tests.

## Key findings
- **Loan issuance:** the number of loans grew from 665 in 2009 to a peak of 55,839 in 2019, then fell by 50.7% to 27,519 in 2020. The 21,584 loans issued in 2021 cover only the period until 19 July and are not comparable with a full year.
- **Country risk:** after adjusting for year of issue, the odds of 12-month default were 6.0 times higher in Spain and 3.3 times higher in Finland than in Estonia. Year-standardised default rates were 53.4%, 40.5% and 17.5%, respectively. The differences varied across years.
- **Credit rating:** in the 2019 cohort, 12-month default rates increased from 8.1% for rating AA to 51.5% for rating F. The same rating did not imply the same observed risk across countries: in ratings D–F, Spain's default rates were approximately 1.7–2.2 times Estonia's.
- **Loan amount and term:** the relationship between loan amount and default was not monotonic. The 2,000–3,499 amount band had the highest default rate (35.9%). Loans with a term of up to 24 had the lowest rate (21.4%; 15.6% after adjusting for year).
- **New and existing customers:** loans flagged as new credit customers had a higher default rate than existing-customer loans (36.6% vs 21.3%). The difference was present in every year analysed.
- **Age and income:** borrowers under 25 had the highest default rate (36.1% overall), and this was the highest age group in each of the three countries. The pooled income pattern was strongly influenced by country composition; within countries, the relationship was weak and non-monotonic.
- **Recovery:** by the snapshot date, 16.2% of eligible exposure at default had been recovered, while 45.0% of eligible loans had no recorded principal recovery. Recovery increased with time since default, from 4.7% for loans defaulted less than one year earlier to 39.9% for loans defaulted five or more years earlier. Spain had the lowest country-level recovery rate (10.9%).
- **Interest versus risk:** the simplified indicator was negative for Spain's D and E segments (−13.2 and −8.7). It highlights a mismatch between recorded interest and observed risk; it is not a profitability measure and does not identify a "best" segment.

## Recommendations
1. Establish country- and issue-year-specific risk benchmarks rather than relying on a single portfolio-wide default rate.
2. Review pricing and underwriting criteria for Spain's D and E segments, where 12-month default rates were 44.6% and 51.0%, respectively, and country-level recovery was only 8.5% in the 2019 cohort.
3. Review the assessment process for new-credit-customer loans and test whether additional verification or adjusted lending limits could reduce observed default risk.
4. Use recovery patterns by time since default when planning collections and evaluating recovery performance, while accounting for the different observation periods.


## Limitations
- This is an observational analysis; the results show associations and do not establish causal relationships.
- Recovery is measured as of a single snapshot date and does not represent final recovery. It covers principal only and excludes interest recoveries and servicing costs.
- The country-level regression adjusts for year of issue but does not control for all relevant factors, such as rating, interest rate, loan amount, term or borrower characteristics.
- The unit and time basis of the recorded interest variable could not be independently confirmed.
- The simplified interest-versus-loss indicator is not a profitability measure and does not include actual cash flows, funding costs, operating expenses or the timing of repayments and recoveries.
- Default-rate comparisons (Questions 2–5, 7 and 8) cover Estonia, Finland and Spain and use loans with a complete 12-month observation window. Questions 3–5 and 8 use loans issued in 2013–2019; Questions 2 and 7 use the 2019 cohort. The recovery analysis (Question 6) covers eligible defaulted loans issued from 2013 onward, including 2020–2021. Slovakia and loans issued before 2013 are excluded from these risk and recovery analyses.

## Repository structure
- `notebooks/`: the main analysis notebook.
- `sql/`: BigQuery queries (files 00, 01, 03, 04; Question 2 and the others are in Python, so there is no 02) and saved results in `sql/results/`.
- `powerbi/`: Power BI report (`.pbix`), PDF export and screenshots.
- `data/`: dataset download instructions and information about the processed tables.

## How to reproduce
1. Download the raw dataset from Kaggle and place LoanData_Bondora.csv in the data/ folder.
2. Run the notebook to prepare the analysis tables.
3. Load the four relational tables into a BigQuery dataset named Bondora.
4. Run the SQL queries in sql/.
5. Open powerbi/Bondora_Analysis.pbix to explore the dashboard.
