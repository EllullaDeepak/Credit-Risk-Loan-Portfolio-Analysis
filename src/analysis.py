"""
Cleans the raw credit risk CSV and rebuilds everything in data/processed/,
reports/ and images/.

Run from anywhere:  python src/analysis.py
Needs data/raw/credit_risk_dataset.csv (not in the repo, see README).
"""
from pathlib import Path

import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")  # save charts to files, no window needed
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw" / "credit_risk_dataset.csv"
PROCESSED = ROOT / "data" / "processed"
REPORTS = ROOT / "reports"
IMAGES = ROOT / "images"
for folder in (PROCESSED, REPORTS, IMAGES):
    folder.mkdir(parents=True, exist_ok=True)

if not RAW.exists():
    raise SystemExit(f"Raw file not found: {RAW}\nDownload it from Kaggle and put it there.")

df = pd.read_csv(RAW)
raw_rows = len(df)

# ---- cleaning -------------------------------------------------------------
dupes = int(df.duplicated().sum())
df = df.drop_duplicates()

# a handful of ages are 123 / 144, clearly typos, so drop those rows
bad_age = df["person_age"] > 100
df = df[~bad_age].copy()

# employment length: 123 years, or longer than (age - 14), can't be right.
# Blank it out instead of dropping the whole loan.
bad_emp = df["person_emp_length"].notna() & (
    (df["person_emp_length"] > 60) | (df["person_emp_length"] > df["person_age"] - 14)
)
df.loc[bad_emp, "person_emp_length"] = np.nan

# missing interest rates / employment lengths are left as NaN on purpose

df["loan_status_label"] = df["loan_status"].map({0: "Non-default", 1: "Default"})
df["default_flag"] = df["loan_status"]
df["income_band"] = pd.cut(
    df["person_income"],
    bins=[-np.inf, 25_000, 50_000, 75_000, 100_000, np.inf],
    labels=["Under 25K", "25K-50K", "50K-75K", "75K-100K", "100K+"],
    right=False,
).astype(str)
df["loan_amount_band"] = pd.cut(
    df["loan_amnt"],
    bins=[-np.inf, 5_000, 10_000, 15_000, 20_000, np.inf],
    labels=["Under 5K", "5K-10K", "10K-15K", "15K-20K", "20K+"],
    right=False,
).astype(str)

df.to_csv(PROCESSED / "credit_risk_cleaned.csv", index=False)

# ---- headline numbers -----------------------------------------------------
n = len(df)
defaults = int(df["default_flag"].sum())
summary = pd.DataFrame([{
    "source_rows": raw_rows,
    "exact_duplicate_rows_removed": dupes,
    "invalid_age_rows_removed": int(bad_age.sum()),
    "invalid_employment_length_values_set_missing": int(bad_emp.sum()),
    "cleaned_rows": n,
    "columns_after_features": df.shape[1],
    "defaults": defaults,
    "non_defaults": n - defaults,
    "default_rate_pct": round(defaults / n * 100, 2),
    "average_loan_amount": round(df["loan_amnt"].mean(), 2),
    "median_loan_amount": round(df["loan_amnt"].median(), 2),
    "average_annual_income": round(df["person_income"].mean(), 2),
    "average_interest_rate_pct_non_null": round(df["loan_int_rate"].mean(), 2),
    "missing_interest_rate_rows": int(df["loan_int_rate"].isna().sum()),
    "missing_employment_length_rows": int(df["person_emp_length"].isna().sum()),
    "total_loan_amount": int(df["loan_amnt"].sum()),
}])
summary.to_csv(REPORTS / "cleaning_and_kpi_summary.csv", index=False)
print(summary.T.to_string(header=False))


# ---- default rate by segment ---------------------------------------------
def default_rate_by(column):
    out = df.groupby(column).agg(
        loan_count=("default_flag", "size"),
        default_count=("default_flag", "sum"),
        default_rate_pct=("default_flag", "mean"),
    ).reset_index()
    out["default_rate_pct"] = (out["default_rate_pct"] * 100).round(2)
    return out


segments = {
    "grade": "loan_grade",
    "purpose": "loan_intent",
    "home_ownership": "person_home_ownership",
    "income_band": "income_band",
    "prior_default": "cb_person_default_on_file",
}
tables = {}
for name, column in segments.items():
    tables[name] = default_rate_by(column)
    tables[name].to_csv(REPORTS / f"default_rate_by_{name}.csv", index=False)
    print(f"\nDefault rate by {name}\n", tables[name].to_string(index=False))

# ---- charts ---------------------------------------------------------------
grade = tables["grade"]  # already in A..G order
fig, ax = plt.subplots(figsize=(8, 5))
ax.bar(grade["loan_grade"], grade["default_rate_pct"], color="#4c72b0")
ax.set_title("Default rate by loan grade")
ax.set_xlabel("Loan grade")
ax.set_ylabel("Default rate (%)")
for x, rate, cnt in zip(grade["loan_grade"], grade["default_rate_pct"], grade["loan_count"]):
    ax.text(x, rate + 1, f"n={cnt:,}", ha="center", fontsize=8)
fig.tight_layout()
fig.savefig(IMAGES / "default_rate_by_grade.png", dpi=150)
plt.close(fig)

purpose = tables["purpose"].sort_values("default_rate_pct")
fig, ax = plt.subplots(figsize=(9, 5))
ax.barh(purpose["loan_intent"], purpose["default_rate_pct"], color="#4c72b0")
ax.set_title("Default rate by loan purpose")
ax.set_xlabel("Default rate (%)")
fig.tight_layout()
fig.savefig(IMAGES / "default_rate_by_purpose.png", dpi=150)
plt.close(fig)

income = tables["income_band"].set_index("income_band").loc[
    ["Under 25K", "25K-50K", "50K-75K", "75K-100K", "100K+"]
]
fig, ax = plt.subplots(figsize=(8, 5))
ax.bar(income.index, income["default_rate_pct"], color="#4c72b0")
ax.set_title("Default rate by annual income")
ax.set_xlabel("Income band")
ax.set_ylabel("Default rate (%)")
fig.tight_layout()
fig.savefig(IMAGES / "default_rate_by_income_band.png", dpi=150)
plt.close(fig)

print("\nDone. Cleaned data, report CSVs and charts rewritten.")
