-- Which repeat customers have been quiet for more than twice their usual gap?
-- "Today" is the last date in the data.
WITH order_days AS (
    SELECT DISTINCT customer_id, CAST(invoice_date AS DATE) AS order_date
    FROM sales
),
gaps AS (
    SELECT customer_id, order_date,
           DATE_DIFF('day', LAG(order_date) OVER (
               PARTITION BY customer_id ORDER BY order_date), order_date) AS gap_days
    FROM order_days
),
habits AS (
    SELECT customer_id,
           COUNT(*) AS times_ordered,
           ROUND(AVG(gap_days), 0) AS typical_gap,
           DATE_DIFF('day', MAX(order_date),
                     (SELECT MAX(order_date) FROM order_days)) AS days_quiet
    FROM gaps
    GROUP BY customer_id
),
spend AS (
    SELECT customer_id, ROUND(SUM(revenue), 2) AS revenue
    FROM sales
    GROUP BY customer_id
)
SELECT h.customer_id, h.times_ordered, h.typical_gap, h.days_quiet, s.revenue,
       COUNT(*) OVER () AS total_flagged
FROM habits h
JOIN spend s ON h.customer_id = s.customer_id
WHERE h.times_ordered >= 3
  AND h.days_quiet > 2 * h.typical_gap
ORDER BY s.revenue DESC
LIMIT 50;
