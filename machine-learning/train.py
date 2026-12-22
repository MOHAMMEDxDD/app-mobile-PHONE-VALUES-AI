"""Train + tune the four regressors, evaluate on the held-out test set,
select the best model and save every artifact.   Usage: python train.py"""
import time, datetime as dt
import joblib, numpy as np, sklearn
from sklearn.ensemble import RandomForestRegressor
from sklearn.linear_model import LinearRegression
from sklearn.model_selection import GridSearchCV, KFold, cross_val_predict
from sklearn.neighbors import KNeighborsRegressor
from sklearn.pipeline import Pipeline
from sklearn.tree import DecisionTreeRegressor
from preprocessing import build_preprocessor
from model_selection import select_best
from src.common import *

CV = KFold(n_splits=5, shuffle=True, random_state=RANDOM_STATE)

SPECS = {
    "Linear Regression": (LinearRegression(), {}, True),
    "KNN Regressor": (KNeighborsRegressor(), {
        "model__n_neighbors": [3, 5, 7, 9, 11, 15], "model__weights": ["uniform", "distance"],
        "model__p": [1, 2]}, True),
    "Decision Tree Regressor": (DecisionTreeRegressor(random_state=RANDOM_STATE), {
        "model__max_depth": [4, 6, 8, 12, None], "model__min_samples_split": [2, 10, 20],
        "model__min_samples_leaf": [1, 5, 10]}, True),
    "Random Forest Regressor": (RandomForestRegressor(random_state=RANDOM_STATE, n_jobs=-1), {
        "model__n_estimators": [150], "model__max_depth": [15, None],
        "model__min_samples_leaf": [1, 3], "model__max_features": ["sqrt", 0.5]}, True),
}


def main():
    X_tr, y_tr = load_xy(TRAIN_CSV); X_te, y_te = load_xy(TEST_CSV)
    MODELS_DIR.mkdir(exist_ok=True)
    results, fitted, configs = {}, {}, {}
    for name, (est, grid, scale) in SPECS.items():
        t0 = time.time()
        pipe = Pipeline([("prep", build_preprocessor(scale)), ("model", est)])
        if grid:
            gs = GridSearchCV(pipe, grid, cv=CV, scoring="neg_mean_absolute_error", n_jobs=-1).fit(X_tr, y_tr)
            best, params = gs.best_estimator_, {k: (v if v is None or isinstance(v, (str, int, float)) else str(v)) for k, v in gs.best_params_.items()}
        else:
            best, params = pipe.fit(X_tr, y_tr), {}
        oof = cross_val_predict(best, X_tr, y_tr, cv=CV)  # out-of-fold predictions (train only)
        cv_m = metrics(y_tr, oof)
        test_m = metrics(y_te, best.predict(X_te))
        train_m = metrics(y_tr, best.predict(X_tr))
        results[name] = {"cv": cv_m, "test": test_m, "train": train_m, "best_params": params,
                         "fit_seconds": round(time.time() - t0, 1)}
        fitted[name], configs[name] = best, params
        joblib.dump(best, MODELS_DIR / f"{SLUG[name]}.joblib")
        print(f"{name:26s} CV MAE={cv_m['MAE']:.4f} | TEST MAE={test_m['MAE']:.4f} RMSE={test_m['RMSE']:.4f} R2={test_m['R2']:.4f} {params}")

    sel = select_best(results)
    best_name = sel["selected"]
    best = fitted[best_name]
    joblib.dump(best, MODELS_DIR / "best_model.joblib")

    # Split-conformal style uncertainty: 90 % quantile of |out-of-fold residuals| (train only)
    oof = cross_val_predict(best, X_tr, y_tr, cv=CV)
    alpha = 0.10
    n = len(y_tr)
    q = float(np.quantile(np.abs(y_tr - oof), min(1, np.ceil((n + 1) * (1 - alpha)) / n)))
    te_pred = best.predict(X_te)
    coverage = float((np.abs(y_te - te_pred) <= q).mean())

    meta = {
        "trained_at": dt.datetime.now().isoformat(timespec="seconds"),
        "selected_model": best_name, "selection": sel,
        "sklearn_version": sklearn.__version__, "random_state": RANDOM_STATE,
        "features": FEATURES, "categorical": CATEGORICAL, "numeric": NUMERIC, "target": TARGET,
        "target_description": "normalized_used_price: log-scale price index of the dataset (currency/normalisation undisclosed by the source)",
        "train_rows": int(len(X_tr)), "test_rows": int(len(X_te)),
        "interval": {"method": "5-fold out-of-fold absolute-residual quantile (split-conformal style)",
                     "alpha": alpha, "half_width_log_units": q, "empirical_test_coverage": coverage},
        "cv_folds": 5,
    }
    save_json(meta, MODELS_DIR / "model_metadata.json")
    save_json({"results": results, "selected_model": best_name}, REPORTS_DIR / "model_comparison.json")
    save_json({"search_space": {k: v[1] for k, v in SPECS.items()}, "best_params": configs}, REPORTS_DIR / "training_config.json")
    print("\nSELECTED:", best_name, "| interval half-width (log):", round(q, 4), "| test coverage:", round(coverage, 3))


if __name__ == "__main__":
    main()
