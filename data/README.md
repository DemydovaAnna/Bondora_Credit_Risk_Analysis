# Data

**Source:** [Bondora Peer to Peer Lending Loan Data (Kaggle)](https://www.kaggle.com/datasets/sid321axn/bondora-peer-to-peer-lending-loan-data), file `LoanData_Bondora.csv`.
179,235 loans, 112 columns, snapshot as of 20 July 2021. Licence: CC0: Public Domain.

The raw file (about 143 MB) is not included because of GitHub's file size limit.
Download it from Kaggle and save it in this folder as `LoanData_Bondora.csv`.

## Processed tables

The processed tables are not stored in the repository. They are created by the notebook
(`notebooks/Bondora_Credit_Risk_Analysis.ipynb`, sections 13–14) and saved to `data/processed/`:

- `loans`, `borrowers`, `loan_defaults`, `countries`: four related tables used in BigQuery
- `loans_analysis`: a flat table used in the Power BI dashboard

## How to reproduce

1. Download the raw file and place it in this folder.
2. Run the notebook up to section 14 to create `data/processed/`.
3. Load the four tables into a BigQuery dataset named `Bondora`.
4. Run the queries in `sql/`.

The `sql/` folder starts at `00` and then skips `02` on purpose: questions 1, 3 and 4 use SQL, the rest use Python.
