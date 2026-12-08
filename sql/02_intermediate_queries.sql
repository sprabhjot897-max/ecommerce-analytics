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
