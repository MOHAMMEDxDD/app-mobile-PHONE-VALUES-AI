"""Interpretability + diagnostics for the selected model: permutation importance,
tree feature importance, actual-vs-predicted, residual plots."""
import joblib, numpy as np
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
from sklearn.inspection import permutation_importance
from src.common import *

def main():
    X_te, y_te = load_xy(TEST_CSV)
    meta = json.loads((MODELS_DIR / "model_metadata.json").read_text())
    VIZ_DIR.mkdir(exist_ok=True)
    out = {"note": "Importance describes what the model relies on, NOT causal effects.", "models": {}}
    for a in ALGOS:
        pipe = joblib.load(MODELS_DIR / f"{SLUG[a]}.joblib")
        pi = permutation_importance(pipe, X_te, y_te, n_repeats=5, random_state=RANDOM_STATE,
                                    scoring="neg_mean_absolute_error", n_jobs=-1)
        perm = sorted(({"feature": f, "importance": float(m), "std": float(s)}
                       for f, m, s in zip(FEATURES, pi.importances_mean, pi.importances_std)),
                      key=lambda d: -d["importance"])
        entry = {"permutation_importance_mae_increase": perm}
        model = pipe.named_steps["model"]
        if hasattr(model, "feature_importances_"):
            names = pipe.named_steps["prep"].get_feature_names_out()
            entry["impurity_importance_transformed_features"] = sorted(
                ({"feature": n, "importance": float(v)} for n, v in zip(names, model.feature_importances_)),
                key=lambda d: -d["importance"])[:15]
        out["models"][a] = entry
    save_json(out, REPORTS_DIR / "feature_importance.json")

    best = joblib.load(MODELS_DIR / "best_model.joblib"); pred = best.predict(X_te); res = y_te - pred
    fig, ax = plt.subplots(1, 3, figsize=(15, 4.2))
    ax[0].scatter(y_te, pred, s=8, alpha=.5); lo, hi = y_te.min(), y_te.max(); ax[0].plot([lo, hi], [lo, hi], "r--")
    ax[0].set(title=f"Actual vs predicted ({meta['selected_model']})", xlabel="actual", ylabel="predicted")
    ax[1].scatter(pred, res, s=8, alpha=.5); ax[1].axhline(0, color="r"); ax[1].set(title="Residuals vs predicted", xlabel="predicted", ylabel="residual")
    ax[2].hist(res, bins=30); ax[2].set(title="Residual distribution")
    plt.tight_layout(); plt.savefig(VIZ_DIR / "actual_vs_predicted_residuals.png", dpi=130); plt.close()
    top = out["models"][meta["selected_model"]]["permutation_importance_mae_increase"][:10][::-1]
    plt.figure(figsize=(7, 4.5)); plt.barh([t["feature"] for t in top], [t["importance"] for t in top])
    plt.title("Permutation importance (MAE increase)"); plt.tight_layout(); plt.savefig(VIZ_DIR / "feature_importance.png", dpi=130); plt.close()
    print("Top features:", [t["feature"] for t in top[::-1][:5]])

if __name__ == "__main__":
    main()
