-- MySQL 8.0 | Next-month repayment outcomes for Power BI
USE loan_repayment_analytics;

-- Create this view once after setting up the monthly_repayments table.
-- Each loan can contribute once per starting month.
CREATE VIEW monthly_repayment_outcomes AS
SELECT
    start_month.reporting_month AS starting_month,
    next_month.repayment_status AS next_month_status,
    COUNT(*) AS loan_count
FROM monthly_repayments AS start_month
-- Keep the starting loan even if its next monthly record is missing.
-- In that case, next_month_status is NULL.
LEFT JOIN monthly_repayments AS next_month
    ON next_month.loan_id = start_month.loan_id
   AND next_month.reporting_month = DATE_ADD(start_month.reporting_month, INTERVAL 1 MONTH)
-- Start with loans 30–59 days overdue.
WHERE start_month.repayment_status = '01'
  -- The last month can supply outcomes but has no follow-up month of its own.
  AND start_month.reporting_month < (
      SELECT MAX(reporting_month)
      FROM monthly_repayments
  )
GROUP BY start_month.reporting_month, next_month.repayment_status
ORDER BY starting_month, next_month_status;
