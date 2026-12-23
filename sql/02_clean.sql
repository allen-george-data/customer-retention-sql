-- STEP 2: build the clean table every later query uses.
CREATE OR REPLACE TABLE sales AS
WITH invoice_sheet AS (
    -- If an invoice is in both sheets, keep only the later sheet's copy
    SELECT invoice, MAX(source_sheet) AS keep_sheet
    FROM raw_sales
    GROUP BY invoice
),
deduped AS MATERIALIZED (
    SELECT r.*, ROW_NUMBER() OVER () AS row_id
    FROM raw_sales r
    JOIN invoice_sheet i
      ON r.invoice = i.invoice AND r.source_sheet = i.keep_sheet
    WHERE r.customer_id IS NOT NULL   -- retention needs to know who bought
      AND r.price > 0
),
purchases AS (
    SELECT * FROM deduped WHERE invoice NOT LIKE 'C%' AND quantity > 0
),
cancels AS (
    SELECT * FROM deduped WHERE invoice LIKE 'C%' AND quantity < 0
),
reversed AS (
    -- For each cancellation, find the latest earlier order line with the same
    -- customer, product, price and quantity
    SELECT p.row_id
    FROM cancels c
    ASOF JOIN purchases p
      ON c.customer_id = p.customer_id
     AND c.stock_code = p.stock_code
     AND c.price = p.price
     AND -c.quantity = p.quantity
     AND c.invoice_date >= p.invoice_date
)
SELECT invoice, stock_code, description, quantity, price,
       quantity * price AS revenue,
       invoice_date,
       CAST(DATE_TRUNC('month', invoice_date) AS DATE) AS sales_month,
       customer_id, country
FROM purchases
WHERE row_id NOT IN (SELECT row_id FROM reversed);

SELECT COUNT(*) AS clean_rows, COUNT(DISTINCT customer_id) AS customers,
       COUNT(DISTINCT invoice) AS orders, ROUND(SUM(revenue), 2) AS revenue
FROM sales;
