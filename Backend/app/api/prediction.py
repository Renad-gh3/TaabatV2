from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile
from sqlalchemy.orm import Session

from app.database import get_db
from app.schemas.prediction_schema import PredictionResponse
from app.services.full_pipeline import predict_image as run_full_pipeline
from app.services.nutrition_service import get_nutrition_by_label

router = APIRouter(prefix="/predict", tags=["Prediction"])


@router.post("/", response_model=PredictionResponse)
async def predict_image(
    file: UploadFile = File(...),
    latitude: float | None = Form(None),
    longitude: float | None = Form(None),
    db: Session = Depends(get_db),
):
    try:
        contents = await file.read()

        result = run_full_pipeline(
            image_bytes=contents,
            latitude=latitude,
            longitude=longitude,
        )

        if result["fruit_type"] == "unknown":
            nutrition = None
        else:
            nutrition_label = result["fruit_type"]

            # لو الناتج تمر، نستخدم نوع التمر بدل كلمة date
            # مثال: medjool / sukkari / aseel / other_date
            if result["fruit_type"] == "date" and result.get("date_type"):
                nutrition_label = result["date_type"]

            nutrition = get_nutrition_by_label(
                db=db,
                label=nutrition_label,
                ripeness=result.get("ripeness"),
            )

        result["nutrition"] = nutrition

        return result

    except Exception as e:
        import traceback
        traceback.print_exc()
        raise HTTPException(status_code=400, detail=str(e))