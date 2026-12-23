-- What share of 2010 customers bought again in 2011?
-- LEFT JOIN keeps the customers who did not return.
WITH customers_2010 AS (
    SELECT DISTINCT customer_id
    FROM sales
    WHERE invoice_date >= '2010-01-01' AND invoice_date < '2011-01-01'
),
customers_2011 AS (
    SELECT DISTINCT customer_id
    FROM sales
    WHERE invoice_date >= '2011-01-01' AND invoice_date < '2012-01-01'
)
SELECT
       COUNT(*) AS total_2010,
       COUNT(b.customer_id) AS returned,
       ROUND(100.0 * COUNT(b.customer_id) / COUNT(*), 1) AS retention_pct
FROM customers_2010 a
LEFT JOIN customers_2011 b ON a.customer_id = b.customer_id;

-- Retention by market
WITH customers_2010 AS (
    SELECT customer_id,
           CASE WHEN COUNT(*) FILTER (WHERE country = 'United Kingdom') > 0
                THEN 'UK' ELSE 'Other' END AS market
    FROM sales
    WHERE invoice_date >= '2010-01-01' AND invoice_date < '2011-01-01'
    GROUP BY customer_id
),
customers_2011 AS (
    SELECT DISTINCT customer_id
    FROM sales
    WHERE invoice_date >= '2011-01-01' AND invoice_date < '2012-01-01'
)
SELECT a.market,
       COUNT(*) AS total_2010,
       COUNT(b.customer_id) AS returned,
       ROUND(100.0 * COUNT(b.customer_id) / COUNT(*), 1) AS retention_pct
FROM customers_2010 a
LEFT JOIN customers_2011 b ON a.customer_id = b.customer_id
GROUP BY a.market
ORDER BY total_2010 DESC;
