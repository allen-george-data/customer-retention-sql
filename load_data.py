"""Load both sheets of online_retail_II.xlsx into a DuckDB table called raw_sales."""
from pathlib import Path
import duckdb
import pandas as pd

ROOT = Path(__file__).parent
SOURCE = ROOT / "data" / "online_retail_II.xlsx"

if not SOURCE.exists():
    raise SystemExit(f"Put online_retail_II.xlsx in {SOURCE.parent} first.")

print("Reading Excel (this can take a few minutes)...")
sheets = pd.read_excel(
    SOURCE, sheet_name=None,
    dtype={"Invoice": str, "StockCode": str, "Description": str},
)
frames = []
for name, df in sheets.items():
    df.columns = ["invoice", "stock_code", "description", "quantity",
                  "invoice_date", "price", "customer_id", "country"]
    df["source_sheet"] = name
    frames.append(df)
raw = pd.concat(frames, ignore_index=True)
raw["customer_id"] = raw["customer_id"].astype("Int64")

with duckdb.connect(str(ROOT / "retail.duckdb")) as con:
    con.execute("CREATE OR REPLACE TABLE raw_sales AS SELECT * FROM raw")
    print("Rows loaded:", con.execute("SELECT COUNT(*) FROM raw_sales").fetchone()[0])
