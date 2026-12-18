import hashlib
import json
import pandas as pd
from pathlib import Path
from connection import get_connection

APPLICATIONS = {
    "HR": {
        "DEPARTMENTS": "DEPARTMENT_ID",
        "EMPLOYEES": "EMPLOYEE_ID"
    },
    "PROD": {
        "MACHINES": "MACHINE_ID",
        "PRODUCTION_ORDERS": "ORDER_ID"
    },
    "STOCK": {
        "SUPPLIERS": "SUPPLIER_ID",
        "PRODUCTS": "PRODUCT_ID"
    }
}


def get_table_signature(conn, table, pk):

    cursor = conn.cursor()

    cursor.execute(
        f"SELECT * FROM {table} ORDER BY {pk}"
    )

    digest = hashlib.sha256()
    count = 0

    for row in cursor:

        data = json.dumps(
            row,
            default=str,
            ensure_ascii=False
        )

        digest.update(data.encode("utf-8"))
        digest.update(b"\n")

        count += 1

    cursor.close()

    return count, digest.hexdigest()


results = []

for app, tables in APPLICATIONS.items():

    with get_connection(app) as source:

        with get_connection(app, target=True) as target:

            for table, pk in tables.items():

                src_count, src_hash = get_table_signature(
                    source, table, pk
                )

                tgt_count, tgt_hash = get_table_signature(
                    target, table, pk
                )

                success = (
                    src_count == tgt_count
                    and src_hash == tgt_hash
                )

                results.append({
                    "application": app,
                    "table": table,
                    "source_rows": src_count,
                    "target_rows": tgt_count,
                    "difference": tgt_count - src_count,
                    "hash_match": src_hash == tgt_hash,
                    "status": "PASS" if success else "FAIL"
                })

df = pd.DataFrame(results)

Path("reports").mkdir(exist_ok=True)

df.to_csv(
    "reports/validation_report.csv",
    index=False
)

print(df.to_string(index=False))