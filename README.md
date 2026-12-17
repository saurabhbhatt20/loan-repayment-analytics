# One Payment Behind | Loan Repayment Analytics

**What happens next month to loans that are 30–59 days overdue?**

In Freddie Mac’s 2022 performance sample, the share that improved to under 30 days overdue fell from **41.9% in 2024 to 37.2% in 2025**. Most of the shift was toward staying 30–59 days overdue. The share falling further behind changed little.

![Power BI dashboard showing next-month outcomes for 22,928 overdue loan observations](screenshots/powerbi_dashboard.png)
## Explore the Project

| Resource | Access |
|---|---|
| Interactive Power BI Dashboard | [Power BI Report (.pbix)](powerbi/Loan%20Repayment%20Analysis.pbix) |
| Excel Analysis and Validation | [Excel Workbook (.xlsx)](excel/Loan_Repayment_Analysis.xlsx) |
| Aggregated Datasets | [View Processed Data](data/processed/) |
| SQL Analysis | [View SQL Scripts](sql/) |

Download the Power BI report and open it in Power BI Desktop to explore the interactive dashboard, apply year and month filters and analyse repayment outcomes.

## Year-over-year changes

| Starting year | Loan-months | Improved | Stayed 30–59 days overdue | Fell further behind |
|---|---:|---:|---:|---:|
| 2024 | 6,767 | 41.9% | 40.0% | 18.1% |
| 2025 | 7,052 | 37.2% | 44.5% | 18.3% |

For January–May 2026, 578 of 2,945 observations fell further behind (19.6%), up from 493 of 2,799 (17.6%) in the same months of 2025. Comparing the same five months avoids comparing a partial year with a full one.

**Proposed test** — Compare early payment reminders and offers of repayment assistance with usual outreach. Track the share improving and the share falling further behind after one month. These historical results do not establish the effect of outreach.

## How to read the results

Each qualifying loan counts once per starting month. A loan can qualify again in another month. The analysis covers 51 starting months from March 2022 through May 2026, with follow-up through June 2026.

| Next-month outcome | Status code | Loan-months | Share |
|---|---|---:|---:|
| Improved to under 30 days overdue | 00 | 9,702 | 42.32% |
| Stayed 30–59 days overdue | 01 | 9,004 | 39.27% |
| Fell further behind | 02 or 03 | 4,215 | 18.38% |
| Other or unreported | Other or missing | 7 | 0.03% |
| **Total** | | **22,928** | **100%** |

Each rate uses all qualifying loan-months in its period, including other or unreported outcomes. The annual comparison shows the three main outcomes. The sample follows one vintage as it ages, so changes may reflect shifts in which loans remain in the sample.

## Monthly trends in Excel

![Monthly counts, trend chart and findings from March 2022 through May 2026](screenshots/excel_monthly_trends.png)

## Workflow

1. **Python and pandas** read the pipe-delimited performance file, preserve leading zeros in status codes and prepare monthly dates for MySQL.
2. **MySQL 8** enforces one row per loan and month. A left join matches each starting loan to the same loan exactly one calendar month later. Missing records stay in the denominator. The final reporting month supplies outcomes only.
3. **Excel** uses Power Query, a PivotTable and a trend chart to summarise the outcomes. Monthly Validation checks a single month against the Python output.
4. **Power BI** presents the repayment outcomes in the interactive *One Payment Behind* dashboard.

## Reproduce the analysis

Obtain the Freddie Mac Single-Family Loan-Level Dataset 2022 performance sample separately. Place the pipe-delimited file at `data/raw/sample_perf_2022.txt`. Results may vary with the reporting cutoff.

From the project root, run the following commands with Python 3.

```sh
python -m pip install pandas
python prepare_mysql_csv.py
python inspect_data.py
```

In MySQL Workbench, run the scripts in order.

| Script | Action |
|---|---|
| `sql/01_database_setup.sql` | Create the schema and table. |
| `sql/02_data_validation.sql` | For an empty table, check the permitted import directory, copy `data/processed/monthly_repayments.csv` there and adjust the commented import block before running it once. Skip the import for a populated table. Run the validation queries. |
| `sql/03_repayment_analysis.sql` | Create the monthly outcomes view once. If it already exists, query it directly. |

Export the following result with headers to `data/processed/monthly_repayment_outcomes.csv`.

```sql
SELECT starting_month, next_month_status, loan_count
FROM loan_repayment_analytics.monthly_repayment_outcomes
ORDER BY starting_month, next_month_status;
```

Import the status as text, the starting month as a date and the count as a whole number. Group statuses using the table above. Sum `loan_count` by starting month and outcome. The project export contains 186 grouped rows.

## Validation example

Of 645 loans that were 30–59 days overdue in June 2024, July records showed 264 improved, 259 stayed in the same range, 121 reached 60–89 days and one reached 90–119 days. The last two groups sum to 122 in the monthly chart.

Excel recalculates each share using the count divided by 645. All four shares match the source to one decimal place. Rounding the four percentages separately gives 100.1%.

![June to July 2024 validation showing all four calculated shares match the source](screenshots/excel_validation.png)

## Data Availability

This repository includes aggregated repayment outcomes, the Excel workbook and the interactive Power BI report. Original loan-level records are excluded due to dataset redistribution considerations and file size.

[Access the original Freddie Mac dataset](https://www.freddiemac.com/research/datasets/sf-loanlevel-dataset)
