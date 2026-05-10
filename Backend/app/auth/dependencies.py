from fastapi import Depends, HTTPException
from fastapi.security import OAuth2PasswordBearer
from jose import jwt, JWTError
from sqlalchemy.orm import Session
from passlib.context import CryptContext
from sqlalchemy.orm import Session


import os

from app.database import get_db
from app import models


oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/login")


# =====================================
# Authentication Setup
# =====================================
pwd_context = CryptContext(schemes=["sha256_crypt"], deprecated="auto")

SECRET_KEY = os.getenv("SECRET_KEY") or "TaabatVerySecureKey2025!"
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 60



def get_current_user(
    token: str = Depends(oauth2_scheme),
    db: Session = Depends(get_db),
):
    
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])

        user_id = payload.get("sub")
        
        if user_id is None:
            raise HTTPException(401, "Invalid token")

    
        user = db.query(models.User).filter(
            models.User.user_id == user_id
        ).first()

        if not user:
            raise HTTPException(401, "User not found")

        return user

    except JWTError:
        raise HTTPException(401, "Invalid token")