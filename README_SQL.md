# SQL part

The queries in `sql/credit_risk_analysis.sql` are written for SQLite.

## Setting up the table

In DB Browser for SQLite:

1. New database, e.g. `credit_risk.db` (it's in `.gitignore`).
2. File > Import > Table from CSV file, and pick `data/processed/credit_risk_cleaned.csv`.
3. Name the table `credit_risk` and tick "Column names in first line".
4. Run query 17 first. It should return 889 and 3094. If it returns 0 and 0, the blanks came in as empty strings instead of NULL, and this fixes it:

```sql
UPDATE credit_risk SET person_emp_length = NULL WHERE person_emp_length = '';
UPDATE credit_risk SET loan_int_rate = NULL WHERE loan_int_rate = '';
```
5. Run the rest of the queries one at a time.

With the `sqlite3` command line it's:

```bash
sqlite3 credit_risk.db
.mode csv
.import --skip 1 data/processed/credit_risk_cleaned.csv credit_risk
```

The `.import` command brings blanks in as empty strings, so run the two UPDATE statements above afterwards.

## What's in there

25 queries: overall KPIs, default rate by grade, purpose, home ownership, prior default, income band, loan size band, age and employment length, loan-to-income, a few two-way breakdowns (grade x loan-to-income, income x purpose) and exposure by segment.

## Columns worth knowing

- `loan_status` / `default_flag`: 1 = default. `default_flag` is a copy so `AVG(default_flag)` gives the default rate directly.
- `loan_percent_income` comes from the source file as-is. For about 390 loans it differs from loan amount / income by more than 0.01, so I didn't recompute it.
- `loan_int_rate` is NULL for 3,094 loans, and `AVG` skips NULLs.
