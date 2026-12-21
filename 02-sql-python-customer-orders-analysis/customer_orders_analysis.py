"""
Customer Orders Analysis — Python (pandas + sqlite3 + matplotlib)

SYNTHETIC / SAMPLE DATA for portfolio practice. Not employer or real business data.

What it does:
1. Loads customers.csv, products.csv, orders.csv from ./data
2. Cleans/checks the data (duplicates, missing values, types, valid statuses)
3. Loads the tables into SQLite and runs SQL analysis queries
4. Cross-checks headline KPIs with pandas
5. Writes summary CSVs and two charts (PNG) to ./outputs

Run:  python customer_orders_analysis.py
Requires: pandas, matplotlib (sqlite3 is in the Python standard library)
"""
from pathlib import Path
import sqlite3
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

BASE = Path(__file__).resolve().parent
DATA = BASE / "data"
OUT = BASE / "outputs"
OUT.mkdir(exist_ok=True)

# ---------- 1. Load ----------
customers = pd.read_csv(DATA / "customers.csv", parse_dates=["signup_date"])
products = pd.read_csv(DATA / "products.csv")
orders = pd.read_csv(DATA / "orders.csv", parse_dates=["order_date"])
print(f"Loaded: {len(customers)} customers, {len(products)} products, {len(orders)} orders")

# ---------- 2. Clean / validate ----------
for name, df in [("customers", customers), ("products", products), ("orders", orders)]:
    print(f"{name}: duplicates={df.duplicated().sum()}, missing cells={int(df.isna().sum().sum())}")
customers = customers.drop_duplicates(subset="customer_id")
products = products.drop_duplicates(subset="product_id")
orders = orders.drop_duplicates(subset="order_id")
orders = orders.dropna(subset=["customer_id", "product_id", "order_date", "quantity"])
orders["quantity"] = orders["quantity"].astype(int)
orders["discount_pct"] = orders["discount_pct"].fillna(0).clip(0, 0.9)
# Referential check: every order must match a known customer and product
assert orders["customer_id"].isin(customers["customer_id"]).all(), "Unknown customer_id in orders"
assert orders["product_id"].isin(products["product_id"]).all(), "Unknown product_id in orders"

# ---------- 3. Load into SQLite and run SQL ----------
conn = sqlite3.connect(":memory:")
customers.to_sql("customers", conn, index=False)
products.to_sql("products", conn, index=False)
orders.assign(order_date=orders["order_date"].dt.strftime("%Y-%m-%d")).to_sql("orders", conn, index=False)

VALID = "o.status IN ('Delivered', 'Shipped')"
REV = "o.quantity * p.unit_price * (1 - o.discount_pct)"
PROFIT = f"({REV} - o.quantity * p.unit_cost)"

queries = {
    "kpis": f"""
        SELECT COUNT(*) AS valid_orders,
               COUNT(DISTINCT o.customer_id) AS buying_customers,
               ROUND(SUM({REV}), 2) AS total_revenue,
               ROUND(SUM({PROFIT}), 2) AS total_profit,
               ROUND(AVG({REV}), 2) AS avg_order_value
        FROM orders o JOIN products p ON p.product_id = o.product_id
        WHERE {VALID}""",
    "revenue_by_category": f"""
        SELECT p.category, COUNT(*) AS orders, SUM(o.quantity) AS units,
               ROUND(SUM({REV}), 2) AS revenue, ROUND(SUM({PROFIT}), 2) AS profit
        FROM orders o JOIN products p ON p.product_id = o.product_id
        WHERE {VALID} GROUP BY p.category ORDER BY revenue DESC""",
    "revenue_by_region_segment": f"""
        SELECT c.region, c.segment, COUNT(*) AS orders,
               COUNT(DISTINCT c.customer_id) AS customers,
               ROUND(SUM({REV}), 2) AS revenue
        FROM orders o
        JOIN customers c ON c.customer_id = o.customer_id
        JOIN products p ON p.product_id = o.product_id
        WHERE {VALID} GROUP BY c.region, c.segment ORDER BY revenue DESC""",
    "monthly_revenue": f"""
        SELECT strftime('%Y-%m', o.order_date) AS month, COUNT(*) AS orders,
               ROUND(SUM({REV}), 2) AS revenue
        FROM orders o JOIN products p ON p.product_id = o.product_id
        WHERE {VALID} GROUP BY month ORDER BY month""",
    "top_customers": f"""
        WITH customer_revenue AS (
            SELECT c.customer_id, c.customer_name, c.segment, c.city,
                   COUNT(*) AS orders, SUM({REV}) AS revenue
            FROM orders o
            JOIN customers c ON c.customer_id = o.customer_id
            JOIN products p ON p.product_id = o.product_id
            WHERE {VALID}
            GROUP BY c.customer_id, c.customer_name, c.segment, c.city)
        SELECT customer_id, customer_name, segment, city, orders,
               ROUND(revenue, 2) AS revenue
        FROM customer_revenue ORDER BY revenue DESC LIMIT 10""",
    "order_status_mix": """
        SELECT status, COUNT(*) AS orders,
               ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM orders), 1) AS pct_of_orders
        FROM orders GROUP BY status ORDER BY orders DESC""",
}

results = {}
for name, sql in queries.items():
    df = pd.read_sql_query(sql, conn)
    results[name] = df
    df.to_csv(OUT / f"{name}.csv", index=False)
    print(f"\n--- {name} ---")
    print(df.to_string(index=False))

# ---------- 4. Pandas cross-check ----------
merged = orders.merge(products, on="product_id").merge(customers, on="customer_id")
merged["revenue"] = merged["quantity"] * merged["unit_price"] * (1 - merged["discount_pct"])
valid = merged[merged["status"].isin(["Delivered", "Shipped"])]
pandas_revenue = round(valid["revenue"].sum(), 2)
sql_revenue = float(results["kpis"].loc[0, "total_revenue"])
print(f"\nCross-check revenue: pandas={pandas_revenue:,.2f}  SQL={sql_revenue:,.2f}")
assert abs(pandas_revenue - sql_revenue) < 1.0, "Pandas and SQL revenue disagree"

repeat_rate = (valid.groupby("customer_id").size() > 1).mean()
print(f"Repeat-buyer rate among buying customers: {repeat_rate:.1%}")

# ---------- 5. Charts ----------
monthly = results["monthly_revenue"]
plt.figure(figsize=(10, 5))
plt.plot(monthly["month"], monthly["revenue"], marker="o", color="#0E7C7B", linewidth=2.5)
plt.fill_between(monthly["month"], monthly["revenue"], alpha=0.15, color="#0E7C7B")
plt.title("Monthly Revenue — Valid Orders (Synthetic Data, 2025)")
plt.xlabel("Month"); plt.ylabel("Revenue (₹)")
plt.xticks(rotation=45); plt.grid(alpha=0.3); plt.tight_layout()
plt.savefig(OUT / "monthly_revenue.png", dpi=150); plt.close()

cat = results["revenue_by_category"].sort_values("revenue")
plt.figure(figsize=(10, 5))
plt.barh(cat["category"], cat["revenue"], color="#12355B")
plt.title("Revenue by Category — Valid Orders (Synthetic Data)")
plt.xlabel("Revenue (₹)"); plt.grid(axis="x", alpha=0.3); plt.tight_layout()
plt.savefig(OUT / "revenue_by_category.png", dpi=150); plt.close()

print(f"\nDone. Outputs written to: {OUT}")
