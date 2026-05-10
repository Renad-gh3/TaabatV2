
# ================================
# main.py — Taabat API
# ================================

from datetime import datetime, timedelta
import shutil
import os
import requests
import random
import smtplib
from email.message import EmailMessage

from fastapi import FastAPI, Depends, HTTPException, UploadFile, File
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm
from fastapi.staticfiles import StaticFiles
from sqlalchemy.orm import Session
from jose import jwt, JWTError
from passlib.context import CryptContext
from pydantic import BaseModel, EmailStr, Field
from dotenv import load_dotenv
from typing import List, Optional
from math import radians, cos, sin, asin, sqrt

from app.api.reminder import router as reminder_router

from app.api.prediction import router as prediction_router
from app.api.weather import router as weather_router
from app.auth.dependencies import get_current_user

from app import models
from app.database import get_db


load_dotenv()

# =====================================
# Authentication Setup
# =====================================
pwd_context = CryptContext(schemes=["sha256_crypt"], deprecated="auto")

SECRET_KEY = os.getenv("SECRET_KEY") or "TaabatVerySecureKey2025!"
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 60

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/login")


# =====================================
# Helper Functions
# =====================================
def verify_password(plain_password, hashed):
    return pwd_context.verify(plain_password, hashed)


def get_password_hash(password):
    return pwd_context.hash(password)


def create_access_token(data: dict):
    expire = datetime.utcnow() + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    data.update({"exp": expire})
    return jwt.encode(data, SECRET_KEY, algorithm=ALGORITHM)


# =====================================
# Forgot Password Setup
# =====================================
RESET_CODES = {}

SMTP_EMAIL = "taabatproject@gmail.com"
SMTP_APP_PASSWORD = "onnhmfgbuxhdugpd"


def generate_reset_code():
    return str(random.randint(100000, 999999))


def send_reset_email(to_email: str, code: str):
    if not SMTP_EMAIL or not SMTP_APP_PASSWORD:
        raise HTTPException(500, "SMTP email settings are missing")

    msg = EmailMessage()
    msg["Subject"] = "Taabat Password Reset Code"
    msg["From"] = SMTP_EMAIL
    msg["To"] = to_email

    msg.set_content(
        f"""
Hello,

Your Taabat password reset code is:

{code}

This code will expire in 10 minutes.

If you did not request this, please ignore this email.

Taabat Team
"""
    )

    try:
        with smtplib.SMTP_SSL("smtp.gmail.com", 465) as smtp:
            smtp.login(SMTP_EMAIL, SMTP_APP_PASSWORD)
            smtp.send_message(msg)
    except Exception as e:
        raise HTTPException(500, f"Failed to send email: {str(e)}")



# =====================================
# Pydantic Schemas
# =====================================
class SupabaseLoginRequest(BaseModel):
    supabase_uid: str
    email: EmailStr

class ForgotPasswordRequest(BaseModel):
    email: EmailStr


class VerifyResetCodeRequest(BaseModel):
    email: EmailStr
    code: str


class ResetPasswordRequest(BaseModel):
    email: EmailStr
    code: str
    new_password: str

class UserBase(BaseModel):
    name: str
    email: EmailStr
    password: str | None = None
    location: str | None = None
    latitude: float | None = None
    longitude: float | None = None
    role: str


class UserOut(BaseModel):
    user_id: int
    name: str
    email: EmailStr
    location: str | None
    latitude: float | None
    longitude: float | None
    role: str
    created_at: datetime | None

    class Config:
        from_attributes = True


class Token(BaseModel):
    access_token: str
    token_type: str = "bearer"


class CropCreate(BaseModel):
    name: str
    quantity: int
    image_url: str | None = None
    harvest_date: str | None = None


class FarmCreate(BaseModel):
    name: str
    location: str
    fruits: List[str]
    is_open: bool = False
    latitude: float | None
    longitude: float | None
    crops: List[CropCreate] = Field(default_factory=list)
    founded_year: Optional[int] = None
    image_url: Optional[str] = None


class LocationUpdate(BaseModel):
    latitude: float
    longitude: float


class FarmOut(BaseModel):
    farm_id: int
    name: str
    location: str | None
    fruits: List[str] | None = []
    is_open: bool
    latitude: float | None
    longitude: float | None
    distance_km: float | None = None

    class Config:
        from_attributes = True


class FarmUpdate(BaseModel):
    name: Optional[str] = None
    location: Optional[str] = None
    fruits: Optional[List[str]] = None
    is_open: Optional[bool] = None
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    founded_year: Optional[int] = None
    image_url: Optional[str] = None
    crops: Optional[List[dict]] = None


class NutritionOut(BaseModel):
    fruit_type: str
    energy: float | None = None
    water: float | None = None
    protein: float | None = None
    total_fat: float | None = None
    carbs: float | None = None
    fiber: float | None = None
    sugar: float | None = None
    calcium: float | None = None
    iron: float | None = None

    class Config:
        from_attributes = True


class WeatherOut(BaseModel):
    temperature_c: float
    humidity: float
    wind_kph: float
    rain_mm: float
    condition: str


class UpdateUser(BaseModel):
    name: str
    email: EmailStr
    password: str | None = None


class UpdateLocation(BaseModel):
    latitude: float
    longitude: float


# =====================================
# FastAPI App
# =====================================
app = FastAPI(title="Taabat API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
    expose_headers=["Authorization"],
)

app.include_router(prediction_router)
app.include_router(weather_router)
app.include_router(reminder_router)

@app.get("/")
def root():
    return {"message": "Taabat API is running"}


# ------------------------
# Register
# ------------------------
@app.post("/register", response_model=UserOut)
def register_user(user: UserBase, db: Session = Depends(get_db)):
    exists = db.query(models.User).filter(models.User.email == user.email).first()

    if exists:
        raise HTTPException(400, "Email already exists")

    hashed_pw = (
        get_password_hash(user.password)
        if user.password
        else "supabase_auth"
    )

    db_user = models.User(
        name=user.name,
        email=user.email,
        password=hashed_pw,
        location=user.location,
        latitude=user.latitude,
        longitude=user.longitude,
        role=user.role,
        created_at=datetime.utcnow().date(),
    )


    db.add(db_user)
    db.commit()
    db.refresh(db_user)

    return db_user


# ------------------------
# Login
# ------------------------
@app.post("/login", response_model=Token)
def login(
    form: OAuth2PasswordRequestForm = Depends(),
    db: Session = Depends(get_db),
):
    user = db.query(models.User).filter(
        models.User.email == form.username.lower()
    ).first()

    if not user or not verify_password(form.password, user.password):
        raise HTTPException(401, "Invalid email or password")

    token = create_access_token({"sub": str(user.user_id)})

    return {"access_token": token, "token_type": "bearer"}

# -----------------------------------------------------------------------------------------------+

@app.post("/auth/supabase-login", response_model=Token)
def supabase_login(data: SupabaseLoginRequest, db: Session = Depends(get_db)):
    user = db.query(models.User).filter(
        models.User.supabase_uid == data.supabase_uid
    ).first()

    if not user:
        user = db.query(models.User).filter(
            models.User.email == data.email.lower()
        ).first()

    if not user:
        raise HTTPException(404, "User profile not found")

    if not user.supabase_uid:
        user.supabase_uid = data.supabase_uid
        db.commit()
        db.refresh(user)

    token = create_access_token({"sub": str(user.user_id)})
    return {"access_token": token, "token_type": "bearer"}


# ------------------------
# Forgot Password - Send Code
# ------------------------
@app.post("/forgot-password/send-code")
def forgot_password_send_code(
    data: ForgotPasswordRequest,
    db: Session = Depends(get_db),
):
    email = data.email.lower()

    user = db.query(models.User).filter(models.User.email == email).first()

    if not user:
        raise HTTPException(404, "Email not found")

    code = generate_reset_code()

    RESET_CODES[email] = {
        "code": code,
        "expires_at": datetime.utcnow() + timedelta(minutes=10),
        "verified": False,
    }

    send_reset_email(email, code)

    return {"message": "Verification code sent to email"}


# ------------------------
# Forgot Password - Verify Code
# ------------------------
@app.post("/forgot-password/verify-code")
def forgot_password_verify_code(data: VerifyResetCodeRequest):
    email = data.email.lower()

    record = RESET_CODES.get(email)

    if not record:
        raise HTTPException(400, "No reset code requested")

    if datetime.utcnow() > record["expires_at"]:
        RESET_CODES.pop(email, None)
        raise HTTPException(400, "Verification code expired")

    if data.code != record["code"]:
        raise HTTPException(400, "Invalid verification code")

    record["verified"] = True

    return {"message": "Code verified successfully"}


# ------------------------
# Forgot Password - Reset Password
# ------------------------
@app.post("/forgot-password/reset")
def forgot_password_reset(
    data: ResetPasswordRequest,
    db: Session = Depends(get_db),
):
    email = data.email.lower()

    record = RESET_CODES.get(email)

    if not record:
        raise HTTPException(400, "No reset request found")

    if datetime.utcnow() > record["expires_at"]:
        RESET_CODES.pop(email, None)
        raise HTTPException(400, "Verification code expired")

    if data.code != record["code"] or record["verified"] is not True:
        raise HTTPException(400, "Code is not verified")

    user = db.query(models.User).filter(models.User.email == email).first()

    if not user:
        raise HTTPException(404, "User not found")

    user.password = get_password_hash(data.new_password)

    db.commit()

    RESET_CODES.pop(email, None)

    return {"message": "Password reset successfully"}


# ------------------------
# My Profile
# ------------------------
@app.get("/me", response_model=UserOut)
def get_me(current=Depends(get_current_user)):
    return current


# ------------------------
# Update My Profile
# ------------------------
@app.put("/me", response_model=UserOut)
def update_me(
    data: UpdateUser,
    current=Depends(get_current_user),
    db: Session = Depends(get_db),
):
    email_exists = db.query(models.User).filter(
        models.User.email == data.email,
        models.User.user_id != current.user_id,
    ).first()

    if email_exists:
        raise HTTPException(400, "Email already used")

    current.name = data.name
    current.email = data.email

    if data.password and data.password.strip() != "":
        current.password = get_password_hash(data.password)

    db.commit()
    db.refresh(current)

    return current


# ------------------------
# Update User Location
# ------------------------
@app.put("/users/location")
def update_user_location(
    location: LocationUpdate,
    db: Session = Depends(get_db),
    current_user=Depends(get_current_user),
):
    user = db.query(models.User).filter(
        models.User.user_id == current_user.user_id
    ).first()

    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    user.latitude = location.latitude
    user.longitude = location.longitude

    db.commit()

    return {
        "message": "Location updated",
        "latitude": user.latitude,
        "longitude": user.longitude,
    }


# ------------------------
# Add Farm
# ------------------------
@app.post("/farms")
def add_farm(
    data: FarmCreate,
    current=Depends(get_current_user),
    db: Session = Depends(get_db),
):
    if current.role != "Farmer":
        raise HTTPException(403, "Only farmers can add farms")

    farm = models.Farm(
        name=data.name,
        location=data.location,
        user_id=current.user_id,
        is_open=data.is_open,
        latitude=data.latitude,
        longitude=data.longitude,
        founded_year=data.founded_year,
        image_url=data.image_url,
    )

    db.add(farm)
    db.commit()
    db.refresh(farm)

    if data.fruits:
        for fruit_name in data.fruits:
            fruit = db.query(models.Fruit).filter(
                models.Fruit.fruit_type == fruit_name
            ).first()

            if not fruit:
                fruit = models.Fruit(fruit_type=fruit_name)
                db.add(fruit)
                db.commit()
                db.refresh(fruit)

            link = models.FarmFruit(
                farm_id=farm.farm_id,
                fruit_id=fruit.fruit_id,
            )

            db.add(link)

        db.commit()

    if data.crops:
        for crop in data.crops:
            fruit = db.query(models.Fruit).filter(
                models.Fruit.fruit_type == crop.name
            ).first()

            if not fruit:
                fruit = models.Fruit(fruit_type=crop.name)
                db.add(fruit)
                db.commit()
                db.refresh(fruit)

            crop_row = models.Crop(
                name=crop.name,
                quantity=crop.quantity,
                harvest_date=datetime.strptime(
                    crop.harvest_date, "%Y-%m-%d"
                ).date() if crop.harvest_date else None,
                image_url=crop.image_url,
                farm_id=farm.farm_id,
                fruit_id=fruit.fruit_id,
            )

            db.add(crop_row)

        db.commit()

    return {"message": "Farm added", "farm_id": farm.farm_id}


def haversine(lat1, lon1, lat2, lon2):
    radius = 6371
    dlat = radians(lat2 - lat1)
    dlon = radians(lon2 - lon1)

    a = (
        sin(dlat / 2) ** 2
        + cos(radians(lat1))
        * cos(radians(lat2))
        * sin(dlon / 2) ** 2
    )

    c = 2 * asin(sqrt(a))

    return radius * c


# ------------------------
# Get All Open Farms (Shopper)
# ------------------------
@app.get("/farms", response_model=List[FarmOut])
def get_all_farms(
    current=Depends(get_current_user),
    db: Session = Depends(get_db),
):
    if current.latitude is None or current.longitude is None:
        raise HTTPException(400, "User location not set")

    farms = db.query(models.Farm).filter(models.Farm.is_open == True).all()

    result = []

    for farm in farms:
        fruits = []

        for f in farm.fruits:
            if f.fruit:
                fruits.append(f.fruit.fruit_type)

        
        nearest_harvest = None
        valid_dates = [
        c.harvest_date
        for c in farm.crops
        if c.harvest_date is not None
        ]

        if valid_dates:
            nearest_harvest = min(valid_dates)

        distance = None

        if farm.latitude is not None and farm.longitude is not None:
            distance = haversine(
                current.latitude,
                current.longitude,
                farm.latitude,
                farm.longitude,
            )

        result.append(
            {
                "farm_id": farm.farm_id,
                "name": farm.name,
                "location": farm.location,
                "fruits": fruits,
                "is_open": farm.is_open,
                "latitude": farm.latitude,
                "longitude": farm.longitude,
                "distance_km": round(distance, 2) if distance else None,
                "image_url": farm.image_url,
                "harvest_date": str(nearest_harvest)
                if nearest_harvest
                else None,
            }
        )

    result.sort(
        key=lambda x: (
            x["distance_km"] is None,
            x["distance_km"] or 10**9,
        )
    )

    return result


# ------------------------
# Get My Farms
# ------------------------
@app.get("/farms/me")
def get_my_farms(
    current=Depends(get_current_user),
    db: Session = Depends(get_db),
):
    farms = db.query(models.Farm).filter(
        models.Farm.user_id == current.user_id
    ).all()

    result = []

    for farm in farms:
        fruits = [f.fruit.fruit_type for f in farm.fruits]

        result.append(
            {
                "farm_id": farm.farm_id,
                "name": farm.name,
                "location": farm.location,
                "latitude": farm.latitude,
                "longitude": farm.longitude,
                "is_open": farm.is_open,
                "fruits": fruits or [],
                "founded_year": farm.founded_year,
                "image_url": farm.image_url,
            }
        )

    return result


# ------------------------
# Get Crops for Farm
# ------------------------
@app.get("/farms/{farm_id}/crops")
def get_farm_crops(
    farm_id: int,
    db: Session = Depends(get_db),
):
    crops = db.query(models.Crop).filter(models.Crop.farm_id == farm_id).all()

    return [
        {
            "id": c.crop_id,
            "name": c.name,
            "quantity": c.quantity,
            "harvest_date": str(c.harvest_date) if c.harvest_date else None,
            "image_url": c.image_url,
            "type": c.name,
        }
        for c in crops
    ]


# ------------------------
# Update Farm
# ------------------------
@app.put("/farms/{farm_id}")
def update_farm(
    farm_id: int,
    data: FarmUpdate,
    current=Depends(get_current_user),
    db: Session = Depends(get_db),
):
    farm = db.query(models.Farm).filter(models.Farm.farm_id == farm_id).first()

    if not farm:
        raise HTTPException(404, "Farm not found")

    if farm.user_id != current.user_id:
        raise HTTPException(403, "Not your farm")

    update_data = data.dict(exclude_unset=True)
    update_data.pop("fruits", None)
    update_data.pop("crops", None)

    for key, value in update_data.items():
        setattr(farm, key, value)

    if data.fruits is not None:
        db.query(models.FarmFruit).filter(
            models.FarmFruit.farm_id == farm_id
        ).delete()

        for fruit_name in data.fruits:
            fruit = db.query(models.Fruit).filter(
                models.Fruit.fruit_type == fruit_name
            ).first()

            if not fruit:
                fruit = models.Fruit(fruit_type=fruit_name)
                db.add(fruit)
                db.commit()
                db.refresh(fruit)

            link = models.FarmFruit(
                farm_id=farm_id,
                fruit_id=fruit.fruit_id,
            )

            db.add(link)

    if data.crops is not None:
        db.query(models.Crop).filter(models.Crop.farm_id == farm_id).delete()

        for crop in data.crops:
            new_crop = models.Crop(
                farm_id=farm_id,
                name=crop["name"],
                quantity=crop["quantity"],
                harvest_date=crop.get("harvest_date"),
                image_url=crop.get("image_url"),
            )

            db.add(new_crop)

    db.commit()
    db.refresh(farm)

    return {"message": "Farm updated successfully"}


# ------------------------
# Delete Farm
# ------------------------
@app.delete("/farms/{farm_id}")
def delete_farm(
    farm_id: int,
    current=Depends(get_current_user),
    db: Session = Depends(get_db),
):
    farm = db.query(models.Farm).filter(models.Farm.farm_id == farm_id).first()

    if not farm:
        raise HTTPException(404, "Farm not found")

    if farm.user_id != current.user_id:
        raise HTTPException(403, "Not your farm")

    db.delete(farm)
    db.commit()

    return {"message": "Farm deleted"}


# ------------------------
# Fruit Image Placeholder
# ------------------------
@app.post("/fruit-images")
def upload_fruit_image(
    file: UploadFile = File(...),
    current=Depends(get_current_user),
):
    return {
        "message": "Image uploaded",
        "filename": file.filename,
        "user": current.user_id,
    }


# ------------------------
# Update My Location
# ------------------------
@app.patch("/users/me/location")
def update_my_location(
    data: UpdateLocation,
    current=Depends(get_current_user),
    db: Session = Depends(get_db),
):
    current.latitude = data.latitude
    current.longitude = data.longitude

    db.commit()
    db.refresh(current)

    return {
        "message": "User location updated",
        "latitude": current.latitude,
        "longitude": current.longitude,
    }


# ------------------------
# Update Farm Location
# ------------------------
@app.patch("/farms/{farm_id}/location")
def update_farm_location(
    farm_id: int,
    data: UpdateLocation,
    current=Depends(get_current_user),
    db: Session = Depends(get_db),
):
    farm = db.query(models.Farm).filter(models.Farm.farm_id == farm_id).first()

    if not farm:
        raise HTTPException(404, "Farm not found")

    if farm.user_id != current.user_id:
        raise HTTPException(403, "Not your farm")

    farm.latitude = data.latitude
    farm.longitude = data.longitude

    db.commit()
    db.refresh(farm)

    return {
        "message": "Farm location updated",
        "farm_id": farm.farm_id,
        "latitude": farm.latitude,
        "longitude": farm.longitude,
    }


# ------------------------
# Get Nearby Farms
# ------------------------
@app.get("/farms/nearby")
def get_nearby_farms(
    radius_km: float = 10,
    current=Depends(get_current_user),
    db: Session = Depends(get_db),
):
    if current.latitude is None or current.longitude is None:
        raise HTTPException(400, "User location not set")

    farms = db.query(models.Farm).filter(
        models.Farm.latitude.isnot(None),
        models.Farm.longitude.isnot(None),
        models.Farm.is_open == True,
    ).all()

    nearby = []

    for farm in farms:
        distance = haversine(
            current.latitude,
            current.longitude,
            farm.latitude,
            farm.longitude,
        )

        if distance <= radius_km:
            nearby.append(
                {
                    "farm_id": farm.farm_id,
                    "name": farm.name,
                    "location": farm.location,
                    "latitude": farm.latitude,
                    "longitude": farm.longitude,
                    "distance_km": round(distance, 2),
                }
            )

    nearby.sort(key=lambda x: x["distance_km"])

    return {
        "user_location": {
            "latitude": current.latitude,
            "longitude": current.longitude,
        },
        "radius_km": radius_km,
        "farms_found": len(nearby),
        "farms": nearby,
    }


# ------------------------
# Get Nutrition by Fruit Type
# ------------------------
@app.get("/nutrition/by-fruit/{fruit_type}", response_model=NutritionOut)
def get_nutrition_by_fruit(
    fruit_type: str,
    db: Session = Depends(get_db),
):
    nutrition = (
        db.query(models.NutritionalInfo)
        .join(models.Fruit, models.NutritionalInfo.fruit_id == models.Fruit.fruit_id)
        .filter(models.Fruit.fruit_type == fruit_type)
        .first()
    )

    if not nutrition:
        raise HTTPException(404, "Nutrition data not found for this fruit")

    return NutritionOut(
        fruit_type=fruit_type,
        energy=nutrition.energy,
        water=nutrition.water,
        protein=nutrition.protein,
        total_fat=nutrition.total_fat,
        carbs=nutrition.carbs,
        fiber=nutrition.fiber,
        sugar=nutrition.sugar,
        calcium=nutrition.calcium,
        iron=nutrition.iron,
    )


# ------------------------
# Weather Endpoint
# ------------------------
@app.get("/weather", response_model=WeatherOut)
def get_weather(lat: float, lon: float):
    try:
        url = "https://api.open-meteo.com/v1/forecast"
        params = {
            "latitude": lat,
            "longitude": lon,
            "current": (
                "temperature_2m,relative_humidity_2m,"
                "precipitation,wind_speed_10m"
            ),
        }

        r = requests.get(url, params=params, timeout=5)
        r.raise_for_status()

        data = r.json()
        current = data.get("current", {})

        temp = float(current.get("temperature_2m"))
        humidity = float(current.get("relative_humidity_2m", 0.0))
        wind = float(current.get("wind_speed_10m", 0.0))
        rain = float(current.get("precipitation", 0.0))

        return WeatherOut(
            temperature_c=temp,
            humidity=humidity,
            wind_kph=wind,
            rain_mm=rain,
            condition="Partly Cloudy",
        )

    except Exception:
        return WeatherOut(
            temperature_c=30.0,
            humidity=45.0,
            wind_kph=10.0,
            rain_mm=0.0,
            condition="Sunny (fallback)",
        )


# ------------------------
# Uploading Images
# ------------------------
@app.post("/upload")
async def upload(file: UploadFile = File(...)):
    os.makedirs("uploads", exist_ok=True)

    path = f"uploads/{file.filename}"

    with open(path, "wb") as f:
        shutil.copyfileobj(file.file, f)

    return {"url": f"/{path}"}


app.mount("/uploads", StaticFiles(directory="uploads"), name="uploads")

# ------------------------
# Get Farm By ID
# ------------------------
@app.get("/farms/{farm_id}")
def get_farm_by_id(
    farm_id: int,
    db: Session = Depends(get_db),
):
    farm = db.query(models.Farm).filter(
        models.Farm.farm_id == farm_id
    ).first()

    if not farm:
        raise HTTPException(404, "Farm not found")

    fruits = []

    for f in farm.fruits:
        if f.fruit:
            fruits.append(f.fruit.fruit_type)

    return {
        "farm_id": farm.farm_id,
        "name": farm.name,
        "location": farm.location,
        "fruits": fruits,
        "is_open": farm.is_open,
        "latitude": farm.latitude,
        "longitude": farm.longitude,
        "founded_year": farm.founded_year,
        "image_url": farm.image_url,
    }