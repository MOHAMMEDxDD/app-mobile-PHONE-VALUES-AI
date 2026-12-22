import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))
import numpy as np, pandas as pd
from src import cleaning
from src.config import *


def _df():
    return pd.DataFrame({
        "device_brand": [" Samsung", "Samsung", "Apple"], "os": ["android", "android", "iOS"],
        "4g": ["Yes", "Yes", "no"], "5g": ["no", "no", "no"], "screen_size": [12.7, 12.7, 13.0],
        "rear_camera_mp": [8, 8, np.nan], "front_camera_mp": [5, 5, 7], "internal_memory": [64, 64, 0.01],
        "ram": [4, 4, 0.02], "battery": [3000, 3000, 2000], "weight": [150, 150, 140],
        "release_year": [2019, 2019, 2018], "days_used": [100, 100, 300],
        "normalized_used_price": [4.0, 4.0, 3.0], "normalized_new_price": [5, 5, 4]})


def test_raw_loads():
    assert len(cleaning.load_raw(RAW_PATH)) > 3000


def test_cleaning_rules():
    out, info = cleaning.clean(_df())
    assert info["duplicates_removed"] == 1
    assert out.loc[0, "os"] == "Android" and out.loc[0, "device_brand"] == "Samsung"
    assert out["internal_memory"].isna().sum() == 1  # 0.01 GB invalid -> NaN
    assert info["invalid_values_set_to_nan"]["ram"] == 1


def test_no_leakage_columns():
    assert TARGET not in FEATURES and "normalized_new_price" not in FEATURES


def test_processed_files():
    tr = pd.read_csv(PROCESSED_DIR / "train.csv"); te = pd.read_csv(PROCESSED_DIR / "test.csv")
    assert not set(tr.index) & set() and len(tr) + len(te) == 3454
    assert list(tr.columns) == FEATURES + [TARGET]
