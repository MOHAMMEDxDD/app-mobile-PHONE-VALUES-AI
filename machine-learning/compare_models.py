"""Build comparison table (markdown) + charts from reports/model_comparison.json."""
import json
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
from src.common import *

def main():
    data = json.loads((REPORTS_DIR / "model_comparison.json").read_text())
    res, sel = data["results"], data["selected_model"]
    lines = ["| Algorithm | CV MAE | Test MAE | Test RMSE | Test R² | Train R² |", "|---|---|---|---|---|---|"]
    for a in ALGOS:
        r = res[a]
        star = " ⭐" if a == sel else ""
        lines.append(f"| {a}{star} | {r['cv']['MAE']:.4f} | {r['test']['MAE']:.4f} | {r['test']['RMSE']:.4f} | {r['test']['R2']:.4f} | {r['train']['R2']:.4f} |")
    (REPORTS_DIR / "comparison_table.md").write_text("\n".join(lines) + f"\n\nSelected model: **{sel}**\n")
    print("\n".join(lines))
    VIZ_DIR.mkdir(exist_ok=True)
    fig, ax = plt.subplots(1, 3, figsize=(14, 4))
    for i, (m, t) in enumerate([("MAE", "MAE (lower=better)"), ("RMSE", "RMSE (lower=better)"), ("R2", "R² (higher=better)")]):
        vals = [res[a]["test"][m] for a in ALGOS]
        ax[i].bar(range(4), vals, color=["#2563EB" if a == sel else "#94A3B8" for a in ALGOS])
        ax[i].set_xticks(range(4)); ax[i].set_xticklabels(["Linear", "KNN", "Tree", "Forest"]); ax[i].set_title(t)
    plt.tight_layout(); plt.savefig(VIZ_DIR / "model_comparison.png", dpi=130); plt.close()

if __name__ == "__main__":
    main()
