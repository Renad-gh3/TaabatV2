from typing import Optional
from datetime import date, datetime


def normalize_text(value: str | None) -> str:
    if value is None:
        return ""

    return (
        value.strip()
        .lower()
        .replace(" ", "")
        .replace("_", "")
        .replace("-", "")
    )


def normalize_fruit_type(fruit_type: str | None) -> str:
    """
    Converts model/app fruit labels into keys used by GDD config.

    Examples:
    Apple -> apple
    Orange -> orange
    Date (Medjool) -> medjool
    date_medjool -> medjool
    """
    fruit_norm = normalize_text(fruit_type)

    if "medjool" in fruit_norm:
        return "medjool"

    if "apple" in fruit_norm:
        return "apple"

    if "orange" in fruit_norm:
        return "orange"

    return fruit_norm


def parse_date(value) -> Optional[date]:
    """
    Accepts date object or string in YYYY-MM-DD format.
    Returns None if invalid or missing.
    """
    if value is None:
        return None

    if isinstance(value, date):
        return value

    if isinstance(value, str):
        try:
            return datetime.strptime(value, "%Y-%m-%d").date()
        except ValueError:
            return None

    return None


def estimate_days_to_ripe(
    fruit_type: str,
    ripeness: str | None,
    avg_temp: Optional[float] = None,
    humidity: Optional[float] = None,
    bloom_date: Optional[str | date] = None,
    today: Optional[date] = None,
) -> Optional[int]:
    """
    Estimates remaining days until ripeness using a GDD-based calculation.

    Works only when ripeness = unripe.

    If bloom_date is provided:
        Uses advanced GDD calculation based on accumulated GDD since bloom.

    If bloom_date is not provided:
        Uses simplified calculation based on fixed remaining GDD.
    """

    ripeness_norm = normalize_text(ripeness)

    if ripeness_norm != "unripe":
        return None

    fruit_norm = normalize_fruit_type(fruit_type)

    gdd_config = {
        "apple": {
            "base_temp": 10.0,
            "required_total_gdd": 900.0,
            "required_remaining_gdd": 120.0,
        },
        "orange": {
            "base_temp": 13.0,
            "required_total_gdd": 1200.0,
            "required_remaining_gdd": 160.0,
        },
        "medjool": {
            "base_temp": 18.0,
            "required_total_gdd": 1800.0,
            "required_remaining_gdd": 220.0,
        },
    }

    if fruit_norm not in gdd_config:
        return None

    if avg_temp is None:
        return None

    try:
        avg_temp = float(avg_temp)
    except (TypeError, ValueError):
        return None

    config = gdd_config[fruit_norm]
    base_temp = config["base_temp"]

    daily_gdd = max(0.0, avg_temp - base_temp)

    if daily_gdd <= 0:
        return None

    parsed_bloom_date = parse_date(bloom_date)

    # CASE 1: Advanced calculation using bloom date
    if parsed_bloom_date is not None:
        if today is None:
            today = date.today()

        if parsed_bloom_date > today:
            return None

        days_since_bloom = (today - parsed_bloom_date).days
        accumulated_gdd = days_since_bloom * daily_gdd

        required_total_gdd = config["required_total_gdd"]
        remaining_gdd = required_total_gdd - accumulated_gdd

        if remaining_gdd <= 0:
            return 1

        days_left = round(remaining_gdd / daily_gdd)

        return max(days_left, 1)

    # CASE 2: Simplified calculation without bloom date
    remaining_gdd = config["required_remaining_gdd"]
    days_left = round(remaining_gdd / daily_gdd)

    return max(days_left, 1)