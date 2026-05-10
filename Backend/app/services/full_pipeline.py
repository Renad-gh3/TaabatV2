from pathlib import Path
import json
import math
from typing import Optional

import cv2
import numpy as np
import torch
import torch.nn as nn
import torch.nn.functional as F
from torchvision import transforms
from torchvision.models import efficientnet_b0
from PIL import Image
import timm
from ultralytics import YOLO

from app.services.gdd_estimator import estimate_days_to_ripe
from app.ai.weather_provider import get_recent_weather_data


# =======================
# PATHS
# =======================

BASE_DIR = Path(__file__).resolve().parents[1] / "ai"

YOLO_MODEL = BASE_DIR / "models" / "yolo" / "best.pt"

FRUIT_WEIGHTS = BASE_DIR / "models" / "cls" / "fruit_type" / "best.pt"
FRUIT_LABEL_MAP = BASE_DIR / "models" / "cls" / "fruit_type" / "label_map.json"

DATE_WEIGHTS = BASE_DIR / "models" / "cls" / "date_type" / "best.pt"
DATE_LABEL_MAP = BASE_DIR / "models" / "cls" / "date_type" / "label_map.json"

APPLE_MODEL_PATH = BASE_DIR / "models" / "ripeness" / "apple" / "apple_ripeness_best.pth"
APPLE_LABEL_MAP_PATH = BASE_DIR / "models" / "ripeness" / "apple" / "label_map.json"

ORANGE_MODEL_PATH = BASE_DIR / "models" / "ripeness" / "orange" / "orange_ripeness_best.pth"
ORANGE_LABEL_MAP_PATH = BASE_DIR / "models" / "ripeness" / "orange" / "label_map.json"

MEDJOOL_MODEL_PATH = BASE_DIR / "models" / "ripeness" / "medjool" / "medjool_ripeness_best.pth"
MEDJOOL_LABEL_MAP_PATH = BASE_DIR / "models" / "ripeness" / "medjool" / "label_map.json"


# =======================
# SETTINGS
# =======================

IMG_SIZE = 240
RIPENESS_IMG_SIZE = 224

YOLO_CONF = 0.25
PADDING = 6

MIN_BOX_AREA_RATIO = 0.01
MAX_BOX_AREA_RATIO = 0.65
YOLO_CONF_MIN = 0.40

FRUIT_TH_DATE = 0.70
FRUIT_TH_OTHER = 0.72

UNKNOWN_TOP1_TH = 0.60
UNKNOWN_MARGIN = 0.10

TEX_MIN_VAR = 4
TEX_NORM_DIV = 80.0

APPLE_MIN_CONF_FOR_RIPENESS = 0.80
ORANGE_MIN_CONF_FOR_RIPENESS = 0.52

DEVICE = "cuda" if torch.cuda.is_available() else "cpu"


# =======================
# HELPERS
# =======================

def clamp(v, lo, hi):
    return max(lo, min(hi, v))


def normalize_label(label: str):
    return str(label).strip().lower().replace(" ", "").replace("-", "").replace("_", "")


def load_label_map(path: Path):
    data = json.loads(path.read_text(encoding="utf-8"))
    return {int(k): v for k, v in data.items()}


def build_cls_tf(img_size: int):
    return transforms.Compose([
        transforms.ToPILImage(),
        transforms.Resize((img_size, img_size)),
        transforms.ToTensor(),
        transforms.Normalize(
            [0.485, 0.456, 0.406],
            [0.229, 0.224, 0.225],
        ),
    ])


def build_ripeness_tf(img_size: int):
    return transforms.Compose([
        transforms.Resize((img_size, img_size)),
        transforms.ToTensor(),
    ])


def load_cls_model(model_name: str, weights: Path, num_classes: int, device: str):
    model = timm.create_model(model_name, pretrained=False, num_classes=num_classes)
    state = torch.load(weights, map_location=device)

    if isinstance(state, dict) and "state_dict" in state:
        state = state["state_dict"]

    model.load_state_dict(state)
    model.to(device).eval()
    return model


def load_ripeness_model(model_path: Path, num_classes: int, device: str):
    model = efficientnet_b0(weights=None)
    in_features = model.classifier[1].in_features
    model.classifier[1] = nn.Linear(in_features, num_classes)

    state = torch.load(model_path, map_location=device)

    if isinstance(state, dict) and "state_dict" in state:
        state = state["state_dict"]

    model.load_state_dict(state)
    model.to(device).eval()
    return model


def predict_probs(model, x):
    with torch.no_grad():
        logits = model(x)
        probs = F.softmax(logits, dim=1)[0]
    return probs


def top2_from_probs(prob, label_map):
    vals, idxs = torch.topk(prob, k=2)

    top1_conf = float(vals[0].item())
    top1_idx = int(idxs[0].item())

    top2_conf = float(vals[1].item())
    top2_idx = int(idxs[1].item())

    return (label_map[top1_idx], top1_conf), (label_map[top2_idx], top2_conf)


def top1_from_probs(prob, label_map):
    conf, idx = torch.max(prob, dim=0)
    return label_map[int(idx.item())], float(conf.item())


def lap_var(bgr_crop):
    gray = cv2.cvtColor(bgr_crop, cv2.COLOR_BGR2GRAY)
    return float(cv2.Laplacian(gray, cv2.CV_64F).var())


def calculate_avg_temp_from_weather(weather_data):
    if not weather_data:
        return None

    daily_avgs = []

    for day in weather_data:
        tmax = day.get("tmax")
        tmin = day.get("tmin")

        if tmax is None or tmin is None:
            continue

        daily_avgs.append((float(tmax) + float(tmin)) / 2)

    if not daily_avgs:
        return None

    return sum(daily_avgs) / len(daily_avgs)


def choose_best_box(boxes_xyxy, boxes_conf, img_bgr):
    h, w = img_bgr.shape[:2]

    best_score = -1.0
    best_i = None

    img_cx, img_cy = w / 2.0, h / 2.0
    diag = math.sqrt(img_cx ** 2 + img_cy ** 2) + 1e-9

    for i in range(len(boxes_conf)):
        x1, y1, x2, y2 = boxes_xyxy[i]

        bw = max(1, x2 - x1)
        bh = max(1, y2 - y1)
        area_ratio = (bw * bh) / (w * h + 1e-9)

        if area_ratio < MIN_BOX_AREA_RATIO or area_ratio > MAX_BOX_AREA_RATIO:
            continue

        x1c = clamp(x1, 0, w - 1)
        y1c = clamp(y1, 0, h - 1)
        x2c = clamp(x2, 0, w - 1)
        y2c = clamp(y2, 0, h - 1)

        crop = img_bgr[y1c:y2c, x1c:x2c]

        if crop.size == 0:
            continue

        tex = lap_var(crop)

        if tex < TEX_MIN_VAR:
            continue

        tex_norm = min(1.0, tex / TEX_NORM_DIV)
        conf = float(boxes_conf[i])

        cx = (x1 + x2) / 2.0
        cy = (y1 + y2) / 2.0

        dist = math.sqrt((cx - img_cx) ** 2 + (cy - img_cy) ** 2)
        dist_norm = dist / diag

        center_bonus = 1.0 - dist_norm
        bottom_bonus = y2 / (h + 1e-9)

        score = (
            0.40 * conf
            + 0.22 * area_ratio
            + 0.18 * tex_norm
            + 0.12 * center_bonus
            + 0.08 * bottom_bonus
        )

        if score > best_score:
            best_score = score
            best_i = i

    return best_i


def predict_ripeness_from_crop(crop_bgr, model, idx_to_class, transform, device):
    crop_rgb = cv2.cvtColor(crop_bgr, cv2.COLOR_BGR2RGB)
    pil_img = Image.fromarray(crop_rgb)

    x = transform(pil_img).unsqueeze(0).to(device)
    prob = predict_probs(model, x)

    return top1_from_probs(prob, idx_to_class)


def predict_top2_ripeness_from_crop(crop_bgr, model, idx_to_class, transform, device):
    crop_rgb = cv2.cvtColor(crop_bgr, cv2.COLOR_BGR2RGB)
    pil_img = Image.fromarray(crop_rgb)

    x = transform(pil_img).unsqueeze(0).to(device)
    prob = predict_probs(model, x)

    return top2_from_probs(prob, idx_to_class)


def classify_green_fruit_fix(crop_bgr, f1, f1c, f2, f2c):
    hsv = cv2.cvtColor(crop_bgr, cv2.COLOR_BGR2HSV)

    h_mean = float(hsv[:, :, 0].mean())
    s_mean = float(hsv[:, :, 1].mean())
    texture = lap_var(crop_bgr)

    f1_norm = normalize_label(f1)
    f2_norm = normalize_label(f2)

    is_green = (35 <= h_mean <= 85) and (s_mean >= 65)

    if f1_norm == "apple" and is_green:
        if texture >= 15 and f1c < 0.995:
            return "orange"

        if f2_norm == "orange" and f1c < 0.995:
            return "orange"

    return None


def classify_overripe_orange_fix(crop_bgr, final_label, final_conf, f1, f1c, f2, f2c):
    if normalize_label(final_label) != "date":
        return final_label, final_conf

    hsv = cv2.cvtColor(crop_bgr, cv2.COLOR_BGR2HSV)

    h_mean = float(hsv[:, :, 0].mean())
    s_mean = float(hsv[:, :, 1].mean())
    v_mean = float(hsv[:, :, 2].mean())

    is_orange_brown = (5 <= h_mean <= 25) and (s_mean >= 50) and (v_mean < 190)

    if is_orange_brown and f1c < 0.98:
        if normalize_label(f2) == "orange":
            return "orange", max(f2c, 0.76)

        return "orange", max(final_conf, 0.74)

    return final_label, final_conf


def should_try_date_path(f1, f1c, f2, f2c):
    f1n = normalize_label(f1)
    f2n = normalize_label(f2)

    if f1n == "date":
        return True

    if f1n == "apple" and f2n == "date" and (f1c - f2c) <= 0.20:
        return True

    if f2n == "date" and f2c >= 0.30 and (f1c - f2c) <= 0.15:
        return True

    return False


def fruit_shape_stats(crop_bgr):
    gray = cv2.cvtColor(crop_bgr, cv2.COLOR_BGR2GRAY)
    blur = cv2.GaussianBlur(gray, (5, 5), 0)

    _, th = cv2.threshold(
        blur,
        0,
        255,
        cv2.THRESH_BINARY + cv2.THRESH_OTSU,
    )

    cnts1, _ = cv2.findContours(th, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    cnts2, _ = cv2.findContours(255 - th, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)

    def best_contour(cnts):
        if not cnts:
            return None
        return max(cnts, key=cv2.contourArea)

    c1 = best_contour(cnts1)
    c2 = best_contour(cnts2)

    if c1 is not None and c2 is not None:
        c = c1 if cv2.contourArea(c1) >= cv2.contourArea(c2) else c2
    else:
        c = c1 if c1 is not None else c2

    if c is None:
        return 0.0, 0.0, 0.0

    area = cv2.contourArea(c)
    peri = cv2.arcLength(c, True)
    x, y, w, h = cv2.boundingRect(c)

    if peri <= 1e-6 or w <= 0 or h <= 0:
        return 0.0, 0.0, 0.0

    circularity = 4.0 * math.pi * area / (peri * peri + 1e-9)
    aspect_ratio = max(w, h) / (min(w, h) + 1e-9)
    fill_ratio = area / (w * h + 1e-9)

    return float(circularity), float(aspect_ratio), float(fill_ratio)


def classify_elongated_date_fix(crop_bgr, f1, f1c, f2, f2c):
    f1n = normalize_label(f1)
    f2n = normalize_label(f2)

    circularity, aspect_ratio, fill_ratio = fruit_shape_stats(crop_bgr)

    elongated_date_like = (
        aspect_ratio >= 1.45
        and circularity <= 0.78
        and fill_ratio >= 0.45
    )

    if f1n == "apple" and elongated_date_like:
        if f2n == "date":
            return "date"

        if f1c < 0.995:
            return "date"

    return None


def unknown_response(reason: str = "unknown"):
    return {
        "success": False,
        "fruit_type": "unknown",
        "date_type": None,
        "ripeness": None,
        "estimated_days_to_ripe": None,
        "confidence": {
            "detection": 0.0,
            "fruit_type": 0.0,
            "date_type": None,
            "ripeness": None,
        },
        "is_unknown": True,
        "weather_used": False,
        "message": reason,
        "nutrition": None,
    }


# =======================
# LOAD MODELS ONCE
# =======================

def validate_model_files():
    required = [
        YOLO_MODEL,
        FRUIT_WEIGHTS,
        FRUIT_LABEL_MAP,
        APPLE_MODEL_PATH,
        APPLE_LABEL_MAP_PATH,
        ORANGE_MODEL_PATH,
        ORANGE_LABEL_MAP_PATH,
        MEDJOOL_MODEL_PATH,
        MEDJOOL_LABEL_MAP_PATH,
    ]

    for path in required:
        if not path.exists():
            raise FileNotFoundError(f"Missing model file: {path}")


validate_model_files()

cls_tf = build_cls_tf(IMG_SIZE)
ripeness_tf = build_ripeness_tf(RIPENESS_IMG_SIZE)

det = YOLO(str(YOLO_MODEL))

fruit_map = load_label_map(FRUIT_LABEL_MAP)
fruit_model = load_cls_model(
    "efficientnet_b1",
    FRUIT_WEIGHTS,
    len(fruit_map),
    DEVICE,
)

date_model = None
date_map = None

if DATE_WEIGHTS.exists() and DATE_LABEL_MAP.exists():
    date_map = load_label_map(DATE_LABEL_MAP)
    date_model = load_cls_model(
        "efficientnet_b1",
        DATE_WEIGHTS,
        len(date_map),
        DEVICE,
    )

apple_map = load_label_map(APPLE_LABEL_MAP_PATH)
orange_map = load_label_map(ORANGE_LABEL_MAP_PATH)
medjool_map = load_label_map(MEDJOOL_LABEL_MAP_PATH)

apple_ripeness_model = load_ripeness_model(
    APPLE_MODEL_PATH,
    len(apple_map),
    DEVICE,
)

orange_ripeness_model = load_ripeness_model(
    ORANGE_MODEL_PATH,
    len(orange_map),
    DEVICE,
)

medjool_ripeness_model = load_ripeness_model(
    MEDJOOL_MODEL_PATH,
    len(medjool_map),
    DEVICE,
)


# =======================
# MAIN API FUNCTION
# =======================

def predict_image(
    image_bytes: bytes,
    latitude: Optional[float] = None,
    longitude: Optional[float] = None,
) -> dict:
    np_arr = np.frombuffer(image_bytes, np.uint8)
    img = cv2.imdecode(np_arr, cv2.IMREAD_COLOR)

    if img is None:
        return unknown_response("invalid_image")

    h, w = img.shape[:2]

    dt_label = None
    dt_conf = None
    ripeness_label = None
    ripeness_conf = None

    res = det.predict(source=img, conf=YOLO_CONF, verbose=False)[0]

    if res.boxes is None or len(res.boxes) == 0:
        return unknown_response("no_yolo_box")

    boxes_xyxy = res.boxes.xyxy.cpu().numpy().astype(int)
    boxes_conf = res.boxes.conf.cpu().numpy()

    best_i = choose_best_box(boxes_xyxy, boxes_conf, img)

    if best_i is None:
        best_i = int(boxes_conf.argmax())
        x1, y1, x2, y2 = boxes_xyxy[best_i]

        bw = max(1, x2 - x1)
        bh = max(1, y2 - y1)
        area_ratio = (bw * bh) / (w * h + 1e-9)

        if area_ratio > 0.80 or area_ratio < 0.003:
            return unknown_response("no_good_box")

    yolo_best_conf = float(boxes_conf[best_i])
    x1, y1, x2, y2 = boxes_xyxy[best_i]

    x1 = clamp(x1 - PADDING, 0, w - 1)
    y1 = clamp(y1 - PADDING, 0, h - 1)
    x2 = clamp(x2 + PADDING, 0, w - 1)
    y2 = clamp(y2 + PADDING, 0, h - 1)

    box_w = max(1, x2 - x1)
    box_h = max(1, y2 - y1)
    box_area_ratio = (box_w * box_h) / (w * h + 1e-9)

    yolo_conf_needed = YOLO_CONF_MIN

    if box_area_ratio < 0.08:
        yolo_conf_needed = min(yolo_conf_needed, 0.35)

    if yolo_best_conf < yolo_conf_needed or box_area_ratio < MIN_BOX_AREA_RATIO:
        return unknown_response("low_yolo_confidence")

    crop = img[y1:y2, x1:x2]

    if crop.size == 0:
        return unknown_response("bad_crop")

    crop_rgb = cv2.cvtColor(crop, cv2.COLOR_BGR2RGB)
    x = cls_tf(crop_rgb).unsqueeze(0).to(DEVICE)

    fruit_prob = predict_probs(fruit_model, x)
    (f1, f1c), (f2, f2c) = top2_from_probs(fruit_prob, fruit_map)

    margin = f1c - f2c
    fruit_uncertain = (f1c < UNKNOWN_TOP1_TH) or (margin < UNKNOWN_MARGIN)

    final_label = "unknown"
    final_conf = f1c

    try_date_path = should_try_date_path(f1, f1c, f2, f2c)

    if not fruit_uncertain:
        if normalize_label(f1) == "date":
            if f1c >= FRUIT_TH_DATE:
                final_label, final_conf = "date", f1c
        else:
            if f1c >= FRUIT_TH_OTHER:
                final_label, final_conf = f1, f1c

    if try_date_path and date_model is not None:
        final_label = "date"
        final_conf = max(final_conf, f2c if normalize_label(f2) == "date" else f1c)

    green_fix = classify_green_fruit_fix(crop, f1, f1c, f2, f2c)

    if green_fix is not None:
        final_label = green_fix
        final_conf = max(final_conf, 0.75)

    elongated_fix = classify_elongated_date_fix(crop, f1, f1c, f2, f2c)

    if elongated_fix is not None:
        final_label = elongated_fix
        final_conf = max(final_conf, 0.75)

    if final_label == "unknown":
        return unknown_response("unknown_fruit")

    if final_label == "date" and date_model is not None:
        dt_prob = predict_probs(date_model, x)
        (d1, d1c), (d2, d2c) = top2_from_probs(dt_prob, date_map)

        dt_label = d1
        dt_conf = float(d1c)

        allow_date_type = MIN_BOX_AREA_RATIO <= box_area_ratio <= MAX_BOX_AREA_RATIO
        d1n = normalize_label(d1)

        final_label = "date"
        final_conf = f1c

        if d1n == "otherdate":
            final_label = "date"
            final_conf = f1c

        elif d1n == "medjool":
            if d1c >= 0.995:
                final_label = "medjool"
                final_conf = d1c
            elif allow_date_type and d1c >= 0.95 and (d1c - d2c) >= 0.20:
                final_label = "medjool"
                final_conf = d1c
            else:
                final_label = "date"
                final_conf = f1c

        elif d1n == "sukkari":
            if allow_date_type and d1c >= 0.92 and (d1c - d2c) >= 0.10:
                final_label = "sukkari"
                final_conf = d1c
            else:
                final_label = "date"
                final_conf = f1c

        elif d1n == "aseel":
            if allow_date_type and d1c >= 0.80 and (d1c - d2c) >= 0.15:
                final_label = "aseel"
                final_conf = d1c
            else:
                final_label = "date"
                final_conf = f1c

    final_label, final_conf = classify_overripe_orange_fix(
        crop,
        final_label,
        final_conf,
        f1,
        f1c,
        f2,
        f2c,
    )

    final_norm = normalize_label(final_label)

    if final_norm == "apple":
        if final_conf < APPLE_MIN_CONF_FOR_RIPENESS:
            return unknown_response("low_apple_confidence")

        ripeness_label, ripeness_conf = predict_ripeness_from_crop(
            crop,
            apple_ripeness_model,
            apple_map,
            ripeness_tf,
            DEVICE,
        )

    elif final_norm == "orange":
        if final_conf < ORANGE_MIN_CONF_FOR_RIPENESS:
            return unknown_response("low_orange_confidence")

        ripeness_label, ripeness_conf = predict_ripeness_from_crop(
            crop,
            orange_ripeness_model,
            orange_map,
            ripeness_tf,
            DEVICE,
        )

        hsv_crop = cv2.cvtColor(crop, cv2.COLOR_BGR2HSV)
        h_mean = float(hsv_crop[:, :, 0].mean())
        s_mean = float(hsv_crop[:, :, 1].mean())

        if 35 <= h_mean <= 85 and s_mean >= 70:
            ripeness_label = "unripe"

    elif final_norm == "medjool":
        (r1, r1c), (r2, r2c) = predict_top2_ripeness_from_crop(
            crop,
            medjool_ripeness_model,
            medjool_map,
            ripeness_tf,
            DEVICE,
        )

        ripeness_label = r1
        ripeness_conf = r1c

    elif final_norm in ["aseel", "sukkari", "date"]:
        ripeness_label = None
        ripeness_conf = None

    else:
        return unknown_response("unsupported_fruit_type")

    weather_data = None
    avg_temp = None

    if ripeness_label and normalize_label(ripeness_label) == "unripe":
        weather_data = get_recent_weather_data(
            latitude=latitude,
            longitude=longitude,
            days=14,
        )
        avg_temp = calculate_avg_temp_from_weather(weather_data)

    estimated_days = estimate_days_to_ripe(
        fruit_type=final_norm,
        ripeness=ripeness_label,
        avg_temp=avg_temp,
        humidity=None,
    )

    weather_used = avg_temp is not None

    if final_norm in ["medjool", "sukkari", "aseel"]:
        fruit_type = "date"
        date_type = final_label
    elif final_norm == "date":
        fruit_type = "date"
        date_type = dt_label
    else:
        fruit_type = final_label
        date_type = None

    return {
        "success": True,
        "fruit_type": fruit_type,
        "date_type": date_type,
        "ripeness": ripeness_label,
        "estimated_days_to_ripe": estimated_days,
        "confidence": {
            "detection": round(float(yolo_best_conf), 3),
            "fruit_type": round(float(final_conf), 3),
            "date_type": round(float(dt_conf), 3) if dt_conf is not None else None,
            "ripeness": round(float(ripeness_conf), 3) if ripeness_conf is not None else None,
        },
        "is_unknown": False,
        "weather_used": weather_used,
        "message": "Prediction completed successfully",
        "nutrition": None,
    }