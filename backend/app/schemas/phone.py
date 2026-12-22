from typing import Literal, Optional
from pydantic import BaseModel, Field, field_validator


class PhoneInput(BaseModel):
    brand: str = Field(..., examples=["Samsung"])
    os: str = Field("Android", examples=["Android"])
    screen_size: float = Field(..., ge=5, le=35, description="Screen diagonal in cm")
    rear_camera_mp: float = Field(..., ge=0, le=200)
    front_camera_mp: float = Field(..., ge=0, le=100)
    internal_memory: float = Field(..., ge=0.5, le=2048, description="Storage in GB")
    ram: float = Field(..., ge=0.25, le=32, description="RAM in GB")
    battery: float = Field(..., ge=500, le=20000, description="mAh")
    weight: float = Field(..., ge=50, le=1500, description="grams")
    release_year: int = Field(..., ge=2005, le=2030)
    usage_months: float = Field(..., ge=0, le=120, description="How long the phone has been used (months)")
    has_4g: bool = True
    has_5g: bool = False
    asking_price: Optional[float] = Field(None, gt=0, description="Optional asking price in MAD")

    @field_validator("brand", "os")
    @classmethod
    def _strip(cls, v: str) -> str:
        v = v.strip()
        if not v:
            raise ValueError("must not be empty")
        return v


class EvaluatePriceInput(PhoneInput):
    asking_price: float = Field(..., gt=0, description="Asking price in MAD")


class Calibration(BaseModel):
    mad_per_dataset_unit: float
    status: str
    note: str


class PredictionOut(BaseModel):
    predicted_price: float
    currency: str
    selected_model: str
    price_index: float
    range_low: float
    range_high: float
    range_confidence: float
    range_method: str
    calibration: Calibration
    top_factors: list[dict]
    input_echo: dict


class EvaluationOut(PredictionOut):
    asking_price: float
    difference: float
    difference_pct: float
    price_status: Literal["low", "fair", "slightly_high", "high"]
    thresholds: dict
