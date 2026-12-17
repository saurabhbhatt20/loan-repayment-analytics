"""Check what happened to the same overdue loans one month later."""
import csv
from pathlib import Path

import pandas as pd

# Change just this date to check a different month.
start = pd.Timestamp("2024-06-01")
previous = start - pd.DateOffset(months=1)
following = start + pd.DateOffset(months=1)

# 1. Read the first four columns. Keep codes like 01 as text.
data = Path(__file__).resolve().parent / "data"
loans = pd.read_csv(
    data / "raw/sample_perf_2022.txt",
    sep="|",
    header=None,
    usecols=[0, 1, 2, 3],
    dtype=str,
    keep_default_na=False,
)
loans.columns = ["loan_id", "month", "balance", "status"]

# 2. Preview the first record and one loan's history.
first = loans.iloc[0]
print("Loan ID:", first["loan_id"])
print("Reporting month:", first["month"])
print("Outstanding balance (USD):", first["balance"])
print("Repayment status:", first["status"])

example = loans[loans["loan_id"] == "F22Q10001717"]
print("\nReporting month | Repayment status")
for index, row in example.iterrows():
    if previous.strftime("%Y%m") <= row["month"] <= following.strftime("%Y%m"):
        print(row["month"], "         |", row["status"])

# 3. Find loans that were 30–59 days overdue in the starting month.
current_month = loans[loans["month"] == start.strftime("%Y%m")]
overdue = current_month[current_month["status"] == "01"]
loan_ids = overdue["loan_id"].unique()

# 4. Find these same loans in the very next month.
next_month = loans[loans["month"] == following.strftime("%Y%m")]
matches = next_month[next_month["loan_id"].isin(loan_ids)]
improved = matches[matches["status"] == "00"]
counts = matches["status"].value_counts().sort_index()

# 5. Show the results.
start_name = start.month_name()
end_name = following.month_name()
print(f"Loans 30–59 days overdue in {start_name} {start.year}:", len(overdue))
print(f"Overdue in {start_name}:", len(loan_ids))
print(f"Of those, below 30 days overdue in {end_name}:", improved["loan_id"].nunique())
for status, count in counts.items():
    print(status, count)
print(f"Total loans found in {end_name}:", len(matches))

# 6. Save each outcome as a percentage of the original overdue group.
output = data / "processed"
output.mkdir(exist_ok=True)
filename = f"{start_name}_to_{end_name}_{following.year}.csv".lower()
with open(output / filename, "w", newline="", encoding="utf-8") as file:
    writer = csv.writer(file)
    writer.writerow([end_name + " outcome", "Loan count", "Share of " + start_name + " group (%)"])
    for status, count in counts.items():
        share = round(count / len(loan_ids) * 100, 1)
        writer.writerow(["Status " + status, count, share])
