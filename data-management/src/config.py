"""Shared configuration for the Data Management module."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RAW_PATH = ROOT / "data" / "raw" / "used_device_data.csv"
PROCESSED_DIR = ROOT / "data" / "processed"
REPORTS_DIR = ROOT / "reports"

TARGET = "normalized_used_price"
# Excluded on purpose: the new price is expressed in the same undisclosed
# normalised unit as the target and a normal user cannot provide it.
# It is also strongly correlated with the target (r~0.83) -> kept out of X.
EXCLUDED_FROM_FEATURES = ["normalized_new_price"]

CATEGORICAL = ["device_brand", "os", "4g", "5g"]
NUMERIC = [
    "screen_size", "rear_camera_mp", "front_camera_mp", "internal_memory",
    "ram", "battery", "weight", "release_year", "days_used",
]
FEATURES = CATEGORICAL + NUMERIC

# Plausibility ranges used for invalid-value detection (documented in docs/dataset.md)
VALID_RANGES = {
    "screen_size": (3.0, 40.0),     # cm (diagonal)
    "rear_camera_mp": (0.0, 200.0),
    "front_camera_mp": (0.0, 100.0),
    "internal_memory": (0.5, 2048.0),  # GB (0.01 GB entries are data errors)
    "ram": (0.1, 32.0),             # GB (0.02 GB entries are data errors)
    "battery": (300, 20000),        # mAh
    "weight": (30, 1500),           # g
    "release_year": (2005, 2030),
    "days_used": (0, 3650),
}
RANDOM_STATE = 42
TEST_SIZE = 0.2
