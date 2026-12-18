import oracledb
import os
from dotenv import load_dotenv

load_dotenv(override=True)


def connect(user, password, dsn):
    return oracledb.connect(
        user=user,
        password=password,
        dsn=dsn
    )


def get_connection(app, target=False):

    user = os.getenv(f"{app}_USER")

    environment = "TARGET" if target else "SOURCE"

    password = os.getenv(
        f"{app}_{environment}_PASSWORD"
    )

    dsn = (
        os.getenv(f"{app}_TARGET_DSN")
        if target
        else os.getenv("SOURCE_DSN")
    )

    return connect(user, password, dsn)