from datetime import date, timedelta
from typing import List

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.database import get_db
from app.schemas.reminder_schema import ReminderCreate, ReminderResponse
from app import models
from app.services.gdd_estimator import estimate_days_to_ripe
from app.auth.dependencies import get_current_user

router = APIRouter(
    prefix="/reminders",
    tags=["Reminders"]
)


def normalize_fruit_name(name: str) -> str:
    name = name.strip().lower()

    if "medjool" in name:
        return "medjool"

    if "apple" in name:
        return "apple"

    if "orange" in name:
        return "orange"

    return name


@router.post("/", response_model=ReminderResponse)
def add_reminder(
    reminder: ReminderCreate,
    db: Session = Depends(get_db),
    current=Depends(get_current_user),
):
    fruit_name = normalize_fruit_name(reminder.fruit_name)

    fruit = db.query(models.Fruit).filter(
        models.Fruit.fruit_type.ilike(fruit_name)
    ).first()

    if not fruit:
        fruit = models.Fruit(fruit_type=fruit_name)
        db.add(fruit)
        db.commit()
        db.refresh(fruit)

    days_left = estimate_days_to_ripe(
        fruit_type=fruit_name,
        ripeness="unripe",
        avg_temp=reminder.avg_temp,
        humidity=reminder.humidity,
        bloom_date=reminder.bloom_date,
    )

    if days_left is None:
        raise HTTPException(
            status_code=400,
            detail="Could not estimate harvest date"
        )

    harvest_date = date.today() + timedelta(days=days_left)

    db_reminder = models.Reminder(
        user_id=current.user_id,
        fruit_id=fruit.fruit_id,
        farm_id=reminder.farm_id,
        image_id=reminder.image_id,
        image_url=reminder.image_url,
        message=reminder.message,
        date_sent=harvest_date,
        bloom_date=reminder.bloom_date,
        days_left=days_left,
        is_read=False,
    )

    db.add(db_reminder)
    db.commit()
    db.refresh(db_reminder)

    return db_reminder


@router.get("/", response_model=List[ReminderResponse])
def list_reminders(
    db: Session = Depends(get_db),
):
    reminders = db.query(models.Reminder).all()

    return [
        {
            "reminder_id": r.reminder_id,
            "user_id": r.user_id,
            "image_id": r.image_id,
            "farm_id": r.farm_id,
            "fruit_id": r.fruit_id,
            "message": r.message,
            "is_read": r.is_read,
            "date_sent": r.date_sent,
            "bloom_date": r.bloom_date,
            "days_left": r.days_left,
            "image_url": r.image_url,
            "fruit_name": r.fruit.fruit_type if r.fruit else "Unknown",
            "farm_name": r.farm.name if r.farm else "-",
        }
        for r in reminders
    ]


@router.delete("/{reminder_id}")
def delete_reminder(
    reminder_id: int,
    db: Session = Depends(get_db),
):
    reminder = db.query(models.Reminder).filter(
        models.Reminder.reminder_id == reminder_id
    ).first()

    if not reminder:
        raise HTTPException(
            status_code=404,
            detail="Reminder not found"
        )

    db.delete(reminder)
    db.commit()

    return {"message": "Reminder deleted"}


@router.put("/{reminder_id}/read")
def mark_reminder_as_read(
    reminder_id: int,
    db: Session = Depends(get_db),
):
    reminder = db.query(models.Reminder).filter(
        models.Reminder.reminder_id == reminder_id
    ).first()

    if not reminder:
        raise HTTPException(
            status_code=404,
            detail="Reminder not found"
        )

    reminder.is_read = True
    db.commit()

    return {"message": "Reminder marked as read"}