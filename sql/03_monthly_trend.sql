-- QUESTION 1: how are sales and active customers changing?
-- Skills: CTE, aggregation, LAG window function
-- Careful: the data ends on 9 December 2011, so that last month is incomplete.

WITH monthly AS (
    SELECT sales_month,
           COUNT(DISTINCT customer_id) AS active_customers,
           COUNT(DISTINCT invoice)     AS orders,
           SUM(revenue)                AS revenue
    FROM sales
    GROUP BY sales_month
)
SELECT sales_month, active_customers, orders,
       ROUND(revenue, 2) AS revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY sales_month))
             / LAG(revenue) OVER (ORDER BY sales_month), 1) AS pct_change
FROM monthly
ORDER BY sales_month;
