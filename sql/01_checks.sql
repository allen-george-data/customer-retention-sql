-- STEP 1: what is wrong with the raw data?

-- Row counts and dates per sheet. Do the two sheets overlap in time?
SELECT source_sheet, COUNT(*) AS row_count,
       MIN(invoice_date) AS first_date, MAX(invoice_date) AS last_date
FROM raw_sales
GROUP BY source_sheet
ORDER BY first_date;

-- Rows that could distort the analysis
SELECT COUNT(*) AS total_rows,
       COUNT(*) FILTER (WHERE customer_id IS NULL)  AS missing_customer,
       COUNT(*) FILTER (WHERE invoice LIKE 'C%')    AS cancelled,
       COUNT(*) FILTER (WHERE quantity <= 0)        AS zero_or_negative_quantity,
       COUNT(*) FILTER (WHERE price <= 0)           AS zero_or_negative_price
FROM raw_sales;

-- Invoices that appear in both sheets
SELECT COUNT(*) AS invoices_in_both_sheets
FROM (
    SELECT invoice FROM raw_sales
    GROUP BY invoice
    HAVING COUNT(DISTINCT source_sheet) > 1
);

-- Rows from the first sheet that are repeated in the second
SELECT COUNT(*) AS duplicate_rows
FROM raw_sales
WHERE source_sheet = 'Year 2009-2010'
  AND invoice IN (SELECT invoice FROM raw_sales WHERE source_sheet = 'Year 2010-2011');

-- A very large order and its cancellation
SELECT invoice, quantity, price, invoice_date
FROM raw_sales
WHERE customer_id = 12346 AND ABS(quantity) > 10000;
