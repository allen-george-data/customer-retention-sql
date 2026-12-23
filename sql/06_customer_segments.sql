-- How much revenue comes from each tenth of customers? Group 1 spends the most.
WITH customer_totals AS (
    SELECT customer_id, SUM(revenue) AS revenue
    FROM sales
    GROUP BY customer_id
),
ranked AS (
    SELECT customer_id, revenue,
           NTILE(10) OVER (ORDER BY revenue DESC) AS decile
    FROM customer_totals
)
SELECT decile,
       COUNT(*) AS customers,
       ROUND(SUM(revenue), 2) AS revenue,
       ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 1) AS pct_of_revenue
FROM ranked
GROUP BY decile
ORDER BY decile;
