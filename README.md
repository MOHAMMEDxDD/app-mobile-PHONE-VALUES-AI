<div align="center">

# 📱 PhoneValue AI

### Smart Used-Smartphone Price Estimator — Machine Learning · FastAPI · Flutter

![Python](https://img.shields.io/badge/Python-3.12-3776AB?logo=python&logoColor=white)
![scikit-learn](https://img.shields.io/badge/scikit--learn-1.9-F7931E?logo=scikitlearn&logoColor=white)
![FastAPI](https://img.shields.io/badge/FastAPI-009688?logo=fastapi&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-Material%203-02569B?logo=flutter&logoColor=white)
![Languages](https://img.shields.io/badge/UI-FR%20%7C%20AR%20%7C%20EN-blue)
![Tests](https://img.shields.io/badge/Python%20tests-18%20passing-brightgreen)

*Estimate the resale value of a used phone, compare it with a seller's asking price, and understand which specs drive the estimate.*

</div>

---

## ✨ Features

| | |
|---|---|
| 🤖 **Real ML predictions** | 4 regression algorithms trained and compared; the best one is selected automatically and served by the API |
| 💰 **Asking-price check** | Low / Fair / Slightly high / High verdict with configurable thresholds |
| 📊 **Uncertainty range** | 90 % interval from out-of-fold residuals (split-conformal style), empirically validated on the test set |
| 🔍 **Explainability** | Permutation importance, actual-vs-predicted and residual analysis |
| 🌍 **Trilingual UI** | French, Arabic (full RTL) and English |
| 🌗 **Light / Dark theme** | Material Design 3 |
| 🗂️ **Local history** | SQLite: search, filter, delete, clear |
| 🧪 **Honest by design** | No fake predictions when the backend is offline; data limitations are shown in the app |

## 📸 Screenshots

<p align="center">
  <img src="docs/screenshots/01_splash.png" width="170" alt="Splash"/>
  <img src="docs/screenshots/03_home.png" width="170" alt="Home"/>
  <img src="docs/screenshots/04_form.png" width="170" alt="Form"/>
  <img src="docs/screenshots/05_result.png" width="170" alt="Result"/>
</p>
<p align="center">
  <img src="docs/screenshots/06_price_evaluation.png" width="170" alt="Price evaluation"/>
  <img src="docs/screenshots/07_model_insights.png" width="170" alt="Model insights"/>
  <img src="docs/screenshots/08_history.png" width="170" alt="History"/>
  <img src="docs/screenshots/10_arabic_rtl.png" width="170" alt="Arabic RTL"/>
</p>

## 🏗️ Architecture

```mermaid
flowchart LR
    A[Flutter app<br/>Provider · SQLite] -- HTTP/JSON --> B[FastAPI<br/>Pydantic validation]
    B --> C[(best_model.joblib<br/>sklearn Pipeline)]
    D[Raw CSV] --> E[Module 1<br/>Data Management] --> F[train.csv / test.csv] --> G[Module 2<br/>Machine Learning] --> C
```

| # | Module | Folder | Stack |
|---|---|---|---|
| 1 | Data Management | [`data-management/`](data-management) | Python, Pandas, NumPy |
| 2 | Machine Learning | [`machine-learning/`](machine-learning) | scikit-learn, Joblib, Matplotlib |
| 3 | Prediction API | [`backend/`](backend) | FastAPI, Uvicorn, Pydantic, Pytest |
| 4 | Mobile App | [`mobile/`](mobile) | Flutter, Dart, Provider, sqflite |

## 🧠 Machine-Learning results

Dataset: *Used Device Data* — 3 454 devices (2013–2020), 80/20 split (`random_state=42`), hyper-parameters tuned with 5-fold GridSearchCV on the **training set only**; all metrics below are measured on the untouched **test set (691 devices)**.

| Algorithm | CV MAE | Test MAE | Test RMSE | Test R² |
|---|---|---|---|---|
| Linear Regression | 0.2139 | 0.2187 | 0.2904 | 0.7401 |
| KNN Regressor | 0.2047 | 0.2118 | 0.2844 | 0.7508 |
| Decision Tree Regressor | 0.2176 | 0.2136 | 0.2737 | 0.7692 |
| **Random Forest Regressor ⭐** | **0.1961** | **0.1904** | **0.2474** | **0.8114** |

*MAE/RMSE are in the dataset's normalised price-index (log) units; R² is unit-free. Selection rule: lowest CV MAE (2 % tolerance → lowest CV RMSE) with a generalisation-gap check — see [`model_selection.py`](machine-learning/model_selection.py).*

<p align="center">
  <img src="docs/images/model_comparison.png" width="780" alt="Model comparison"/><br/>
  <img src="docs/images/actual_vs_predicted_residuals.png" width="780" alt="Actual vs predicted and residuals"/><br/>
  <img src="docs/images/feature_importance.png" width="420" alt="Permutation importance"/>
</p>

> Feature importance describes what the model relies on, not causal effects.

## 🚀 Quick start

**Backend**
```bash
pip install -r backend/requirements.txt
cd backend
python -m pytest tests -q          # run API tests
uvicorn app.main:app --host 0.0.0.0 --port 8000
```
Interactive docs: `http://localhost:8000/docs`

**Mobile app (physical Android phone)**
```powershell
cd mobile
powershell -ExecutionPolicy Bypass -File setup_android.ps1   # generates android/, permissions, pub get
flutter run
```
In the app: **Settings → API address → `http://<PC-LAN-IP>:8000` → Test** (same Wi-Fi; allow port 8000 in the firewall).

**Re-train the models** (~2 min): `run_pipeline.bat`, or `python data-management/preprocessing.py` then `python machine-learning/train.py`.

## 🔌 API

| Method | Endpoint | Description |
|---|---|---|
| GET | `/health` | Backend + model status |
| GET | `/models` | 4 algorithms, metrics, selected model, importance |
| GET | `/schema` | Allowed brands / OS / value ranges for the form |
| POST | `/predict` | Price estimate + 90 % range + top factors |
| POST | `/evaluate-price` | Compare an asking price with the prediction |

Details: [`docs/API.md`](docs/API.md)

## ⚠️ Limitations (please read)

* The dataset is **not Moroccan**, covers **2013–2020** devices, and its price is a normalised index with an **undocumented currency**.
* Prices are shown in MAD with a **configurable assumption** (`MAD_PER_DATASET_UNIT`, default 10; `backend/app/core/config.py`). The API exposes `calibration.status = "assumed"` and the app displays an *indicative estimate* banner. **These are not Moroccan market prices.**
* The dataset contains no phone model name and no physical-condition field; usage duration is the only wear proxy.
* The architecture is ready for a Moroccan dataset: replace the raw CSV, adapt `data-management/src/config.py`, re-train. See [`docs/dataset.md`](docs/dataset.md).

## 🗂️ Repository structure

```
PhoneValue-AI/
├── data-management/   # cleaning, train/test split, quality report
├── machine-learning/  # 4 regressors, comparison, selection, interpretability
├── backend/           # FastAPI prediction service + tests
├── mobile/            # Flutter Android app (FR/AR/EN, light/dark)
├── docs/              # architecture, dataset, evaluation, API, installation
├── run_backend.bat
└── run_pipeline.bat
```

## 🧪 Testing

Python: 4 (data) + 5 (ML) + 9 (API) tests. Flutter unit/widget tests are in `mobile/test` — run `flutter analyze && flutter test`.

## 👥 Authors

Mini-project — Artificial Intelligence module. *Add your names here.*

## 📄 License

Educational project. Dataset © its original publisher.