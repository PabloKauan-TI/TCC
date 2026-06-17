from app.database.queries import (
    get_measurements
)

def load_history(
    terminal_id,
    setor_id=None,
    aparelho_id=None
):

    return get_measurements(
        terminal_id,
        setor_id,
        aparelho_id
    )