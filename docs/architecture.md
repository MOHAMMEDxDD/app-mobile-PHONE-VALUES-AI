# Architecture
Flutter (provider, sqflite) → HTTP/JSON → FastAPI (`/predict`, `/evaluate-price`, `/models`, `/schema`, `/health`) → `best_model.joblib` (sklearn Pipeline: imputer+scaler+one-hot → regressor).
* data-management: `preprocessing.py`, `src/cleaning.py`, tests.
* machine-learning: `train.py` (GridSearchCV 5-fold on train, 4 algorithms), `model_selection.py`, `compare_models.py`, `evaluate.py`.
* backend: `app/core/config.py` (MAD factor, thresholds), `services/predictor.py`, `routes/api.py`, `schemas/phone.py`.
* mobile: `lib/{core,models,services,repositories,providers,screens,widgets,navigation}`.
Price status thresholds (configurable, env TH_LOW/TH_FAIR/TH_SLIGHT): < -15 % low · -15…+15 % fair · +15…+30 % slightly_high · > +30 % high.
