from pydantic import BaseModel

class PredictionPoint(BaseModel):

    timestamp: str

    value: float

class PredictionResponse(BaseModel):

    predictions: list[PredictionPoint]