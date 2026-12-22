import sys, pathlib, json
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))
import joblib, pytest
from src.common import *
from model_selection import select_best


def test_four_models_saved_and_reported():
    rep = json.loads((REPORTS_DIR / "model_comparison.json").read_text())["results"]
    assert set(rep) == set(ALGOS)
    for a in ALGOS:
        assert (MODELS_DIR / f"{SLUG[a]}.joblib").exists()
        assert set(rep[a]["test"]) == {"MAE", "RMSE", "R2"}


def test_types_are_regressors():
    from sklearn.linear_model import LinearRegression
    from sklearn.neighbors import KNeighborsRegressor
    from sklearn.tree import DecisionTreeRegressor
    from sklearn.ensemble import RandomForestRegressor
    exp = dict(zip(ALGOS, [LinearRegression, KNeighborsRegressor, DecisionTreeRegressor, RandomForestRegressor]))
    for a in ALGOS:
        assert isinstance(joblib.load(MODELS_DIR / f"{SLUG[a]}.joblib").named_steps["model"], exp[a])


def test_metrics_correct():
    import numpy as np
    from sklearn.metrics import mean_absolute_error, mean_squared_error, r2_score
    y, p = np.array([1., 2, 3, 4]), np.array([1.5, 2, 2, 5])
    m = metrics(y, p)
    assert m["MAE"] == pytest.approx(mean_absolute_error(y, p))
    assert m["RMSE"] == pytest.approx(mean_squared_error(y, p) ** .5)
    assert m["R2"] == pytest.approx(r2_score(y, p))


def test_selection_logic():
    r = {"A": {"cv": {"MAE": .30, "RMSE": .5}, "test": {"MAE": .31}},
         "B": {"cv": {"MAE": .20, "RMSE": .3}, "test": {"MAE": .21}},
         "C": {"cv": {"MAE": .201, "RMSE": .25}, "test": {"MAE": .2}}}
    assert select_best(r)["selected"] == "C"  # within 2% of best MAE, lower RMSE


def test_saved_model_predicts_unseen():
    X, y = load_xy(TEST_CSV)
    p = joblib.load(MODELS_DIR / "best_model.joblib").predict(X.head(5))
    assert len(p) == 5 and all(1 < v < 8 for v in p)
