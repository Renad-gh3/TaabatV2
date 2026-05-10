from typing import Optional, Dict, Any
from pydantic import BaseModel


class NutritionData(BaseModel):
    fruit_type: str
    ripeness: Optional[str] = None

    energy: Optional[float] = None
    water: Optional[float] = None
    protein: Optional[float] = None
    total_fat: Optional[float] = None
    carbs: Optional[float] = None
    fiber: Optional[float] = None
    sugar: Optional[float] = None
    calcium: Optional[float] = None
    iron: Optional[float] = None


class PredictionResponse(BaseModel):
    success: bool
    fruit_type: str
    date_type: Optional[str] = None
    ripeness: Optional[str] = None
    estimated_days_to_ripe: Optional[int] = None
    confidence: Dict[str, Any]
    is_unknown: bool
    weather_used: bool
    message: str
    nutrition: Optional[NutritionData] = None