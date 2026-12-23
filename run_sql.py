"""Run a SQL file and print each result. Usage: python run_sql.py sql/01_checks.sql"""
import sys
from pathlib import Path
import duckdb

if len(sys.argv) != 2:
    raise SystemExit(__doc__)
sql = Path(sys.argv[1]).read_text(encoding="utf-8")
with duckdb.connect(str(Path(__file__).parent / "retail.duckdb")) as con:
    for statement in con.extract_statements(sql):
        result = con.execute(statement)
        if result.description:
            print(result.fetchdf().to_string(index=False), "\n")
