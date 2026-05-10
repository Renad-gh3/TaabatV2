from datetime import date
from sqlalchemy.orm import Session

from app.models import Reminder
from app.schemas.reminder_schema import ReminderCreate


def create_reminder(db: Session, user_id: int | None, data: ReminderCreate):
    reminder = Reminder(
        user_id=user_id,
        image_id=data.image_id,
        farm_id=data.farm_id,
        fruit_id=data.fruit_id,
        message=data.message,
        is_read=False,
        date_sent=data.date_sent or date.today(),
    )

    db.add(reminder)
    db.commit()
    db.refresh(reminder)

    return reminder


def get_user_reminders(db: Session, user_id: int | None):
    query = db.query(Reminder)

    if user_id is not None:
        query = query.filter(Reminder.user_id == user_id)

    return query.order_by(Reminder.reminder_id.desc()).all()