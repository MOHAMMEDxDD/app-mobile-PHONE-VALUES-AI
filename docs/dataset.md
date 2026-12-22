# Dataset
* File: `data-management/data/raw/used_device_data.csv` (supplied by the project owner, "Used Device Data" / ReCell-style dataset). 3 454 rows × 15 columns, 0 duplicates.
* Target: `normalized_used_price` (mean 4.36, range 1.54–6.62). Currency/normalisation undocumented → treated as a log-scale price index; `exp()` gives a price-like value (assumption).
* Features used (13): device_brand, os, 4g, 5g, screen_size (cm), rear_camera_mp, front_camera_mp, internal_memory (GB), ram (GB), battery (mAh), weight (g), release_year, days_used.
* Excluded: `normalized_new_price` (leakage-like proxy of the target, not user-provided).
* Cleaning: text standardisation; invalid values (RAM 0.02 GB ×35, storage 0.01 GB ×38 rows) set to NaN, never invented; remaining NaN (rear camera 179, RAM 39, storage 42, …) imputed **inside the sklearn pipeline** (median / most frequent) fitted on training data only; IQR outliers reported (`data-management/reports/data_quality_report.json`), not removed.
* Split: 80/20, `random_state=42` → `train.csv` (2 763) / `test.csv` (691). Test set never used for tuning or model selection.
* Limitations: not Moroccan, 2013-2020 devices, "Others" brand = 502 rows, no model names, no condition field, 4G/5G flags reflect the older market.
* Future Moroccan dataset: replace the raw CSV, edit `src/config.py` (FEATURES/TARGET, ranges), run the pipeline, set `MAD_PER_DATASET_UNIT=1` and `CALIBRATION_STATUS=verified`, and change the backend transform in `Predictor.to_mad` if the target is not log-scale.
