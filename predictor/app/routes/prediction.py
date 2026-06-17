from fastapi import APIRouter

from app.schemas.prediction_request import (
    PredictionRequest
)
from app.schemas.prediction_response import (
    PredictionResponse
)

from app.services.prediction_service import (
    predict
)

router = APIRouter(
    prefix="/prediction",
    tags=["Prediction"]
)

@router.post("/", response_model=PredictionResponse)
def make_prediction(
    request: PredictionRequest
):

    return {
        "predictions": predict(request)
    }