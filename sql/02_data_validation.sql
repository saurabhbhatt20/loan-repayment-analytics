-- MySQL 8.0 | Import and validate monthly loan records
USE loan_repayment_analytics;

-- Optional first import only. Skip this section if the table already contains data.
-- Check which directory the MySQL server allows for imports.
SHOW VARIABLES LIKE 'secure_file_priv';

-- Place monthly_repayments.csv in the allowed folder and adjust the path below.
-- Remove the two block comment markers only for a first import into an empty table.
/*
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/monthly_repayments.csv'
INTO TABLE monthly_repayments
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(loan_id, reporting_month, outstanding_balance, @status)
SET repayment_status = TRIM(TRAILING '\r' FROM @status);
*/

-- 1. A loan can appear in more than one reporting month.
SELECT COUNT(*) AS monthly_records,
       COUNT(DISTINCT loan_id) AS unique_loans
FROM monthly_repayments;

-- 2. Count loans that were 30–59 days overdue in June 2024.
-- Expected for the project sample: 645.
SELECT COUNT(*) AS june_overdue_loans
FROM monthly_repayments
WHERE reporting_month = '2024-06-01'
  AND repayment_status = '01';

-- 3. Find July outcomes for those same June loans.
-- LEFT JOIN keeps June loans even if July has no matching record.
-- Expected counts: 00 = 264, 01 = 259, 02 = 121, 03 = 1.
SELECT july.repayment_status AS next_month_status,
       COUNT(*) AS loan_count
FROM monthly_repayments AS june
LEFT JOIN monthly_repayments AS july
    ON june.loan_id = july.loan_id
   AND july.reporting_month = DATE_ADD(june.reporting_month, INTERVAL 1 MONTH)
WHERE june.reporting_month = '2024-06-01'
  AND june.repayment_status = '01'
GROUP BY july.repayment_status
ORDER BY july.repayment_status;
