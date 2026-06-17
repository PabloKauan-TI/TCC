import pandas as pd

from app.database.connection import engine

def get_measurements(
    terminal_id,
    setor_id=None,
    aparelho_id=None
):

    query = "SELECT data AS timestamp, energy FROM dados"

    conditions = ["dados.terminal_id = %(terminal_id)s"]
    params = {
        "terminal_id": terminal_id
    }

    if aparelho_id is not None and aparelho_id > 0:
        conditions.append("dados.aparelho_id = %(aparelho_id)s")
        params["aparelho_id"] = aparelho_id

    if setor_id is not None and setor_id > 0:
        query += " JOIN terminals t ON dados.terminal_id = t.id"
        conditions.append("t.setor_id = %(setor_id)s")
        params["setor_id"] = setor_id

    query += " WHERE " + " AND ".join(conditions) + " ORDER BY data"

    return pd.read_sql(
        query,
        engine,
        params=params
    )