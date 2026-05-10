from datetime import date
from typing import Optional
from pydantic import BaseModel


class ReminderCreate(BaseModel):
    fruit_name: str
    image_id: Optional[int] = None
    farm_id: Optional[int] = None
    image_url: Optional[str] = None
    message: Optional[str] = None

    bloom_date: Optional[date] = None
    avg_temp: Optional[float] = None
    humidity: Optional[float] = None


class ReminderResponse(BaseModel):
    reminder_id: int
    user_id: Optional[int] = None
    image_id: Optional[int] = None
    farm_id: Optional[int] = None
    fruit_id: Optional[int] = None
    message: Optional[str] = None
    is_read: Optional[bool] = False
    date_sent: Optional[date] = None
    bloom_date: Optional[date] = None
    days_left: Optional[int] = None

    fruit_name: Optional[str] = None
    farm_name: Optional[str] = None
    image_url: Optional[str] = None

    class Config:
        from_attributes = True