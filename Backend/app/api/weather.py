from fastapi import APIRouter, HTTPException
import requests
import os
from dotenv import load_dotenv

load_dotenv()

router = APIRouter(tags=["Weather"])

OPENWEATHER_API_KEY = os.getenv("OPENWEATHER_API_KEY")


@router.get("/weather")
def get_weather(lat: float, lon: float):
    if not OPENWEATHER_API_KEY:
        raise HTTPException(status_code=500, detail="Weather API key not found")

    url = "https://api.openweathermap.org/data/2.5/weather"

    params = {
        "lat": lat,
        "lon": lon,
        "appid": OPENWEATHER_API_KEY,
        "units": "metric",
    }

    response = requests.get(url, params=params)

    if response.status_code != 200:
        raise HTTPException(
            status_code=response.status_code,
            detail=f"Weather API error: {response.text}",
        )

    data = response.json()

    temp = data.get("main", {}).get("temp")
    humidity = data.get("main", {}).get("humidity")
    wind_ms = data.get("wind", {}).get("speed", 0)
    wind_kph = wind_ms * 3.6

    rain_mm = 0.0
    if "rain" in data:
        rain_mm = data["rain"].get("1h") or data["rain"].get("3h") or 0.0

    weather_list = data.get("weather", [])
    condition = weather_list[0].get("description") if weather_list else "N/A"
    icon = weather_list[0].get("icon") if weather_list else None

    return {
        "city": data.get("name"),
        "temperature_c": temp,
        "condition": condition,
        "humidity": humidity,
        "wind_kph": wind_kph,
        "rain_mm": rain_mm,
        "icon": icon,

        # old names kept just in case another page uses them
        "temperature": temp,
        "description": condition,
        "wind_speed": wind_ms,
    }