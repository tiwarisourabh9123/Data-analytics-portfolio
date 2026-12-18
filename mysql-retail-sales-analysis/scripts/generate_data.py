"""
Generate a reproducible synthetic dataset for an online retail store
and write it as MySQL INSERT statements to db/init/02_seed_data.sql.

Usage:  python scripts/generate_data.py
The random seed is fixed, so everyone gets identical data.
"""
import random
from datetime import date, datetime, timedelta
from pathlib import Path

random.seed(42)

OUT = Path(__file__).resolve().parent.parent / "db" / "init" / "02_seed_data.sql"

N_CUSTOMERS = 1200
START, END = date(2023, 1, 1), date(2024, 12, 31)

FIRST = ["Aarav", "Vivaan", "Aditya", "Arjun", "Rohan", "Karan", "Rahul", "Amit", "Sanjay", "Vikram",
         "Ananya", "Diya", "Isha", "Kavya", "Meera", "Neha", "Pooja", "Priya", "Riya", "Sneha",
         "Tanvi", "Nikhil", "Manish", "Deepak", "Suresh", "Anjali", "Divya", "Shreya", "Varun", "Yash"]
LAST = ["Sharma", "Verma", "Gupta", "Singh", "Patel", "Mehta", "Iyer", "Reddy", "Nair", "Joshi",
        "Khan", "Das", "Bose", "Chopra", "Malhotra", "Tiwari", "Mishra", "Pandey", "Yadav", "Kulkarni"]
CITIES = [  # city, state, weight
    ("Mumbai", "Maharashtra", 14), ("Pune", "Maharashtra", 7), ("Delhi", "Delhi", 14),
    ("Bengaluru", "Karnataka", 12), ("Hyderabad", "Telangana", 8), ("Chennai", "Tamil Nadu", 8),
    ("Kolkata", "West Bengal", 7), ("Ahmedabad", "Gujarat", 6), ("Jaipur", "Rajasthan", 4),
    ("Lucknow", "Uttar Pradesh", 5), ("Noida", "Uttar Pradesh", 5), ("Indore", "Madhya Pradesh", 3),
    ("Bhopal", "Madhya Pradesh", 3), ("Kochi", "Kerala", 3), ("Chandigarh", "Chandigarh", 3),
]

CATALOG = {  # category -> [(product, price_low, price_high)]
    "Electronics": [("Wireless Earbuds", 1499, 3999), ("Bluetooth Speaker", 1299, 4499), ("Smart Watch", 2999, 8999),
                    ("Power Bank 20000mAh", 1199, 2199), ("USB-C Charger 65W", 999, 1999), ("Webcam Full HD", 1799, 3499),
                    ("Gaming Mouse", 799, 2499), ("Mechanical Keyboard", 1999, 5999)],
    "Home & Kitchen": [("Air Fryer 4L", 3499, 6999), ("Electric Kettle", 699, 1599), ("Mixer Grinder", 2199, 4999),
                       ("Non-stick Cookware Set", 1799, 3999), ("Vacuum Flask 1L", 499, 1199), ("LED Table Lamp", 599, 1499),
                       ("Bedsheet Set", 899, 2499), ("Storage Container Set", 399, 999)],
    "Fashion": [("Cotton T-Shirt", 399, 899), ("Slim Fit Jeans", 999, 2499), ("Running Shoes", 1499, 4499),
                ("Hooded Sweatshirt", 899, 2199), ("Leather Wallet", 499, 1499), ("Sunglasses", 599, 1999),
                ("Backpack 30L", 899, 2499), ("Formal Shirt", 799, 1999)],
    "Beauty": [("Vitamin C Serum", 399, 999), ("Sunscreen SPF 50", 299, 799), ("Beard Trimmer", 899, 1999),
               ("Hair Dryer", 799, 1999), ("Face Wash Combo", 249, 599), ("Perfume 100ml", 699, 2499),
               ("Moisturiser 200ml", 299, 799), ("Hair Oil 500ml", 199, 499)],
    "Sports": [("Yoga Mat", 499, 1499), ("Dumbbell Set 10kg", 999, 2499), ("Badminton Racket Pair", 699, 2299),
               ("Football Size 5", 499, 1299), ("Resistance Bands", 299, 899), ("Skipping Rope", 149, 399),
               ("Water Bottle 1L", 249, 699), ("Fitness Tracker", 1499, 3999)],
    "Books": [("Data Analysis with SQL", 399, 799), ("Python for Beginners", 349, 699), ("Business Strategy Handbook", 449, 899),
              ("Personal Finance Basics", 299, 599), ("Mystery Novel Box Set", 599, 1299), ("Kids Story Collection", 249, 599),
              ("Productivity Journal", 199, 499), ("Cookbook Classics", 349, 799)],
}

# Products that are often bought together (builds real "basket" signal into the data)
COMPANIONS = {
    "Yoga Mat": "Resistance Bands", "Wireless Earbuds": "Power Bank 20000mAh", "Smart Watch": "USB-C Charger 65W",
    "Gaming Mouse": "Mechanical Keyboard", "Air Fryer 4L": "Non-stick Cookware Set", "Running Shoes": "Water Bottle 1L",
    "Hair Dryer": "Hair Oil 500ml", "Python for Beginners": "Data Analysis with SQL", "Vitamin C Serum": "Sunscreen SPF 50",
    "Mixer Grinder": "Storage Container Set",
}

PAYMENTS = [("UPI", 40), ("Credit Card", 20), ("Debit Card", 15), ("Cash on Delivery", 18), ("Net Banking", 7)]
STATUS_BY_PAYMENT_CANCEL = {"Cash on Delivery": 0.13}  # COD cancels more often


def wchoice(pairs):
    items, weights = zip(*[(p[:-1] if len(p) > 2 else p[0], p[-1]) for p in pairs])
    return random.choices(items, weights)[0]


def esc(s):
    return s.replace("\\", "\\\\").replace("'", "''")


def month_weight(d):
    # Seasonality: festive Oct-Dec peak, small summer dip, year-over-year growth
    base = {1: .85, 2: .8, 3: .9, 4: .85, 5: .8, 6: .75, 7: .8, 8: .9, 9: .95, 10: 1.35, 11: 1.6, 12: 1.4}[d.month]
    growth = 1.0 + 0.35 * ((d.year - 2023) + d.month / 12) / 2
    return base * growth


# ---------------------------------------------------------------- customers
customers = []
for cid in range(1, N_CUSTOMERS + 1):
    fn, ln = random.choice(FIRST), random.choice(LAST)
    city, state = wchoice([(c, s, w) for c, s, w in CITIES])
    # signups spread over the period, front-loaded a bit
    span = (END - START).days - 30
    signup = START + timedelta(days=int(random.betavariate(1.2, 1.8) * span))
    customers.append((cid, fn, ln, f"{fn.lower()}.{ln.lower()}{cid}@example.com", city, state, signup))

# ----------------------------------------------------------------- products
products, pid = [], 1
for cat, items in CATALOG.items():
    for name, lo, hi in items:
        price = round(random.uniform(lo, hi) / 10) * 10 - 1  # price points like 1499
        cost = round(price * random.uniform(0.55, 0.80), 2)
        products.append((pid, name, cat, float(price), cost))
        pid += 1
pop_weights = [1 / (i + 1) ** 0.6 for i in range(len(products))]
random.shuffle(pop_weights)  # which products are the bestsellers is random

# ------------------------------------------------------------------- orders
orders, items = [], []
oid = oiid = 0
raw_orders = []
MAX_W = 2.4   # upper bound of month_weight(), used for thinning
for (cid, *_rest, signup) in customers:
    # each customer has their own purchase rate (orders / year): heavy-tailed, so a few loyal fans
    rate_per_day = random.lognormvariate(1.0, 0.85) / 365
    d = datetime.combine(signup, datetime.min.time())
    first = True
    while True:
        # non-homogeneous Poisson process via thinning: candidate gaps at the max rate,
        # accepted with probability proportional to the seasonal weight
        d += timedelta(days=random.expovariate(rate_per_day * MAX_W))
        if d.date() > END:
            break
        if first or random.random() < month_weight(d.date()) / MAX_W:
            first = False
            hour = random.choices(range(24), [1,1,1,1,1,1,2,3,4,5,6,6,6,6,6,6,6,6,6,6,7,8,7,4])[0]
            raw_orders.append((cid, datetime(d.year, d.month, d.day, hour, random.randint(0, 59), random.randint(0, 59))))
raw_orders.sort(key=lambda x: x[1])

for cid, ts in raw_orders:
    oid += 1
    pay = wchoice(PAYMENTS)
    cancel_p = STATUS_BY_PAYMENT_CANCEL.get(pay, 0.05)
    r = random.random()
    status = "Cancelled" if r < cancel_p else "Returned" if r < cancel_p + 0.045 else "Delivered"
    orders.append((oid, cid, ts, status, pay))
    k = random.choices([1, 2, 3, 4], [50, 30, 15, 5])[0]
    chosen = set()
    while len(chosen) < k:
        chosen.add(random.choices(range(len(products)), pop_weights)[0])
    name_to_idx = {p[1]: i for i, p in enumerate(products)}
    for idx in list(chosen):
        comp = COMPANIONS.get(products[idx][1])
        if comp and random.random() < 0.55:
            chosen.add(name_to_idx[comp])
    festive = ts.month in (10, 11)
    for idx in chosen:
        oiid += 1
        p = products[idx]
        qty = random.choices([1, 2, 3], [75, 18, 7])[0]
        disc = random.choices([0, 5, 10, 15, 20], [45, 20, 18, 10, 7] if not festive else [20, 15, 25, 22, 18])[0]
        items.append((oiid, oid, p[0], qty, p[3], disc))

# ------------------------------------------------------------------- output
def batches(rows, size=500):
    for i in range(0, len(rows), size):
        yield rows[i:i + size]

lines = ["-- Auto-generated by scripts/generate_data.py (seed=42). Do not edit by hand.",
         "SET NAMES utf8mb4;", "USE retail_db;", ""]

def emit(table, cols, rows, fmt):
    for b in batches(rows):
        lines.append(f"INSERT INTO {table} ({cols}) VALUES")
        lines.append(",\n".join("  (" + fmt(r) + ")" for r in b) + ";")
    lines.append("")

emit("customers", "customer_id, first_name, last_name, email, city, state, signup_date", customers,
     lambda r: f"{r[0]}, '{esc(r[1])}', '{esc(r[2])}', '{esc(r[3])}', '{esc(r[4])}', '{esc(r[5])}', '{r[6]}'")
emit("products", "product_id, product_name, category, unit_price, unit_cost", products,
     lambda r: f"{r[0]}, '{esc(r[1])}', '{esc(r[2])}', {r[3]:.2f}, {r[4]:.2f}")
emit("orders", "order_id, customer_id, order_date, status, payment_method", orders,
     lambda r: f"{r[0]}, {r[1]}, '{r[2]:%Y-%m-%d %H:%M:%S}', '{r[3]}', '{esc(r[4])}'")
emit("order_items", "order_item_id, order_id, product_id, quantity, unit_price, discount_pct", items,
     lambda r: f"{r[0]}, {r[1]}, {r[2]}, {r[3]}, {r[4]:.2f}, {r[5]}")

OUT.write_text("\n".join(lines), encoding="utf-8")
print(f"customers={len(customers)} products={len(products)} orders={len(orders)} items={len(items)} -> {OUT}")
