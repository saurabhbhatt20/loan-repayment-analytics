-- Loan repayment analysis | MySQL 8.0
-- Create the database and select it for this session.
CREATE DATABASE IF NOT EXISTS loan_repayment_analytics;
USE loan_repayment_analytics;

-- Each loan can have one record per reporting month.
-- Store status as text to preserve codes such as '00' and '01'.
CREATE TABLE IF NOT EXISTS monthly_repayments (
    loan_id VARCHAR(20) NOT NULL,
    reporting_month DATE NOT NULL,
    outstanding_balance DECIMAL(15, 2),
    repayment_status VARCHAR(3),
    PRIMARY KEY (loan_id, reporting_month)
);

-- Check the active database and table structure before importing the CSV.
SELECT DATABASE() AS active_database;
DESCRIBE monthly_repayments;
