import json
from pathlib import Path

import timm
import torch
import torch.nn.functional as F
from PIL import Image
from torchvision import transforms

BASE_DIR = Path(__file__).resolve().parent
MODEL_PATH = BASE_DIR / "models" / "cls" / "date_type" / "best.pt"
LABEL_MAP_PATH = BASE_DIR / "models" / "cls" / "date_type" / "label_map.json"

IMAGENET_MEAN = [0.485, 0.456, 0.406]
IMAGENET_STD = [0.229, 0.224, 0.225]
IMG_SIZE = 240
MODEL_NAME = "efficientnet_b1"

device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

with open(LABEL_MAP_PATH, "r", encoding="utf-8") as f:
    date_label_map = json.load(f)

num_classes = len(date_label_map)

date_model = timm.create_model(
    MODEL_NAME,
    pretrained=False,
    num_classes=num_classes,
)
date_model.load_state_dict(torch.load(MODEL_PATH, map_location=device))
date_model.to(device)
date_model.eval()

date_transform = transforms.Compose([
    transforms.Resize((IMG_SIZE, IMG_SIZE)),
    transforms.ToTensor(),
    transforms.Normalize(IMAGENET_MEAN, IMAGENET_STD),
])


def classify_date(image: Image.Image) -> dict:
    image = image.convert("RGB")
    tensor = date_transform(image).unsqueeze(0).to(device)

    with torch.no_grad():
        logits = date_model(tensor)
        probs = F.softmax(logits, dim=1)
        pred_idx = int(torch.argmax(probs, dim=1).item())
        confidence = float(probs[0][pred_idx].item())

    label = date_label_map[str(pred_idx)]

    return {
        "label": label,
        "confidence": confidence,
    }