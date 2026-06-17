from datetime import timedelta
from fastapi import HTTPException

from app.services.data_service import (
    load_history
)

from app.services.preprocessing_service import (
    prepare
)

from app.core.model_registry import (
    get_models_for_frequency
)

FREQUENCY_DELTA = {
    "daily": timedelta(days=1),
    "weekly": timedelta(weeks=1)
}


def _to_float_list(values):
    if hasattr(values, "tolist"):
        values = values.tolist()
    return [float(item) for item in values]


def _run_model_forecast(model, horizon):
    if hasattr(model, "forecast"):
        return _to_float_list(model.forecast(horizon))
    if hasattr(model, "predict"):
        return _to_float_list(model.predict(horizon))
    raise TypeError(
        "O modelo deve expor forecast(horizon) ou predict(horizon)."
    )


def _ensemble_forecasts(forecasts):
    if not forecasts:
        return []
    lengths = [len(values) for values in forecasts]
    if len(set(lengths)) != 1:
        raise ValueError("Modelos retornaram comprimentos diferentes de previsão.")
    return [
        sum(values) / len(values)
        for values in zip(*forecasts)
    ]


def predict(req):

    filter_setor_id = req.setor_id if req.setor_id and req.setor_id > 0 else None
    filter_aparelho_id = req.aparelho_id if req.aparelho_id and req.aparelho_id > 0 else None

    df = load_history(
        req.terminal_id,
        filter_setor_id,
        filter_aparelho_id
    )

    df = prepare(df)

    if df.empty:
        raise HTTPException(
            status_code=404,
            detail="Nenhum dado histórico encontrado para os critérios informados."
        )

    try:
        models = get_models_for_frequency(
            getattr(req, "frequency", "daily"),
            req.terminal_id,
            filter_setor_id,
            filter_aparelho_id
        )
    except (KeyError, ValueError) as exc:
        raise HTTPException(
            status_code=404,
            detail=str(exc)
        )

    last = df["timestamp"].iloc[-1]
    frequency = getattr(req, "frequency", "daily").lower()
    unit = FREQUENCY_DELTA[frequency]

    if req.forecast_until is not None:
        if req.forecast_until <= last:
            raise HTTPException(
                status_code=400,
                detail="forecast_until deve ser posterior ao último registro histórico."
            )
        horizon = int((req.forecast_until - last) // unit)
    else:
        horizon = req.horizon

    if horizon is None or horizon <= 0:
        raise HTTPException(
            status_code=400,
            detail="É necessário informar horizon ou forecast_until válido."
        )

    forecasts = []
    for model in models:
        try:
            forecasts.append(_run_model_forecast(model, horizon))
        except Exception as exc:
            raise HTTPException(
                status_code=500,
                detail=f"Erro ao gerar previsão no modelo: {exc}"
            )

    if frequency == "daily":
        forecast = _ensemble_forecasts(forecasts)
    else:
        forecast = forecasts[0]

    result = []
    for i, value in enumerate(forecast):
        result.append({
            "timestamp":
            (
                last + unit * (i + 1)
            ).isoformat(),
            "value": float(value)
        })

    return result