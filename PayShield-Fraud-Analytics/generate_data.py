"""Create synthetic payment data (no real people or accounts)."""
import csv
import random
from datetime import datetime, timedelta
from pathlib import Path

random.seed(42)
OUT = Path(__file__).parent / "data"
OUT.mkdir(exist_ok=True)
STATES = ["Karnataka", "Maharashtra", "Tamil Nadu", "Delhi", "Telangana", "Gujarat"]
CATEGORIES = ["Grocery", "Electronics", "Travel", "Gaming", "Fuel", "Fashion"]
CHANNELS = ["UPI", "Card", "NetBanking", "Wallet"]

def save(name, header, rows):
    with open(OUT / name, "w", newline="") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(header)
        writer.writerows(rows)

save("customers.csv", ["customer_id", "age", "state"],
     [(i, random.randint(18, 70), random.choice(STATES)) for i in range(1, 2001)])
merchants = [(i, f"Merchant_{i:03}", random.choice(CATEGORIES)) for i in range(1, 101)]
save("merchants.csv", ["merchant_id", "merchant_name", "category"], merchants)

rows = []
for i in range(1, 50001):
    merchant = random.choice(merchants)
    when = datetime(2026, 1, 1) + timedelta(seconds=random.randrange(334 * 86400))
    amount = round(random.lognormvariate(7, 1.1), 2)
    # Built-in patterns: these raise the chance of fraud.
    risk = 0.008
    if when.hour < 5:
        risk += 0.025
    if amount > 5000:
        risk += 0.03
    if merchant[2] in ("Gaming", "Electronics"):
        risk += 0.012
    rows.append((i, random.randint(1, 2000), merchant[0], when.strftime("%Y-%m-%d %H:%M:%S"),
                 amount, random.choice(CHANNELS), int(random.random() < risk)))
save("transactions.csv", ["transaction_id", "customer_id", "merchant_id", "txn_time",
                          "amount", "channel", "is_fraud"], rows)
print("Done: CSV files are in the data folder.")
