# Customer Orders Analysis (SQL + Python)

**Synthetic / sample data** created for portfolio practice — not data from any employer or real business.

## Business questions
1. What are total revenue, profit, average order value and buying-customer count?
2. Which categories, regions and customer segments drive revenue?
3. Who are the top customers, and how many buyers come back?
4. How does revenue trend by month?
5. How do discounts, cancellations/returns and payment methods affect results?

## Dataset (`data/`)
- `customers.csv` — **120 customers** (city, region, segment: Regular/Premium/New, signup date)
- `products.csv` — **20 products** in 5 categories (unit price and unit cost)
- `orders.csv` — **800 orders** in 2025 (customer, product, date, quantity, discount, status, payment method)
- Revenue definition: `quantity × unit_price × (1 − discount_pct)`. Revenue analysis uses **valid orders only** (Delivered/Shipped); Cancelled/Returned are analysed separately.

## Files
- `customer_orders_analysis.sql` — schema plus 12 analysis queries: JOINs, GROUP BY, aggregates, CTEs, subqueries, LEFT JOIN, and window functions (`RANK()`, running total with `SUM() OVER (...)`).
- `customer_orders_analysis.py` — loads and cleans the CSVs with pandas (duplicate/missing/type/referential checks), loads them into SQLite via `sqlite3`, runs SQL queries, cross-checks headline revenue in pandas, and writes outputs.
- `outputs/` — summary CSVs (`kpis`, `revenue_by_category`, `revenue_by_region_segment`, `monthly_revenue`, `top_customers`, `order_status_mix`) and two charts: `monthly_revenue.png`, `revenue_by_category.png`.

## How to run
```bash
cd 02-sql-python-customer-orders-analysis
python customer_orders_analysis.py
```
Requires Python with `pandas` and `matplotlib` (`sqlite3` is built in). The script prints each result table, asserts that pandas and SQL revenue agree, and regenerates everything in `outputs/`.

## Key findings (from the synthetic data)
- From 800 synthetic orders, 719 were Delivered/Shipped and used for revenue analysis; cancelled orders were 6.6% and returned orders 3.5% of all orders.
- Valid-order revenue was ₹2,204,774 with profit of ₹821,044 (37.2% margin) and average order value of ₹3,066.
- 116 of 120 customers placed at least one valid order; 94.8% of those buyers ordered more than once.
- Regular customers generated the most revenue (₹1,241,652, 56.3% of total) at ₹16,779 per buying customer.
- Home & Kitchen was the top category (₹740,616), and South was the top region (₹840,854).
- Monthly revenue peaked in 2025-10 at ₹247,895.
- The top customer by valid-order revenue was Kavin Menon (ID 77) at ₹59,140.
- Cash on Delivery was the largest payment method by revenue (₹651,942, 29.6% of valid revenue).

## Interview talking points
- “I modelled customers, products and orders as three related tables and wrote SQL with joins, CTEs and window functions — for example RANK() to find the best product in each category and a running total of monthly revenue.”
- “I defined valid orders explicitly and excluded cancelled/returned orders from revenue, then reported the cancellation and return rates separately instead of hiding them.”
- “In Python I cleaned and validated the CSVs with pandas, loaded them into SQLite, ran the same analysis in SQL, and cross-checked the totals in pandas so the numbers are verified two ways.”
- “The script is reproducible: one command rebuilds all summary tables and charts from the raw CSVs.”

## Limitations & next steps
Synthetic data demonstrates method, not real customer behaviour. Next steps: cohort/retention analysis, RFM segmentation, connecting the same model to Power BI, and scheduling the Python script to refresh outputs automatically.
