import requests
from datetime import datetime, timedelta


def get_recent_weather_data(latitude=21.4858, longitude=39.1925, days=14):
    latitude = latitude or 21.4858
    longitude = longitude or 39.1925

    end_date = datetime.today() - timedelta(days=1)
    start_date = end_date - timedelta(days=days)

    url = "https://archive-api.open-meteo.com/v1/archive"

    params = {
        "latitude": latitude,
        "longitude": longitude,
        "start_date": start_date.strftime("%Y-%m-%d"),
        "end_date": end_date.strftime("%Y-%m-%d"),
        "daily": "temperature_2m_max,temperature_2m_min",
        "timezone": "auto",
    }

    try:
        response = requests.get(url, params=params, timeout=10)

        if response.status_code != 200:
            print("Weather API error:", response.status_code, response.text[:200])
            return None

        data = response.json()
        daily = data.get("daily", {})

        tmax_list = daily.get("temperature_2m_max", [])
        tmin_list = daily.get("temperature_2m_min", [])

        weather_data = []

        for tmax, tmin in zip(tmax_list, tmin_list):
            if tmax is not None and tmin is not None:
                weather_data.append({
                    "tmax": tmax,
                    "tmin": tmin,
                })

        if not weather_data:
            return None

        return weather_data

    except Exception as e:
        print("Weather provider failed:", e)
        return None