"""Module 1 entry point: raw CSV -> cleaned CSV + train/test split + reports.

Usage:  python preprocessing.py
Imputation / scaling / encoding are NOT done here: they are fitted on the
training split only inside the ML module's sklearn Pipeline (no leakage).
"""
import json
import pandas as pd
from sklearn.model_selection import train_test_split
from src.config import *
from src import cleaning


def main():
    PROCESSED_DIR.mkdir(parents=True, exist_ok=True)
    REPORTS_DIR.mkdir(parents=True, exist_ok=True)
    raw = cleaning.load_raw(RAW_PATH)
    before = cleaning.inspect(raw)
    df, info = cleaning.clean(raw)
    after = cleaning.inspect(df)
    outliers = cleaning.outlier_report(df)

    cols = FEATURES + [TARGET]
    cleaned = df[cols]
    cleaned.to_csv(PROCESSED_DIR / "cleaned_dataset.csv", index=False)

    train, test = train_test_split(cleaned, test_size=TEST_SIZE, random_state=RANDOM_STATE)
    train.to_csv(PROCESSED_DIR / "train.csv", index=False)
    test.to_csv(PROCESSED_DIR / "test.csv", index=False)

    # Allowed values for the API / mobile form, derived from the TRAINING data only
    schema = {
        "brands": sorted(train["device_brand"].unique().tolist()),
        "os": sorted(train["os"].unique().tolist()),
        "ranges": {c: [float(train[c].min()), float(train[c].max())] for c in NUMERIC},
        "common_values": {
            "ram": sorted(train["ram"].dropna().unique().tolist()),
            "internal_memory": sorted(train["internal_memory"].dropna().unique().tolist()),
        },
    }
    (PROCESSED_DIR / "feature_schema.json").write_text(json.dumps(schema, indent=2))

    report = {
        "source_file": RAW_PATH.name,
        "before": before, "after": after, "cleaning": info,
        "outliers_reported_not_removed": outliers,
        "features_used": FEATURES, "target": TARGET,
        "excluded_from_features": EXCLUDED_FROM_FEATURES,
        "split": {"train_rows": len(train), "test_rows": len(test),
                  "test_size": TEST_SIZE, "random_state": RANDOM_STATE},
        "missing_after_cleaning(handled in ML pipeline by median/mode imputation)": after["missing"],
        "target_stats": cleaned[TARGET].describe().round(4).to_dict(),
    }
    (REPORTS_DIR / "data_quality_report.json").write_text(json.dumps(report, indent=2))
    print(json.dumps({k: report[k] for k in ("cleaning", "split")}, indent=2))
    print("Rows:", len(cleaned), "| Missing after cleaning:", {k: v for k, v in after["missing"].items() if v})


if __name__ == "__main__":
    main()
