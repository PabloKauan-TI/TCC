from app.database.queries import (
    get_measurements
)

def load_history(
    client_id,
    sector_id=None,
    device_id=None
):

    return get_measurements(
        client_id,
        sector_id,
        device_id
    )