| Algorithm | CV MAE | Test MAE | Test RMSE | Test R² | Train R² |
|---|---|---|---|---|---|
| Linear Regression | 0.2139 | 0.2187 | 0.2904 | 0.7401 | 0.7744 |
| KNN Regressor | 0.2047 | 0.2118 | 0.2844 | 0.7508 | 1.0000 |
| Decision Tree Regressor | 0.2176 | 0.2136 | 0.2737 | 0.7692 | 0.8143 |
| Random Forest Regressor ⭐ | 0.1961 | 0.1904 | 0.2474 | 0.8114 | 0.9363 |

Selected model: **Random Forest Regressor**

Metrics are in the dataset's price-index (log) units (R² unit-free). Selection: lowest CV MAE (±2 % tolerance → lowest CV RMSE), test-vs-CV gap checked ≤25 %. KNN has train R² = 1.0 (distance weighting memorises training points) — its test score is the honest figure.
Feature importance = reliance of the model, not causality. Charts: `machine-learning/visualizations/`.
