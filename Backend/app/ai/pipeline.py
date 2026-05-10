from PIL import Image

from app.ai.yolo_detector import detect_and_crop
from app.ai.fruit_classifier import classify_fruit
from app.ai.date_classifier import classify_date
from app.ai.ripeness_classifier import RipenessClassifier
from app.ai.weather_provider import get_recent_weather_data


FRUIT_CONFIDENCE_THRESHOLD = 0.75
DATE_CONFIDENCE_THRESHOLD = 0.70
RIPENESS_CONFIDENCE_THRESHOLD = 0.70

ripeness_model = RipenessClassifier()


def run_ripeness_if_needed(cropped_image: Image.Image, final_label: str):
    final_label = final_label.lower().strip()

    if final_label in ["apple", "orange", "medjool"]:
        return ripeness_model.predict(cropped_image, final_label)

    return {
        "ripeness": None,
        "confidence": None
    }


def build_response(
    detection_result,
    fruit_result,
    final_label,
    final_confidence,
    latitude=None,
    longitude=None,
    second_stage_used=None,
    date_type=None,
    ripeness_result=None,
):
    if ripeness_result is None:
        ripeness_result = {
            "ripeness": None,
            "confidence": None
        }

    ripeness = ripeness_result["ripeness"]
    ripeness_confidence = ripeness_result["confidence"]

    estimated_days_to_ripe = None
    weather_used = False
    weather_available = False

    # نحسب الأيام فقط إذا الثمرة غير ناضجة
    # لا نوقف الحساب بسبب confidence منخفض؛ لأن user يحتاج التقدير إذا الحالة unripe
    if ripeness == "unripe":
        weather_data = get_recent_weather_data(
            latitude=latitude,
            longitude=longitude
        )

        if weather_data:
            weather_available = True
            estimated_days_to_ripe = estimate_days_to_ripe(
              fruit_type=final_label,
              ripeness=ripeness,
              weather_data=weather_data,
              ripeness_confidence=ripeness_confidence
)
            weather_used = estimated_days_to_ripe is not None
        else:
            weather_available = False
            estimated_days_to_ripe = None
            weather_used = False

    elif ripeness in ["ripe", "overripe"]:
        estimated_days_to_ripe = 0
        weather_used = False
        weather_available = False

    else:
        estimated_days_to_ripe = None
        weather_used = False
        weather_available = False

    is_unknown = final_label == "unknown"

    return {
        "success": True,
        "fruit_type": final_label,
        "date_type": date_type,
        "ripeness": ripeness,
        "estimated_days_to_ripe": estimated_days_to_ripe,
        "confidence": {
            "detection": detection_result["yolo_confidence"],
            "fruit_type": fruit_result["confidence"],
            "date_type": final_confidence if second_stage_used == "date_classifier" else None,
            "ripeness": ripeness_confidence,
        },
        "is_unknown": is_unknown,
        "weather_used": weather_used,
        "debug": {
            "detected_object": detection_result["detected_object"],
            "bbox": detection_result["bbox"],
            "fruit_classifier_label": fruit_result["label"],
            "fruit_classifier_confidence": fruit_result["confidence"],
            "final_label": final_label,
            "final_confidence": final_confidence,
            "second_stage_used": second_stage_used,
            "weather_source": "open_meteo",
            "weather_available": weather_available,
            "latitude": latitude,
            "longitude": longitude,
            "ripeness_confidence_threshold": RIPENESS_CONFIDENCE_THRESHOLD,
        },
        "message": build_message(
            final_label,
            date_type,
            ripeness,
            estimated_days_to_ripe,
            ripeness_confidence,
            weather_available,
        ),
    }


def build_message(
    fruit_type,
    date_type,
    ripeness,
    days,
    ripeness_confidence=None,
    weather_available=False,
):
    if fruit_type == "unknown":
        return "Unable to confidently identify the fruit."

    name = fruit_type
    if date_type:
        name = f"{fruit_type} ({date_type})"

    if ripeness is None:
        return f"{name} detected. Ripeness estimation is not available for this type."

    if ripeness == "unripe":
        if days is not None:
            return f"{name} detected as unripe. Estimated {days} days to ripe."
        if not weather_available:
            return f"{name} detected as unripe, but weather data is unavailable."
        return f"{name} detected as unripe. Days estimation is unavailable."

    if ripeness in ["ripe", "overripe"]:
        return f"{name} detected as {ripeness}."

    return f"{name} detected as {ripeness}."


def run_prediction_pipeline(image: Image.Image, latitude=None, longitude=None) -> dict:
    detection_result = detect_and_crop(image)
    cropped_image = detection_result["cropped_image"]

    fruit_result = classify_fruit(cropped_image)

    fruit_label = fruit_result["label"].lower().strip()
    fruit_confidence = fruit_result["confidence"]

    if fruit_confidence < FRUIT_CONFIDENCE_THRESHOLD:
        return build_response(
            detection_result=detection_result,
            fruit_result=fruit_result,
            final_label="unknown",
            final_confidence=fruit_confidence,
            latitude=latitude,
            longitude=longitude,
            second_stage_used=None,
        )

    if fruit_label == "date":
        date_result = classify_date(cropped_image)
        date_label = date_result["label"].lower().strip()
        date_confidence = date_result["confidence"]

        if date_confidence < DATE_CONFIDENCE_THRESHOLD:
            final_label = "date"
            date_type = "other_date"
            final_confidence = date_confidence
        else:
            date_type = date_label
            final_label = date_label if date_label == "medjool" else "date"
            final_confidence = date_confidence

        ripeness_result = run_ripeness_if_needed(cropped_image, final_label)

        return build_response(
            detection_result=detection_result,
            fruit_result=fruit_result,
            final_label=final_label,
            final_confidence=final_confidence,
            latitude=latitude,
            longitude=longitude,
            second_stage_used="date_classifier",
            date_type=date_type,
            ripeness_result=ripeness_result,
        )

    final_label = fruit_label
    final_confidence = fruit_confidence

    ripeness_result = run_ripeness_if_needed(cropped_image, final_label)

    return build_response(
        detection_result=detection_result,
        fruit_result=fruit_result,
        final_label=final_label,
        final_confidence=final_confidence,
        latitude=latitude,
        longitude=longitude,
        second_stage_used=None,
        ripeness_result=ripeness_result,
    )


if __name__ == "__main__":
    img = Image.open(r"C:\Users\Dell\OneDrive\المستندات\apple.jpg").convert("RGB")

    result = run_prediction_pipeline(
        image=img,
        latitude=21.4858,
        longitude=39.1925
    )

    print(result)