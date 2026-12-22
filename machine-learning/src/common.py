import json, sys
from pathlib import Path
import numpy as np, pandas as pd

ROOT = Path(__file__).resolve().parents[1]
DM = ROOT.parent / "data-management"
import importlib.util  # data-management config loaded by path (both modules have a `src` package)
_spec = importlib.util.spec_from_file_location("dm_config", DM / "src" / "config.py")
_cfg = importlib.util.module_from_spec(_spec); _spec.loader.exec_module(_cfg)
FEATURES, TARGET, CATEGORICAL, NUMERIC, RANDOM_STATE = _cfg.FEATURES, _cfg.TARGET, _cfg.CATEGORICAL, _cfg.NUMERIC, _cfg.RANDOM_STATE

MODELS_DIR, REPORTS_DIR, VIZ_DIR = ROOT / "models", ROOT / "reports", ROOT / "visualizations"
TRAIN_CSV, TEST_CSV = DM / "data/processed/train.csv", DM / "data/processed/test.csv"
ALGOS = ["Linear Regression", "KNN Regressor", "Decision Tree Regressor", "Random Forest Regressor"]
SLUG = {a: a.lower().replace(" ", "_") for a in ALGOS}


def load_xy(path):
    df = pd.read_csv(path)
    return df[FEATURES], df[TARGET]


def metrics(y_true, y_pred):
    err = np.asarray(y_true) - np.asarray(y_pred)
    ss_res, ss_tot = (err ** 2).sum(), ((y_true - np.mean(y_true)) ** 2).sum()
    return {"MAE": float(np.abs(err).mean()), "RMSE": float(np.sqrt((err ** 2).mean())), "R2": float(1 - ss_res / ss_tot)}


def save_json(obj, path):
    Path(path).parent.mkdir(parents=True, exist_ok=True)
    Path(path).write_text(json.dumps(obj, indent=2, ensure_ascii=False))
