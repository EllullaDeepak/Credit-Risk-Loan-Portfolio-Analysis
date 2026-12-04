# Credit Risk & Loan Portfolio Analysis

This project looks at a consumer loan dataset to understand which borrower and loan characteristics are associated with higher default rates.

I used Python for data cleaning and exploration, SQL for answering business questions, and Power BI to build an interactive dashboard.

The main goal was to understand the loan portfolio, identify higher-risk segments and see how default rates differ across borrower groups.

## Project Overview

The original dataset contains 32,581 loan records and 12 columns.


After cleaning, I worked with 32,411 records and added a few derived columns for analysis.

The analysis covers:

- Overall loan portfolio performance
- Default rates across loan grades
- Borrower income and home ownership
- Loan purpose and loan amount
- Previous credit default history
- Loan-to-income ratio
- Employment length and age groups

## Tools Used

| Tool | Purpose |
|---|---|
| Python | Data cleaning and exploratory analysis |
| Pandas & NumPy | Data manipulation |
| Matplotlib | Data visualisation |
| SQL (SQLite) | Business queries and segmentation |
| Power BI | Interactive dashboard |

## Data Cleaning

I performed the following cleaning steps:

| Cleaning step | Records |
|---|---:|
| Original records | 32,581 |
| Exact duplicate rows removed | 165 |
| Invalid age records removed | 5 |
| Invalid employment values set to missing | 2 |
| Final records | 32,411 |

Missing interest rates and employment lengths were retained as missing values rather than being filled with estimated values.

## Portfolio Summary

The following figures are based on the cleaned dataset.

| Metric | Result |
|---|---:|
| Total loans | 32,411 |
| Defaulted loans | 7,089 |
| Non-defaulted loans | 25,322 |
| Default rate | 21.87% |
| Average loan amount | $9,593.59 |
| Median loan amount | $8,000 |
| Average annual income | $65,897.96 |
| Average interest rate | 11.02% |
| Total loan amount | $310.94M |

## Key Findings

### 1. Loan Grade

Default rates increased across the loan grades.

- Grade A: 9.96%
- Grade B: 16.32%
- Grade C: 20.76%
- Grade D: 59.06%
- Grade E: 64.49%
- Grade F: 70.54%
- Grade G: 98.44%

Grade G had the highest default rate, but it contained only 64 loans. This should be considered when interpreting the result.

### 2. Borrower Income

Borrowers with annual income below $25,000 had a default rate of 54.61%.

For borrowers earning $100,000 or more, the rate was 8.95%.

### 3. Home Ownership

| Home ownership | Default rate |
|---|---:|
| Rent | 31.62% |
| Mortgage | 12.62% |
| Own | 7.49% |
| Other | 31.13% |

Renters had a higher default rate than borrowers in the mortgage and own categories.

### 4. Previous Credit History

Borrowers with a previous default recorded had a default rate of 37.87%, compared with 18.44% for borrowers without a previous default.

### 5. Loan-to-Income Ratio

I also compared borrowers based on the loan amount as a percentage of their income.

- 40% or higher: 73.59% default rate (1,333 loans)
- Below 40%: 19.65% default rate (31,078 loans)

The difference between these groups was substantial.

### 6. Loan Purpose

Debt consolidation had the highest default rate among the loan purposes at 28.68%.

Venture loans had the lowest rate at 14.86%.

These are observations from the dataset, not evidence that any individual characteristic directly causes a loan to default.

## Power BI Dashboard

I built an interactive Power BI dashboard to bring the main findings together.

![Credit Risk and Loan Portfolio Dashboard](images/power_bi_dashboard.png)

The dashboard includes:

- Total loans and defaulted loans
- Overall default rate
- Average loan amount and interest rate
- Default rate by loan grade
- Default rate by loan purpose
- Borrower income and employment analysis
- Previous credit default history
- Home ownership comparison

It also includes filters for loan grade, loan purpose, home ownership and previous default history.

**Power BI file:** [Credit Risk Loan Portfolio Analysis](dashboard/Credit_Risk_Loan_Portfolio_Analysis.pbix)

## SQL Analysis

I wrote 25 SQL queries using SQLite to explore the portfolio.

Some of the questions covered:

- What is the overall default rate?
- Which loan grades have higher default rates?
- How does income relate to loan defaults?
- Which loan purposes have higher default rates?
- How does previous default history relate to repayment outcomes?
- How does the loan-to-income ratio differ between defaulted and non-defaulted loans?

The SQL scripts are available in `sql/credit_risk_analysis.sql`.

For database setup and execution instructions, see [README_SQL.md](README_SQL.md).

## Project Structure

```text
credit-risk-loan-portfolio-analysis/
│
├── data/
│   ├── raw/
│   └── processed/
│       └── credit_risk_cleaned.csv
│
├── dashboard/
│   └── Credit_Risk_Loan_Portfolio_Analysis.pbix
│
├── images/
│   ├── power_bi_dashboard.png
│   ├── default_rate_by_grade.png
│   ├── default_rate_by_income_band.png
│   └── default_rate_by_purpose.png
│
├── notebooks/
│   └── Credit_Risk_Analysis.ipynb
│
├── reports/
│   └── Summary CSV files
│
├── sql/
│   └── credit_risk_analysis.sql
│
├── src/
│   └── analysis.py
│
├── README.md
├── README_SQL.md
└── requirements.txt
```

## How to Run

### 1. Clone the repository

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
cd credit-risk-loan-portfolio-analysis
```

### 2. Install dependencies

```bash
pip install -r requirements.txt
```

### 3. Download the original dataset

Download the Credit Risk Dataset from Kaggle and place the CSV file here:

`data/raw/credit_risk_dataset.csv`

The raw dataset is excluded from Git using `.gitignore`.

### 4. Run the Python analysis

```bash
python src/analysis.py
```

This generates the cleaned dataset, summary reports and charts.

### 5. Run SQL queries

Follow the instructions in `README_SQL.md` to import the cleaned CSV into SQLite and execute the queries.

### 6. Open the Power BI dashboard

Open `dashboard/Credit_Risk_Loan_Portfolio_Analysis.pbix` using Power BI Desktop.

## Limitations

- This is a historical dataset, not live banking data.
- The analysis identifies relationships between borrower characteristics and defaults; it does not establish causation.
- Grade G has a relatively small sample of 64 loans.
- Missing interest rates and employment lengths were retained rather than imputed.
- This project is exploratory analysis, not a production credit scoring or loan approval model.

## What I Learned

Working on this project gave me practical experience with data cleaning, handling missing values, SQL aggregations, segmentation, exploratory analysis and building a Power BI dashboard.

It also helped me understand how to move from raw data to business findings using multiple data analysis tools.

---

**Project:** Credit Risk & Loan Portfolio Analysis  
**Tools:** Python, SQL, SQLite, Pandas, Excel-independent Power BI workflow  
**Dataset:** Kaggle Credit Risk Dataset