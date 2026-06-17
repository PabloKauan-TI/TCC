from pydantic import BaseModel
from datetime import datetime
from typing import Literal

class PredictionRequest(BaseModel):

    terminal_id: int

    setor_id: int | None = None

    aparelho_id: int | None = None

    horizon: int | None = None

    forecast_until: datetime | None = None

    frequency: Literal["daily", "weekly"] = "daily"