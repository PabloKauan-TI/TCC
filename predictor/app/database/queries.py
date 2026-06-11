import pandas as pd

from app.database.connection import engine

def get_measurements(
    client_id,
    sector_id=None,
    device_id=None
):

    query = """
    SELECT
        timestamp,
        energy
    FROM measurements
    WHERE client_id = %(client_id)s
    """

    params = {
        "client_id": client_id
    }

    if sector_id:

        query += """
        AND sector_id = %(sector_id)s
        """

        params["sector_id"] = sector_id

    if device_id:

        query += """
        AND device_id = %(device_id)s
        """

        params["device_id"] = device_id

    query += """
    ORDER BY timestamp
    """

    return pd.read_sql(
        query,
        engine,
        params=params
    )