-- How many customers return 1, 2, 3... months after their first purchase?
-- A cohort is everyone whose first purchase was in the same month.
CREATE OR REPLACE TABLE cohort_retention AS
WITH first_purchase AS (
    SELECT customer_id, MIN(sales_month) AS cohort_month
    FROM sales
    GROUP BY customer_id
),
activity AS (
    SELECT DISTINCT s.customer_id, f.cohort_month,
           DATE_DIFF('month', f.cohort_month, s.sales_month) AS month_number
    FROM sales s
    JOIN first_purchase f ON s.customer_id = f.customer_id
    WHERE s.sales_month < DATE '2011-12-01'   -- last month is incomplete
),
cohort_counts AS (
    SELECT cohort_month, month_number, COUNT(*) AS customers
    FROM activity
    GROUP BY cohort_month, month_number
)
SELECT cohort_month, month_number, customers,
       FIRST_VALUE(customers) OVER (
           PARTITION BY cohort_month ORDER BY month_number
       ) AS cohort_size,
       ROUND(100.0 * customers / FIRST_VALUE(customers) OVER (
           PARTITION BY cohort_month ORDER BY month_number
       ), 1) AS retention_pct
FROM cohort_counts;

-- Average across cohorts, leaving out December 2009
SELECT month_number,
       COUNT(*) AS cohorts,
       ROUND(100.0 * SUM(customers) / SUM(cohort_size), 1) AS retention_pct
FROM cohort_retention
WHERE cohort_month > DATE '2009-12-01'
  AND month_number IN (0, 1, 2, 3, 6, 12)
GROUP BY month_number
ORDER BY month_number;
