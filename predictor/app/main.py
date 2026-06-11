from fastapi import FastAPI

from app.routes.prediction import (
    router
)

from app.core.model_registry import (
    load_models
)

app = FastAPI(
    title="Prediction Service"
)

@app.on_event("startup")
def startup():

    load_models()

app.include_router(router)