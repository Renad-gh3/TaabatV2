import json
from pathlib import Path

import torch
import torch.nn as nn
import torch.nn.functional as F
from PIL import Image
from torchvision import transforms
from torchvision.models import efficientnet_b0


BASE_DIR = Path(__file__).resolve().parent / "models" / "ripeness"
DEVICE = "cuda" if torch.cuda.is_available() else "cpu"
IMG_SIZE = 224


def load_label_map(path: Path):
    data = json.loads(path.read_text(encoding="utf-8"))
    return {int(k): v for k, v in data.items()}


def build_transform():
    # مهم: موديلات النضج عندك تدربت بدون Normalize
    return transforms.Compose([
        transforms.Resize((IMG_SIZE, IMG_SIZE)),
        transforms.ToTensor(),
    ])


def load_ripeness_model(model_path: Path, num_classes: int):
    model = efficientnet_b0(weights=None)
    in_features = model.classifier[1].in_features
    model.classifier[1] = nn.Linear(in_features, num_classes)

    state = torch.load(model_path, map_location=DEVICE)

    if isinstance(state, dict) and "state_dict" in state:
        state = state["state_dict"]

    model.load_state_dict(state)
    model.to(DEVICE)
    model.eval()

    return model


class RipenessClassifier:
    def __init__(self):
        self.transform = build_transform()

        self.apple_map = load_label_map(BASE_DIR / "apple" / "label_map.json")
        self.orange_map = load_label_map(BASE_DIR / "orange" / "label_map.json")
        self.medjool_map = load_label_map(BASE_DIR / "medjool" / "label_map.json")

        self.apple_model = load_ripeness_model(
            BASE_DIR / "apple" / "apple_ripeness_best.pth",
            len(self.apple_map)
        )

        self.orange_model = load_ripeness_model(
            BASE_DIR / "orange" / "orange_ripeness_best.pth",
            len(self.orange_map)
        )

        self.medjool_model = load_ripeness_model(
            BASE_DIR / "medjool" / "medjool_ripeness_best.pth",
            len(self.medjool_map)
        )

    def predict(self, image: Image.Image, fruit_type: str):
        fruit_type = fruit_type.lower().strip()

        if fruit_type == "apple":
            model = self.apple_model
            label_map = self.apple_map

        elif fruit_type == "orange":
            model = self.orange_model
            label_map = self.orange_map

        elif fruit_type == "medjool":
            model = self.medjool_model
            label_map = self.medjool_map

        else:
            return {
                "ripeness": None,
                "confidence": None
            }

        x = self.transform(image).unsqueeze(0).to(DEVICE)

        with torch.no_grad():
            logits = model(x)
            probs = F.softmax(logits, dim=1)[0]

        conf, idx = torch.max(probs, dim=0)

        return {
            "ripeness": label_map[int(idx.item())],
            "confidence": round(float(conf.item()), 3)
        }