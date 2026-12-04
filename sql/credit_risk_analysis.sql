-- Credit risk loan portfolio analysis (SQLite)
-- Table: credit_risk  (import data/processed/credit_risk_cleaned.csv, see README_SQL.md)
-- loan_status / default_flag: 1 = default, 0 = non-default

-- 01. Portfolio KPIs
SELECT
    COUNT(*) AS total_loans,
    SUM(default_flag) AS defaulted_loans,
    COUNT(*) - SUM(default_flag) AS non_defaulted_loans,
    ROUND(100.0 * SUM(default_flag) / COUNT(*), 2) AS default_rate_pct,
    ROUND(AVG(loan_amnt), 2) AS average_loan_amount,
    ROUND(AVG(person_income), 2) AS average_annual_income,
    ROUND(AVG(loan_int_rate), 2) AS average_interest_rate_pct,
    SUM(loan_amnt) AS total_loan_amount
FROM credit_risk;

-- 02. Default vs non-default loan count
SELECT loan_status_label, COUNT(*) AS loan_count
FROM credit_risk
GROUP BY loan_status_label;

-- 03. Default rate by loan grade
SELECT loan_grade, COUNT(*) AS loan_count,
       SUM(default_flag) AS default_count,
       ROUND(100.0 * AVG(default_flag), 2) AS default_rate_pct,
       ROUND(AVG(loan_int_rate), 2) AS avg_interest_rate_pct
FROM credit_risk
GROUP BY loan_grade
ORDER BY loan_grade;

-- 04. Default rate by loan purpose
SELECT loan_intent, COUNT(*) AS loan_count,
       ROUND(100.0 * AVG(default_flag), 2) AS default_rate_pct,
       ROUND(AVG(loan_amnt), 2) AS avg_loan_amount
FROM credit_risk
GROUP BY loan_intent
ORDER BY default_rate_pct DESC;

-- 05. Default rate by home ownership
SELECT person_home_ownership, COUNT(*) AS loan_count,
       ROUND(100.0 * AVG(default_flag), 2) AS default_rate_pct
FROM credit_risk
GROUP BY person_home_ownership
ORDER BY default_rate_pct DESC;

-- 06. Default rate by prior default history
SELECT cb_person_default_on_file, COUNT(*) AS loan_count,
       ROUND(100.0 * AVG(default_flag), 2) AS default_rate_pct
FROM credit_risk
GROUP BY cb_person_default_on_file;

-- 07. Default rate by income band
SELECT income_band, COUNT(*) AS loan_count,
       ROUND(100.0 * AVG(default_flag), 2) AS default_rate_pct
FROM credit_risk
GROUP BY income_band
ORDER BY CASE income_band
    WHEN 'Under 25K' THEN 1 WHEN '25K-50K' THEN 2
    WHEN '50K-75K' THEN 3 WHEN '75K-100K' THEN 4 ELSE 5 END;

-- 08. Default rate by loan amount band
SELECT loan_amount_band, COUNT(*) AS loan_count,
       ROUND(100.0 * AVG(default_flag), 2) AS default_rate_pct,
       ROUND(AVG(loan_percent_income), 3) AS avg_loan_to_income_ratio
FROM credit_risk
GROUP BY loan_amount_band
ORDER BY MIN(loan_amnt);

-- 09. Average loan amount by outcome
SELECT loan_status_label, COUNT(*) AS loan_count,
       ROUND(AVG(loan_amnt), 2) AS avg_loan_amount,
       ROUND(AVG(person_income), 2) AS avg_annual_income
FROM credit_risk
GROUP BY loan_status_label;

-- 10. Interest rate by outcome
SELECT loan_status_label, COUNT(loan_int_rate) AS records_with_rate,
       ROUND(AVG(loan_int_rate), 2) AS avg_interest_rate_pct
FROM credit_risk
GROUP BY loan_status_label;

-- 11. Default rate by age band
SELECT
    CASE
      WHEN person_age < 25 THEN 'Under 25'
      WHEN person_age < 35 THEN '25-34'
      WHEN person_age < 45 THEN '35-44'
      WHEN person_age < 55 THEN '45-54'
      ELSE '55+'
    END AS age_band,
    COUNT(*) AS loan_count,
    ROUND(100.0 * AVG(default_flag), 2) AS default_rate_pct
FROM credit_risk
GROUP BY age_band
ORDER BY MIN(person_age);

-- 12. Default rate by employment length
SELECT
    CASE
      WHEN person_emp_length IS NULL THEN 'Unknown'
      WHEN person_emp_length < 2 THEN 'Under 2 years'
      WHEN person_emp_length < 5 THEN '2-4 years'
      WHEN person_emp_length < 10 THEN '5-9 years'
      ELSE '10+ years'
    END AS employment_band,
    COUNT(*) AS loan_count,
    ROUND(100.0 * AVG(default_flag), 2) AS default_rate_pct
FROM credit_risk
GROUP BY employment_band
ORDER BY MIN(COALESCE(person_emp_length, 999));

-- 13. High loan-to-income ratio (>= 0.40)
SELECT COUNT(*) AS high_lti_loans,
       ROUND(100.0 * AVG(default_flag), 2) AS default_rate_pct,
       ROUND(AVG(loan_amnt), 2) AS avg_loan_amount
FROM credit_risk
WHERE loan_percent_income >= 0.40;

-- 14. Compare high and lower loan-to-income groups
SELECT
    CASE WHEN loan_percent_income >= 0.40 THEN '40% or higher'
         ELSE 'Below 40%' END AS lti_group,
    COUNT(*) AS loan_count,
    ROUND(100.0 * AVG(default_flag), 2) AS default_rate_pct
FROM credit_risk
GROUP BY lti_group;

-- 15. Top 10 loan purpose + grade combinations by default rate (minimum 100 loans)
SELECT loan_intent, loan_grade, COUNT(*) AS loan_count,
       ROUND(100.0 * AVG(default_flag), 2) AS default_rate_pct
FROM credit_risk
GROUP BY loan_intent, loan_grade
HAVING COUNT(*) >= 100
ORDER BY default_rate_pct DESC
LIMIT 10;

-- 16. Top 10 highest loan amounts (record-level review)
SELECT person_age, person_income, loan_intent, loan_grade,
       loan_amnt, loan_int_rate, loan_percent_income, loan_status_label
FROM credit_risk
ORDER BY loan_amnt DESC
LIMIT 10;

-- 17. Missing-value audit
SELECT
    SUM(CASE WHEN person_emp_length IS NULL THEN 1 ELSE 0 END) AS missing_employment_length,
    SUM(CASE WHEN loan_int_rate IS NULL THEN 1 ELSE 0 END) AS missing_interest_rate
FROM credit_risk;

-- 18. Loan grade portfolio mix
SELECT loan_grade, COUNT(*) AS loan_count,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM credit_risk), 2) AS portfolio_share_pct,
       SUM(loan_amnt) AS total_loan_amount
FROM credit_risk
GROUP BY loan_grade
ORDER BY loan_grade;

-- 19. Prior default flag x loan grade
SELECT cb_person_default_on_file, loan_grade,
       COUNT(*) AS loan_count,
       ROUND(100.0 * AVG(default_flag), 2) AS default_rate_pct
FROM credit_risk
GROUP BY cb_person_default_on_file, loan_grade
ORDER BY cb_person_default_on_file, loan_grade;

-- 20. Risk segmentation: grade and loan-to-income ratio
SELECT loan_grade,
       CASE WHEN loan_percent_income >= 0.40 THEN '40% or higher'
            ELSE 'Below 40%' END AS lti_group,
       COUNT(*) AS loan_count,
       ROUND(100.0 * AVG(default_flag), 2) AS default_rate_pct
FROM credit_risk
GROUP BY loan_grade, lti_group
HAVING COUNT(*) >= 50
ORDER BY loan_grade, lti_group;

-- 21. Income band x loan purpose (groups with 50+ loans)
SELECT income_band, loan_intent,
       COUNT(*) AS loan_count,
       SUM(default_flag) AS default_count,
       ROUND(100.0 * AVG(default_flag), 2) AS default_rate_pct
FROM credit_risk
GROUP BY income_band, loan_intent
HAVING COUNT(*) >= 50
ORDER BY default_rate_pct DESC;

-- 22. Portfolio exposure by home ownership
SELECT person_home_ownership, COUNT(*) AS loan_count,
       SUM(loan_amnt) AS total_loan_amount,
       ROUND(AVG(loan_amnt), 2) AS avg_loan_amount,
       ROUND(100.0 * AVG(default_flag), 2) AS default_rate_pct
FROM credit_risk
GROUP BY person_home_ownership
ORDER BY total_loan_amount DESC;

-- 23. Compare default and non-default loan-to-income ratio
SELECT loan_status_label, COUNT(*) AS loan_count,
       ROUND(AVG(loan_percent_income), 3) AS avg_loan_percent_income
FROM credit_risk
GROUP BY loan_status_label;

-- 24. Loan purposes ranked by total loan amount
SELECT loan_intent, COUNT(*) AS loan_count,
       SUM(loan_amnt) AS total_loan_amount,
       ROUND(100.0 * AVG(default_flag), 2) AS default_rate_pct
FROM credit_risk
GROUP BY loan_intent
ORDER BY total_loan_amount DESC;

-- 25. Summary by loan outcome and prior default history
SELECT loan_status_label, cb_person_default_on_file,
       COUNT(*) AS loan_count,
       ROUND(AVG(person_income), 2) AS avg_income,
       ROUND(AVG(loan_amnt), 2) AS avg_loan_amount,
       ROUND(AVG(loan_int_rate), 2) AS avg_interest_rate_pct
FROM credit_risk
GROUP BY loan_status_label, cb_person_default_on_file
ORDER BY loan_status_label, cb_person_default_on_file;
