from connection import get_connection

for app in ["HR", "PROD", "STOCK"]:

    try:
        with get_connection(app, target=True) as conn:

            cursor = conn.cursor()

            cursor.execute("""
                SELECT SYS_CONTEXT(
                    'USERENV', 'CON_NAME'
                )
                FROM dual
            """)

            container = cursor.fetchone()[0]

            print(f"{app}: CONNECTED TO {container}")

    except Exception as error:

        print(f"{app}: FAILED - {error}")