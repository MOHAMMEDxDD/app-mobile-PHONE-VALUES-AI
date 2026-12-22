"""Central, configurable settings (override with environment variables)."""
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
MODEL_DIR = Path(os.getenv("MODEL_DIR", ROOT / "machine-learning" / "models"))
REPORT_DIR = Path(os.getenv("REPORT_DIR", ROOT / "machine-learning" / "reports"))
SCHEMA_PATH = Path(os.getenv("SCHEMA_PATH", ROOT / "data-management" / "data" / "processed" / "feature_schema.json"))

APP_NAME = "PhoneValue AI"
APP_VERSION = "1.0.0"
CURRENCY = "MAD"

# ---- Currency calibration -------------------------------------------------
# The training target (normalized_used_price) is a normalised price index whose
# currency is NOT documented by the dataset source. The model output is first
# mapped back to a price-like unit with exp() (assumption: log-scale index) and
# then multiplied by MAD_PER_DATASET_UNIT. This factor is an ASSUMPTION until a
# real Moroccan dataset is integrated -> every API answer exposes it under
# "calibration" and the app shows it to the user. Change it without retraining.
MAD_PER_DATASET_UNIT = float(os.getenv("MAD_PER_DATASET_UNIT", "10.0"))
CALIBRATION_STATUS = os.getenv("CALIBRATION_STATUS", "assumed")  # set to "verified" once a Moroccan dataset is used

# ---- Price comparison thresholds (percent difference asking vs predicted) --
THRESHOLDS = {
    "low_below_pct": float(os.getenv("TH_LOW", "-15")),          # asking < -15 %  -> low
    "fair_up_to_pct": float(os.getenv("TH_FAIR", "15")),          # -15..+15 %      -> fair
    "slightly_high_up_to_pct": float(os.getenv("TH_SLIGHT", "30")),  # +15..+30 %   -> slightly_high
}                                                                  # above           -> high
