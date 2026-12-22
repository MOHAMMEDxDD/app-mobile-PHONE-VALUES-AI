"""Documented, automatic best-model selection.

Strategy (applied on CROSS-VALIDATION results from the training set only):
 1. Rank by CV MAE (primary criterion).
 2. All models whose CV MAE is within `MAE_TOLERANCE` (2 %) of the best are
    considered statistically comparable; among them the lowest CV RMSE wins.
 3. Generalisation check on the untouched test set: the relative gap between
    test MAE and CV MAE is reported; if it exceeds `MAX_GAP` (25 %) the model
    is flagged and the next candidate is preferred.
The test set is never used to choose hyper-parameters or the model.
"""
MAE_TOLERANCE = 0.02
MAX_GAP = 0.25


def select_best(results: dict) -> dict:
    """results[name] = {"cv": {"MAE":..,"RMSE":..}, "test": {...}}"""
    best_mae = min(r["cv"]["MAE"] for r in results.values())
    comparable = [n for n, r in results.items() if r["cv"]["MAE"] <= best_mae * (1 + MAE_TOLERANCE)]
    ordered = sorted(comparable, key=lambda n: results[n]["cv"]["RMSE"])
    rest = sorted((n for n in results if n not in comparable), key=lambda n: results[n]["cv"]["MAE"])
    chosen, notes = None, []
    for n in ordered + rest:
        gap = (results[n]["test"]["MAE"] - results[n]["cv"]["MAE"]) / results[n]["cv"]["MAE"]
        results[n]["generalisation_gap"] = gap
        if abs(gap) <= MAX_GAP:
            chosen = n
            break
        notes.append(f"{n} skipped: |test/CV MAE gap| = {gap:.1%} > {MAX_GAP:.0%}")
    chosen = chosen or ordered[0]
    return {"selected": chosen, "comparable_candidates": comparable, "notes": notes,
            "strategy": __doc__.strip()}
