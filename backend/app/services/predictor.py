import json
import math
from pathlib import Path
import joblib
import pandas as pd
from app.core import config as cfg

DAYS_PER_MONTH = 30.4375


class ModelNotAvailable(RuntimeError):
    pass


class UnknownCategory(ValueError):
    pass


class Predictor:
    def __init__(self, model_dir: Path = None, report_dir: Path = None, schema_path: Path = None):
        self.model_dir = Path(model_dir or cfg.MODEL_DIR)
        self.report_dir = Path(report_dir or cfg.REPORT_DIR)
        self.schema_path = Path(schema_path or cfg.SCHEMA_PATH)
        self.model = None
        self.meta = {}
        self.schema = {}
        self.error = None
        self.load()

    def load(self):
        try:
            self.model = joblib.load(self.model_dir / "best_model.joblib")
            self.meta = json.loads((self.model_dir / "model_metadata.json").read_text())
            self.schema = json.loads(self.schema_path.read_text())
            missing = set(self.meta["features"]) - set(self._expected_columns())
            if missing:
                raise ValueError(f"feature mismatch: {missing}")
            self.error = None
        except Exception as e:  # noqa: BLE001
            self.model, self.error = None, f"{type(e).__name__}: {e}"

    def _expected_columns(self):
        return self.meta.get("features", [])

    @property
    def available(self) -> bool:
        return self.model is not None

    def _require(self):
        if not self.available:
            raise ModelNotAvailable(self.error or "model not loaded")

    def _match(self, value: str, options: list[str], field: str) -> str:
        for o in options:
            if o.lower() == value.lower():
                return o
        raise UnknownCategory(f"Unknown {field} '{value}'. Allowed: {options}")

    def to_frame(self, p) -> pd.DataFrame:
        row = {
            "device_brand": self._match(p.brand, self.schema["brands"], "brand"),
            "os": self._match(p.os, self.schema["os"], "os"),
            "4g": "yes" if p.has_4g else "no", "5g": "yes" if p.has_5g else "no",
            "screen_size": p.screen_size, "rear_camera_mp": p.rear_camera_mp,
            "front_camera_mp": p.front_camera_mp, "internal_memory": p.internal_memory,
            "ram": p.ram, "battery": p.battery, "weight": p.weight,
            "release_year": p.release_year, "days_used": round(p.usage_months * DAYS_PER_MONTH),
        }
        return pd.DataFrame([row])[self.meta["features"]]

    def to_mad(self, index: float) -> float:
        return math.exp(index) * cfg.MAD_PER_DATASET_UNIT

    def top_factors(self, k=5):
        try:
            imp = json.loads((self.report_dir / "feature_importance.json").read_text())
            sel = self.meta["selected_model"]
            return [{"feature": d["feature"], "importance": d["importance"]}
                    for d in imp["models"][sel]["permutation_importance_mae_increase"][:k]]
        except Exception:  # noqa: BLE001
            return []

    def predict(self, p) -> dict:
        self._require()
        idx = float(self.model.predict(self.to_frame(p))[0])
        hw = self.meta["interval"]["half_width_log_units"]
        return {
            "predicted_price": round(self.to_mad(idx), 2), "currency": cfg.CURRENCY,
            "selected_model": self.meta["selected_model"], "price_index": round(idx, 4),
            "range_low": round(self.to_mad(idx - hw), 2), "range_high": round(self.to_mad(idx + hw), 2),
            "range_confidence": 1 - self.meta["interval"]["alpha"],
            "range_method": self.meta["interval"]["method"],
            "calibration": {
                "mad_per_dataset_unit": cfg.MAD_PER_DATASET_UNIT, "status": cfg.CALIBRATION_STATUS,
                "note": "Dataset currency is undocumented; MAD conversion uses a configurable factor and is indicative only.",
            },
            "top_factors": self.top_factors(),
            "input_echo": {k: v for k, v in p.model_dump().items() if k != "asking_price"},
        }

    @staticmethod
    def classify(diff_pct: float) -> str:
        t = cfg.THRESHOLDS
        if diff_pct < t["low_below_pct"]:
            return "low"
        if diff_pct <= t["fair_up_to_pct"]:
            return "fair"
        if diff_pct <= t["slightly_high_up_to_pct"]:
            return "slightly_high"
        return "high"

    def evaluate(self, p) -> dict:
        out = self.predict(p)
        diff = p.asking_price - out["predicted_price"]
        pct = diff / out["predicted_price"] * 100
        out.update(asking_price=p.asking_price, difference=round(diff, 2), difference_pct=round(pct, 2),
                   price_status=self.classify(pct), thresholds=cfg.THRESHOLDS)
        return out
