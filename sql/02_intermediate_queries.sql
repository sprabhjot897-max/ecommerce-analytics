-- Query 1: Revenue by month (delivered orders only)
SELECT
    strftime('%Y-%m', o.order_purchase_timestamp) AS month,
    ROUND(SUM(oi.price), 2) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY month
ORDER BY month;

-- Finding:

-- Query 2: Month-over-month growth (CTE + LAG window function)
WITH monthly AS (
    SELECT
        strftime('%Y-%m', o.order_purchase_timestamp) AS month,
        SUM(oi.price) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY month
)
SELECT
    month,
    ROUND(revenue, 2) AS revenue,
    ROUND(LAG(revenue) OVER (ORDER BY month), 2) AS prev_month,
    ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
          / LAG(revenue) OVER (ORDER BY month), 1) AS growth_pct
FROM monthly;

-- Finding: Revenue grew rapidly through 2017 (peak Nov 2017 at ~988K, likely Black Friday),
-- then plateaued at ~840K-980K per month in 2018. Year-over-year growth fell from +186% (Apr)
-- to +51% (Aug 2018).
-- Caveat: Sep-Dec 2016 are too small to use, and Nov 2016 has no data. Check whether
-- Aug 2018 is a complete month before drawing conclusions about the latest trend.


-- Query 3: Running total of revenue
WITH monthly AS (
    SELECT
        strftime('%Y-%m', o.order_purchase_timestamp) AS month,
        SUM(oi.price) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY month
)
SELECT
    month,
    ROUND(revenue, 2) AS revenue,
    ROUND(SUM(revenue) OVER (ORDER BY month), 2) AS running_total
FROM monthly;

--Finding:

-- Query 4: Top 3 categories per year (RANK)
WITH cat_rev AS (
    SELECT
        strftime('%Y', o.order_purchase_timestamp) AS year,
        COALESCE(t.product_category_name_english, p.product_category_name) AS category,
        SUM(oi.price) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    LEFT JOIN category_translation t ON p.product_category_name = t.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY year, category
),
ranked AS (
    SELECT *, RANK() OVER (PARTITION BY year ORDER BY revenue DESC) AS rnk
    FROM cat_rev
)
SELECT year, category, ROUND(revenue, 2) AS revenue, rnk
FROM ranked
WHERE rnk <= 3
ORDER BY year, rnk;

--Finding:


-- Query 5: Repeat customer rate (uses customer_unique_id)
WITH cust_orders AS (
    SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS orders
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS customers,
    SUM(CASE WHEN orders > 1 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(100.0 * SUM(CASE WHEN orders > 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS repeat_rate_pct
FROM cust_orders;

-- Finding: Only 3.0% of customers (2,801 of 93,358) placed more than one delivered order.
-- Revenue depends almost entirely on acquiring new customers; retention is a major weakness.
-- Caveat: the data covers only about two years, so some customers may not have had time to return.
