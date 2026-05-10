from pathlib import Path
from PIL import Image
from ultralytics import YOLO

MODEL_PATH = Path(__file__).resolve().parent / "models" / "yolo" / "best.pt"

yolo_model = YOLO(str(MODEL_PATH))


def detect_and_crop(image: Image.Image) -> dict:
    results = yolo_model(image)

    if not results or len(results[0].boxes) == 0:
        raise ValueError("No fruit detected in the image.")

    boxes = results[0].boxes
    best_idx = int(boxes.conf.argmax().item())

    conf = float(boxes.conf[best_idx].item())
    xyxy = boxes.xyxy[best_idx].tolist()

    x1, y1, x2, y2 = map(int, xyxy)
    cropped = image.crop((x1, y1, x2, y2))

    return {
        "detected_object": "fruit",
        "yolo_confidence": conf,
        "bbox": [x1, y1, x2, y2],
        "cropped_image": cropped,
    }