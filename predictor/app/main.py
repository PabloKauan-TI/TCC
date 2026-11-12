from fastapi import FastAPI
from prometheus_fastapi_instrumentator import Instrumentator

from app.routes.prediction import (
    router
)

from app.core.model_registry import (
    load_models
)

app = FastAPI(
    title="Prediction Service"
)

# Instrumentação de métricas RED (Rate, Errors, Duration) Prometheus
Instrumentator().instrument(app).expose(app)

@app.on_event("startup")
def startup():

    load_models()

app.include_router(router)
