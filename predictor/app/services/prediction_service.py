from datetime import timedelta

from app.services.data_service import (
    load_history
)

from app.services.preprocessing_service import (
    prepare
)

from app.core.model_registry import (
    get_model
)

def predict(req):

    df = load_history(
        req.client_id,
        req.sector_id,
        req.device_id
    )

    df = prepare(df)

    model = get_model(
        req.client_id,
        req.sector_id,
        req.device_id
    )

    if req.forecast_until:

        last = df["timestamp"].iloc[-1]

        horizon = int(
            (
                req.forecast_until - last
            ).total_seconds() / 600
        )

    else:

        horizon = req.horizon

    forecast = model.forecast(
        horizon
    )

    last = df["timestamp"].iloc[-1]

    result = []

    for i, value in enumerate(
        forecast
    ):

        result.append({
            "timestamp":
            (
                last +
                timedelta(
                    minutes=10*(i+1)
                )
            ).isoformat(),

            "value": float(value)
        })

    return result