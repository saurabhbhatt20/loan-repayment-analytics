"""Prepare all months for MySQL."""
from pathlib import Path

import pandas as pd

data = Path(__file__).resolve().parent / "data"

# 1. Read the four columns we need for every month.
loans = pd.read_csv(
    data / "raw/sample_perf_2022.txt",
    sep="|",
    header=None,
    usecols=[0, 1, 2, 3],
    dtype=str,
)
loans.columns = ["loan_id", "reporting_month", "outstanding_balance", "repayment_status"]

# 2. Convert a month like 202406 to 2024-06-01.
loans["reporting_month"] = pd.to_datetime(loans["reporting_month"], format="%Y%m")

# 3. Save the CSV for MySQL.
output = data / "processed"
output.mkdir(exist_ok=True)
loans.to_csv(output / "monthly_repayments.csv", index=False)
print(f"Monthly records written: {len(loans):,}")
