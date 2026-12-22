# API (Swagger at /docs)
`GET /` info · `GET /health` · `GET /models` (4 algorithms + metrics + importance) · `GET /schema` (allowed brands/OS/ranges for the form)
`POST /predict` body: brand, os, screen_size (cm), rear_camera_mp, front_camera_mp, internal_memory (GB), ram (GB), battery (mAh), weight (g), release_year, usage_months, has_4g, has_5g
→ predicted_price (MAD, indicative), range_low/high (90 %), price_index, calibration{mad_per_dataset_unit,status,note}, top_factors.
`POST /evaluate-price` same + `asking_price` (MAD) → difference, difference_pct, price_status ∈ low|fair|slightly_high|high, thresholds.
Errors: 422 invalid input/unknown brand · 503 model unavailable.
