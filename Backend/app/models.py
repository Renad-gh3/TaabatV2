# backend/models.py

from sqlalchemy import (
    Column,
    Integer,
    String,
    Boolean,
    Float,
    Date,
    ForeignKey,
)
from sqlalchemy.orm import relationship
from app.database import Base
from sqlalchemy import Column, Integer, String, Boolean, Date, ForeignKey
from app.database import Base
from sqlalchemy import Column, Integer, String, Float, ForeignKey


# ===========================
#        USERS TABLE
# ===========================
class User(Base):
    __tablename__ = "users"

    user_id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    supabase_uid = Column(String, unique=True, index=True, nullable=True)

    name = Column(String, nullable=False)
    email = Column(String, unique=True, index=True, nullable=False)
    password = Column(String, nullable=False)

    location = Column(String,  nullable=False)
    latitude = Column(Float,  nullable=False)
    longitude = Column(Float,  nullable=False)

    role = Column(String, nullable=False)  # Farmer / Shopper
    created_at = Column(Date,  nullable=True)

    farms = relationship(
        "Farm",
        back_populates="user",
        cascade="all, delete-orphan",
    )
    images = relationship(
        "FruitImage",
        back_populates="user",
        cascade="all, delete-orphan",
    )
    reminders = relationship(
        "Reminder",
        back_populates="user",
        cascade="all, delete-orphan",
    )




# ===========================
#        FARM TABLE
# ===========================
class Farm(Base):
    __tablename__ = "farms"

    farm_id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    user_id = Column(Integer, ForeignKey("users.user_id", ondelete="CASCADE"), nullable=False)
    
    name = Column(String, nullable=False)
    location = Column(String)
    latitude = Column(Float, nullable=True)
    longitude = Column(Float, nullable=True)
    is_open = Column(Boolean, default=True)
    
    founded_year = Column(Integer, nullable=True)
    image_url = Column(String, nullable=True)

    user = relationship("User", back_populates="farms")
    fruits = relationship(
        "FarmFruit",
        back_populates="farm",
        cascade="all, delete-orphan",
    )
    crops = relationship("Crop", back_populates="farm", cascade="all, delete")
    reminders = relationship(
        "Reminder",
        back_populates="farm",
        cascade="all, delete-orphan",
    )


# ===========================
#        FRUIT TABLE
# ===========================
class Fruit(Base):
    __tablename__ = "fruits"

    fruit_id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    fruit_type = Column(String, unique=True, nullable=False)

    nutritional_info = relationship(
        "NutritionalInfo",
        back_populates="fruit",
        uselist=False
    )

    farm_links = relationship(
        "FarmFruit",
        back_populates="fruit",
        cascade="all, delete-orphan",
    )
    images = relationship("FruitImage", back_populates="fruit")
    reminders = relationship("Reminder", back_populates="fruit")


class Crop(Base):
    __tablename__ = "crops"

    crop_id = Column(Integer, primary_key=True, index=True)
    farm_id = Column(Integer, ForeignKey("farms.farm_id", ondelete="CASCADE"))
    fruit_id = Column(Integer, ForeignKey("fruits.fruit_id"))
    name = Column(String)

    quantity = Column(Integer)
    harvest_date = Column(Date)
    image_url = Column(String)

    fruit = relationship("Fruit")
    farm = relationship("Farm", back_populates="crops")

# ===========================
#      FARM_FRUIT TABLE
# ===========================
class FarmFruit(Base):
    __tablename__ = "farm_fruits"

    farm_id = Column(Integer, ForeignKey("farms.farm_id", ondelete="CASCADE"), primary_key=True)
    fruit_id = Column(Integer, ForeignKey("fruits.fruit_id", ondelete="CASCADE"), primary_key=True)

    farm = relationship("Farm", back_populates="fruits")
    fruit = relationship("Fruit", back_populates="farm_links")


# ===========================
#     FRUIT IMAGE TABLE
# ===========================
class FruitImage(Base):
    __tablename__ = "fruit_images"

    image_id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    user_id = Column(Integer, ForeignKey("users.user_id", ondelete="SET NULL"))
    fruit_id = Column(Integer, ForeignKey("fruits.fruit_id"))
    farm_id = Column(Integer, ForeignKey("farms.farm_id"), nullable=True)

    ripeness = Column(String)
    yield_production = Column(String)
    image_url = Column(String)
    upload_date = Column(Date)
    is_saved = Column(Boolean, default=False)

    user = relationship("User", back_populates="images")
    fruit = relationship("Fruit", back_populates="images")
    
    reminders = relationship("Reminder", back_populates="image")


# ===========================
#   NUTRITION INFO TABLE
# ===========================
class NutritionalInfo(Base):
    __tablename__ = "nutritional_info"

    nutritional_id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    energy = Column(Float, nullable=True)
    water = Column(Float, nullable=True)
    protein = Column(Float, nullable=True)
    total_fat = Column(Float, nullable=True)
    carbs = Column(Float, nullable=True)
    fiber = Column(Float, nullable=True)
    sugar = Column(Float, nullable=True)
    calcium = Column(Float, nullable=True)
    iron = Column(Float, nullable=True)
    fruit_id = Column(Integer, ForeignKey("fruits.fruit_id"), nullable=True)

    fruit = relationship("Fruit", back_populates="nutritional_info")
    ripeness = Column(String)

    

# ===========================
#        REMINDER TABLE
# ===========================
class Reminder(Base):
    __tablename__ = "reminders"

    reminder_id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    user_id = Column(Integer, ForeignKey("users.user_id", ondelete="CASCADE"))
    image_id = Column(Integer, ForeignKey("fruit_images.image_id"))
    image_url = Column(String, nullable=True)
    farm_id = Column(Integer, ForeignKey("farms.farm_id"))
    fruit_id = Column(Integer, ForeignKey("fruits.fruit_id"))

    message = Column(String, nullable=True)
    is_read = Column(Boolean, default=False)
    date_sent = Column(Date, nullable=True)
    bloom_date = Column(Date, nullable=True)
    days_left = Column(Integer, nullable=True)

    user = relationship("User", back_populates="reminders")
    image = relationship("FruitImage", back_populates="reminders")
    farm = relationship("Farm", back_populates="reminders")
    fruit = relationship("Fruit", back_populates="reminders")