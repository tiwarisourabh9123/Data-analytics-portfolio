"""Quick pandas check of the headline numbers shown in the dashboard."""
from pathlib import Path
import pandas as pd

root = Path(__file__).parent / "dataset"
details = pd.read_csv(root / "Details.csv")
orders = pd.read_csv(root / "Orders.csv")
df = details.merge(orders, on="Order ID", how="left")

print(df[["Amount", "Profit", "Quantity"]].sum(), end="\n\n")
print(df.groupby("Category")[["Amount", "Profit"]].sum(), end="\n\n")
print(df.groupby("Sub-Category")["Profit"].sum().sort_values(), end="\n\n")
print(df["PaymentMode"].value_counts(), end="\n\n")
print(df.groupby("State")["Amount"].sum().sort_values(ascending=False).head(5))
