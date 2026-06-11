from pydantic import BaseModel
from datetime import datetime

class PredictionRequest(BaseModel):

    client_id: int

    sector_id: int | None = None

    device_id: int | None = None

    horizon: int | None = None

    forecast_until: datetime | None = None