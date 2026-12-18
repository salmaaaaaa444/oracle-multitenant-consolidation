
from connection import get_connection

tests = [
    ("HR", "HR_APP.EMPLOYEES", True),
    ("HR", "PROD_APP.MACHINES", False),
    ("HR", "STOCK_APP.PRODUCTS", False),

    ("PROD", "PROD_APP.MACHINES", True),
    ("PROD", "HR_APP.EMPLOYEES", False),
    ("PROD", "STOCK_APP.PRODUCTS", False),

    ("STOCK", "STOCK_APP.PRODUCTS", True),
    ("STOCK", "HR_APP.EMPLOYEES", False),
    ("STOCK", "PROD_APP.MACHINES", False),
]

for app, table, expected_access in tests:
    try:
        with get_connection(app, target=True) as conn:
            with conn.cursor() as cursor:
                cursor.execute(
                    f"SELECT COUNT(*) FROM {table}"
                )
                count = cursor.fetchone()[0]

                status = "PASS" if expected_access else "FAIL"

                print(
                    f"{app} -> {table}: "
                    f"ACCESS GRANTED ({count} rows) - {status}"
                )

    except Exception as e:
        error = str(e)

        if "ORA-00942" in error or "ORA-01031" in error:
            status = "FAIL" if expected_access else "PASS"
            print(
                f"{app} -> {table}: "
                f"ACCESS DENIED - {status}"
            )
        else:
            print(f"{app} -> {table}: ERROR - {error}")
