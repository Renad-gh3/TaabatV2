from sqlalchemy.orm import Session
from app.models import Fruit, NutritionalInfo


RIPENESS_FRUITS = {"apple", "orange", "medjool"}


def normalize(value: str | None):
    if value is None:
        return None
    return value.strip().lower().replace(" ", "_").replace("-", "_")


def get_nutrition_by_label(
    db: Session,
    label: str,
    ripeness: str | None = None,
):
    label = normalize(label)
    ripeness = normalize(ripeness)

    fruit = db.query(Fruit).filter(Fruit.fruit_type == label).first()

    if not fruit:
        return None

    query = db.query(NutritionalInfo).filter(
        NutritionalInfo.fruit_id == fruit.fruit_id
    )

    # نستخدم حالة النضج فقط للتفاح والبرتقال والمجدول
    if label in RIPENESS_FRUITS and ripeness:
        query = query.filter(NutritionalInfo.ripeness == ripeness)

    nutrition = query.first()

    if not nutrition:
        return None

    return {
        "fruit_type": fruit.fruit_type,
        "ripeness": nutrition.ripeness,
        "energy": nutrition.energy,
        "water": nutrition.water,
        "protein": nutrition.protein,
        "total_fat": nutrition.total_fat,
        "carbs": nutrition.carbs,
        "fiber": nutrition.fiber,
        "sugar": nutrition.sugar,
        "calcium": nutrition.calcium,
        "iron": nutrition.iron,
    }