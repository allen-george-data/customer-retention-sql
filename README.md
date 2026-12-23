# Customer Retention Analysis in SQL

**Question:** Which customers come back, which ones are slipping away, and who should the business contact first?

## Key findings
1. **Revenue is concentrated.** The top 10% of identified customers generated 63.1% of revenue, and the top 20% generated 76.7%.
2. **Most 2010 customers returned, but over a third did not.** 2,652 of 4,217 (62.9%) bought again in 2011.
3. **The drop comes early.** On average, about 21% of new customers ordered again the following month, and monthly activity stayed around 18-21% through month 12.
4. **688 repeat customers are overdue.** Each ordered on at least 3 days and has been quiet for more than twice their usual gap.

Sales also peaked each fall (September to November). January-November revenue was flat: £7.63M in 2010 and £7.60M in 2011.

**Recommendation:** Contact overdue customers in order of past revenue, and test a second-order offer for new customers. The analysis shows where customers drop off, not whether an offer would change it.

## Data
[Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii), UCI Machine Learning Repository (Daqing Chen, CC BY 4.0). Transactions from a UK online gift retailer, December 2009 to December 2011. Many customers are wholesalers.

## Cleaning
1,067,371 raw rows became 784,954 clean rows.

| Issue | Found | What I did and why |
|---|---|---|
| The two sheets overlap (Dec 1-9, 2010) | 1,088 invoices (22,523 rows) | Kept one copy to avoid double counting |
| Missing customer ID | 243,007 rows (22.8%) | Removed: retention needs to know who bought |
| Cancellation invoices | 19,494 rows | Removed: a cancellation is not a purchase |
| Orders later cancelled | 6,091 rows | Removed when a later cancellation matched the customer, product, price and quantity |
| Zero or negative quantity | 22,950 rows | Removed |
| Zero or negative price | 6,207 rows | Removed |

The issue counts overlap, so they do not add up to the total removed.

## Analysis
| File | Question | SQL used |
|---|---|---|
| `03_monthly_trend.sql` | How are sales and active customers changing? | CTE, LAG |
| `04_cohort_retention.sql` | How many customers return after their first order? | CTEs, FIRST_VALUE |
| `05_yearly_retention.sql` | What share of 2010 customers returned in 2011? | LEFT JOIN, CASE |
| `06_customer_segments.sql` | Who brings in the most revenue? | NTILE |
| `07_at_risk.sql` | Which repeat customers have gone quiet? | LAG, date math |

Retention was similar for UK (62.6%) and other customers (66.0%). The non-UK group (341 customers) is too small to call the gap meaningful.

## Limitations
- About 23% of rows have no customer ID, so results cover identified customers only.
- Partial cancellations (such as returning 10 of 100 units) are not subtracted, so some revenue is still overstated.
- The data ends on December 9, 2011, so that month is incomplete.
- December 2009 is the first month of data, so it was left out of the cohort average.
- "Overdue" does not mean lost. Some customers may only buy seasonally.

## Run it
1. Download `online_retail_II.xlsx` from the link above into `data/`
2. `pip install -r requirements.txt`
3. `python load_data.py`
4. `python run_sql.py sql/01_checks.sql`, then `02_clean.sql`, and so on in order

On a Mac, you may need `python3` in place of `python`.
