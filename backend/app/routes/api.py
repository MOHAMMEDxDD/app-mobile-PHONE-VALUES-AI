import json
from fastapi import APIRouter, HTTPException, Request
from app.core import config as cfg
from app.schemas.phone import EvaluatePriceInput, EvaluationOut, PhoneInput, PredictionOut
from app.services.predictor import ModelNotAvailable, UnknownCategory

router = APIRouter()


def _pred(request: Request):
    return request.app.state.predictor


def _guard(fn, *a):
    try:
        return fn(*a)
    except ModelNotAvailable as e:
        raise HTTPException(503, f"Model not available: {e}")
    except UnknownCategory as e:
        raise HTTPException(422, str(e))


@router.get("/")
def root():
    return {"name": cfg.APP_NAME, "version": cfg.APP_VERSION, "docs": "/docs", "currency": cfg.CURRENCY,
            "endpoints": ["/health", "/models", "/schema", "/predict", "/evaluate-price"]}


@router.get("/health")
def health(request: Request):
    p = _pred(request)
    return {"status": "ok" if p.available else "degraded", "model_loaded": p.available,
            "selected_model": p.meta.get("selected_model"), "error": p.error}


@router.get("/schema")
def schema(request: Request):
    p = _pred(request)
    if not p.available:
        raise HTTPException(503, f"Model not available: {p.error}")
    return {**p.schema, "features": p.meta["features"], "thresholds": cfg.THRESHOLDS,
            "calibration": {"mad_per_dataset_unit": cfg.MAD_PER_DATASET_UNIT, "status": cfg.CALIBRATION_STATUS}}


@router.get("/models")
def models(request: Request):
    p = _pred(request)
    if not p.available:
        raise HTTPException(503, f"Model not available: {p.error}")
    comp = json.loads((p.report_dir / "model_comparison.json").read_text())
    try:
        imp = json.loads((p.report_dir / "feature_importance.json").read_text())["models"]
    except Exception:  # noqa: BLE001
        imp = {}
    return {"selected_model": p.meta["selected_model"], "selection_strategy": p.meta["selection"]["strategy"],
            "models": [{"name": n, "metrics": r["test"], "cv_mae": r["cv"]["MAE"], "train_r2": r["train"]["R2"],
                        "best_params": r["best_params"],
                        "permutation_importance": imp.get(n, {}).get("permutation_importance_mae_increase", [])[:8]}
                       for n, r in comp["results"].items()],
            "metadata": {k: p.meta[k] for k in ("trained_at", "train_rows", "test_rows", "target", "target_description", "interval", "sklearn_version")},
            "metrics_note": "MAE/RMSE are in dataset price-index (log) units; R2 is unit-free."}


@router.post("/predict", response_model=PredictionOut)
def predict(body: PhoneInput, request: Request):
    return _guard(_pred(request).predict, body)


@router.post("/evaluate-price", response_model=EvaluationOut)
def evaluate_price(body: EvaluatePriceInput, request: Request):
    return _guard(_pred(request).evaluate, body)
