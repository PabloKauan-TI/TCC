from pathlib import Path
import joblib

MODELS = {}

def load_models():

    for file in Path("models").glob("*.pkl"):

        MODELS[file.stem] = joblib.load(file)

    print(
        f"{len(MODELS)} modelos carregados"
    )

def get_model(
    client_id,
    sector_id=None,
    device_id=None
):

    if device_id:
        return MODELS[
            f"device_{device_id}"
        ]

    if sector_id:
        return MODELS[
            f"sector_{sector_id}"
        ]

    return MODELS[
        f"client_{client_id}"
    ]