# PhoneValue AI — Smart Used Smartphone Price Estimator

Four modules: **1. Data Management** (Pandas/NumPy) · **2. Machine Learning** (Scikit-learn, 4 regressors) ·
**3. Prediction API** (FastAPI) · **4. Flutter app** (Android, FR / AR / EN, light & dark).

## ⚠️ Important limitations (read first)
* The dataset (`Used Device Data`, 3 454 devices released **2013-2020**) is **not Moroccan**. Its target
  `normalized_used_price` is a *normalised price index* whose currency/normalisation is **not documented**.
* The app shows prices in **MAD** using `exp(index) × MAD_PER_DATASET_UNIT` (default **10**, an **assumption**,
  `backend/app/core/config.py`, env `MAD_PER_DATASET_UNIT`). The API returns `calibration.status = "assumed"` and the
  app shows an "indicative estimate" banner. **These are not Moroccan market prices.** To get real MAD accuracy, replace
  the dataset with Moroccan listings (same pipeline: put a CSV in `data-management/data/raw`, adapt `src/config.py`, re-run `run_pipeline.bat`).
* The dataset has **no phone model name and no physical-condition field**; usage duration (`days_used`) is the only wear proxy. The form therefore asks for specs, not "Galaxy A54 / good".
* `normalized_new_price` is deliberately **not** a feature (a user cannot provide it; it is in the same undisclosed unit).

## Real results (test set, 691 phones; measured, in price-index log units)
See `machine-learning/reports/comparison_table.md`. Selected model: **Random Forest Regressor**
(chosen by cross-validated MAE, then RMSE; generalisation gap checked) — Test MAE 0.1904, RMSE 0.2474, R² 0.8114.
The 90 % range uses out-of-fold absolute residuals (split-conformal style); empirical test coverage 91 %.

## Quick start (Windows 11)
```bat
pip install -r backend\requirements.txt
run_backend.bat                       REM API on http://<PC-IP>:8000  (docs: /docs)
cd mobile && powershell -ExecutionPolicy Bypass -File setup_android.ps1
flutter run                           REM phone on USB, USB debugging ON
```
Then in the app: **Settings → API address → `http://<PC-LAN-IP>:8000` → Test** (phone and PC on the same Wi-Fi;
find the IP with `ipconfig`; allow Python through Windows Firewall on private networks). Details: `docs/installation.md`.

## Tests executed in the build environment
Data management 4 ✔ · Machine learning 5 ✔ · Backend 9 ✔ · real HTTP check with uvicorn ✔.
**Flutter code was NOT compiled or tested here** (no Flutter SDK in that environment) — run `flutter analyze` and `flutter test` on your PC (see docs/installation.md).
