from fastapi import APIRouter

from app.schemas.prediction_request import (
    PredictionRequest
)

from app.services.prediction_service import (
    predict
)

router = APIRouter(
    prefix="/prediction",
    tags=["Prediction"]
)

@router.post("/")
def make_prediction(
    request: PredictionRequest
):

    result = predict(
        request
    )

    return {
        "predictions": result
    }