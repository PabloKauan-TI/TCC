from pathlib import Path
import joblib

from app.core.config import MODELS_PATH

MODELS = {}

def load_models():

    models_path = Path(MODELS_PATH)

    if not models_path.exists():
        print(f"Models directory not found: {models_path}")
        return

    for file in models_path.glob("*.pkl"):
        try:
            MODELS[file.stem] = joblib.load(file)
        except Exception as exc:
            print(f"Failed to load model {file.name}: {exc}")

    print(
        f"{len(MODELS)} modelos carregados"
    )

def get_model(
    client_id,
    sector_id=None,
    device_id=None
):

    if device_id is not None:
        model_name = f"device_{device_id}"
        if model_name in MODELS:
            return MODELS[model_name]

    if sector_id is not None:
        model_name = f"sector_{sector_id}"
        if model_name in MODELS:
            return MODELS[model_name]

    model_name = f"client_{client_id}"
    if model_name in MODELS:
        return MODELS[model_name]

    raise KeyError(
        f"Modelo não encontrado para client_id={client_id}, "
        f"sector_id={sector_id}, device_id={device_id}"
    )


def _candidate_model_names(prefix, client_id, sector_id=None, device_id=None):
    names = []
    if device_id is not None:
        names.append(f"{prefix}_device_{device_id}")
    if sector_id is not None:
        names.append(f"{prefix}_sector_{sector_id}")
    names.append(f"{prefix}_client_{client_id}")
    return names


def get_models_for_frequency(
    frequency,
    client_id,
    sector_id=None,
    device_id=None
):
    frequency = frequency.lower()

    if frequency == "weekly":
        prefixes = ["weekly_prophet"]
    elif frequency == "daily":
        prefixes = ["daily_auto_ets", "daily_stl_arima"]
    else:
        raise ValueError(f"Frequência inválida: {frequency}")

    models = []
    for prefix in prefixes:
        for name in _candidate_model_names(prefix, client_id, sector_id, device_id):
            if name in MODELS:
                models.append(MODELS[name])
                break

    if frequency == "daily" and len(models) != 2:
        raise KeyError(
            "Modelos diários necessários não encontrados. Verifique arquivos com prefixos "
            "daily_auto_ets_ e daily_stl_arima_."
        )

    if frequency == "weekly" and len(models) != 1:
        raise KeyError(
            "Modelo semanal necessário não encontrado. Verifique arquivos com prefixo weekly_prophet_."
        )

    return models