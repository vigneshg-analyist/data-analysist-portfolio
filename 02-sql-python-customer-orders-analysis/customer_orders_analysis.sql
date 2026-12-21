-- Customer Orders Analysis (SQL)
-- SYNTHETIC / SAMPLE DATA for portfolio practice. Not employer or real business data.
-- Engine: SQLite (also mostly standard SQL). Tables: customers, products, orders.
-- Revenue definition used throughout: quantity * unit_price * (1 - discount_pct)
-- Valid orders for revenue analysis: status IN ('Delivered', 'Shipped')

-- ============ SCHEMA ============
CREATE TABLE IF NOT EXISTS customers (
    customer_id   INTEGER PRIMARY KEY,
    customer_name TEXT NOT NULL,
    city          TEXT,
    region        TEXT,
    segment       TEXT,
    signup_date   DATE
);

CREATE TABLE IF NOT EXISTS products (
    product_id   INTEGER PRIMARY KEY,
    product_name TEXT NOT NULL,
    category     TEXT,
    unit_price   REAL,
    unit_cost    REAL
);

CREATE TABLE IF NOT EXISTS orders (
    order_id       INTEGER PRIMARY KEY,
    customer_id    INTEGER REFERENCES customers(customer_id),
    product_id     INTEGER REFERENCES products(product_id),
    order_date     DATE,
    quantity       INTEGER,
    discount_pct   REAL,
    status         TEXT,
    payment_method TEXT
);

-- ============ Q1. Overall KPIs (valid orders only) ============
SELECT
    COUNT(*) AS valid_orders,
    COUNT(DISTINCT customer_id) AS buying_customers,
    ROUND(SUM(o.quantity * p.unit_price * (1 - o.discount_pct)), 2) AS total_revenue,
    ROUND(SUM(o.quantity * p.unit_price * (1 - o.discount_pct) - o.quantity * p.unit_cost), 2) AS total_profit,
    ROUND(AVG(o.quantity * p.unit_price * (1 - o.discount_pct)), 2) AS avg_order_value
FROM orders o
JOIN products p ON p.product_id = o.product_id
WHERE o.status IN ('Delivered', 'Shipped');

-- ============ Q2. Order status mix (data quality / operations) ============
SELECT status, COUNT(*) AS orders,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM orders), 1) AS pct_of_orders
FROM orders
GROUP BY status
ORDER BY orders DESC;

-- ============ Q3. Revenue and profit by category (JOIN + GROUP BY) ============
SELECT p.category,
       COUNT(*) AS orders,
       SUM(o.quantity) AS units,
       ROUND(SUM(o.quantity * p.unit_price * (1 - o.discount_pct)), 2) AS revenue,
       ROUND(SUM(o.quantity * p.unit_price * (1 - o.discount_pct) - o.quantity * p.unit_cost), 2) AS profit
FROM orders o
JOIN products p ON p.product_id = o.product_id
WHERE o.status IN ('Delivered', 'Shipped')
GROUP BY p.category
ORDER BY revenue DESC;

-- ============ Q4. Revenue by region and segment ============
SELECT c.region, c.segment,
       COUNT(*) AS orders,
       COUNT(DISTINCT c.customer_id) AS customers,
       ROUND(SUM(o.quantity * p.unit_price * (1 - o.discount_pct)), 2) AS revenue
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN products  p ON p.product_id  = o.product_id
WHERE o.status IN ('Delivered', 'Shipped')
GROUP BY c.region, c.segment
ORDER BY revenue DESC;

-- ============ Q5. Monthly revenue trend ============
SELECT strftime('%Y-%m', o.order_date) AS month,
       COUNT(*) AS orders,
       ROUND(SUM(o.quantity * p.unit_price * (1 - o.discount_pct)), 2) AS revenue
FROM orders o
JOIN products p ON p.product_id = o.product_id
WHERE o.status IN ('Delivered', 'Shipped')
GROUP BY month
ORDER BY month;

-- ============ Q6. Top 10 customers by revenue (CTE) ============
WITH customer_revenue AS (
    SELECT c.customer_id, c.customer_name, c.segment, c.city,
           COUNT(*) AS orders,
           SUM(o.quantity * p.unit_price * (1 - o.discount_pct)) AS revenue
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    JOIN products  p ON p.product_id  = o.product_id
    WHERE o.status IN ('Delivered', 'Shipped')
    GROUP BY c.customer_id, c.customer_name, c.segment, c.city
)
SELECT customer_id, customer_name, segment, city, orders, ROUND(revenue, 2) AS revenue
FROM customer_revenue
ORDER BY revenue DESC
LIMIT 10;

-- ============ Q7. Repeat vs one-time buyers (subquery) ============
SELECT CASE WHEN order_count = 1 THEN 'One-time buyer' ELSE 'Repeat buyer' END AS buyer_type,
       COUNT(*) AS customers
FROM (
    SELECT customer_id, COUNT(*) AS order_count
    FROM orders
    WHERE status IN ('Delivered', 'Shipped')
    GROUP BY customer_id
) t
GROUP BY buyer_type;

-- ============ Q8. Best product in each category (window function) ============
WITH product_revenue AS (
    SELECT p.category, p.product_name,
           SUM(o.quantity * p.unit_price * (1 - o.discount_pct)) AS revenue,
           RANK() OVER (PARTITION BY p.category
                        ORDER BY SUM(o.quantity * p.unit_price * (1 - o.discount_pct)) DESC) AS rnk
    FROM orders o
    JOIN products p ON p.product_id = o.product_id
    WHERE o.status IN ('Delivered', 'Shipped')
    GROUP BY p.category, p.product_name
)
SELECT category, product_name, ROUND(revenue, 2) AS revenue
FROM product_revenue
WHERE rnk = 1
ORDER BY revenue DESC;

-- ============ Q9. Running total of monthly revenue (window function) ============
WITH monthly AS (
    SELECT strftime('%Y-%m', o.order_date) AS month,
           SUM(o.quantity * p.unit_price * (1 - o.discount_pct)) AS revenue
    FROM orders o
    JOIN products p ON p.product_id = o.product_id
    WHERE o.status IN ('Delivered', 'Shipped')
    GROUP BY month
)
SELECT month, ROUND(revenue, 2) AS revenue,
       ROUND(SUM(revenue) OVER (ORDER BY month), 2) AS running_total_revenue
FROM monthly
ORDER BY month;

-- ============ Q10. Discount impact: orders, revenue and margin by discount level ============
SELECT o.discount_pct,
       COUNT(*) AS orders,
       ROUND(SUM(o.quantity * p.unit_price * (1 - o.discount_pct)), 2) AS revenue,
       ROUND(100.0 * SUM(o.quantity * p.unit_price * (1 - o.discount_pct) - o.quantity * p.unit_cost)
             / SUM(o.quantity * p.unit_price * (1 - o.discount_pct)), 1) AS profit_margin_pct
FROM orders o
JOIN products p ON p.product_id = o.product_id
WHERE o.status IN ('Delivered', 'Shipped')
GROUP BY o.discount_pct
ORDER BY o.discount_pct;

-- ============ Q11. Customers who never placed a valid order (LEFT JOIN) ============
SELECT c.customer_id, c.customer_name, c.city, c.segment
FROM customers c
LEFT JOIN orders o
  ON o.customer_id = c.customer_id AND o.status IN ('Delivered', 'Shipped')
WHERE o.order_id IS NULL
ORDER BY c.customer_id;

-- ============ Q12. Payment method share of revenue ============
SELECT o.payment_method,
       COUNT(*) AS orders,
       ROUND(SUM(o.quantity * p.unit_price * (1 - o.discount_pct)), 2) AS revenue
FROM orders o
JOIN products p ON p.product_id = o.product_id
WHERE o.status IN ('Delivered', 'Shipped')
GROUP BY o.payment_method
ORDER BY revenue DESC;
