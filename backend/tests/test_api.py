import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))
import pytest
from fastapi.testclient import TestClient
from app.main import create_app
from app.services.predictor import Predictor

GOOD = dict(brand="Samsung", os="Android", screen_size=15.5, rear_camera_mp=13, front_camera_mp=8,
            internal_memory=64, ram=4, battery=4000, weight=180, release_year=2019, usage_months=18,
            has_4g=True, has_5g=False)
client = TestClient(create_app())


def test_root_health():
    assert client.get("/").json()["name"] == "PhoneValue AI"
    h = client.get("/health").json()
    assert h["model_loaded"] and h["status"] == "ok"


def test_models_four():
    m = client.get("/models").json()
    assert len(m["models"]) == 4 and m["selected_model"] in [x["name"] for x in m["models"]]


def test_predict_real_model_and_deterministic():
    a = client.post("/predict", json=GOOD).json(); b = client.post("/predict", json=GOOD).json()
    assert a["predicted_price"] == b["predicted_price"] > 0
    assert a["range_low"] < a["predicted_price"] < a["range_high"]
    # a better phone should not be priced identical to a much weaker one (model reacts to input)
    weak = dict(GOOD, ram=1, internal_memory=8, rear_camera_mp=2, front_camera_mp=0, battery=1500, release_year=2014)
    assert client.post("/predict", json=weak).json()["predicted_price"] != a["predicted_price"]


@pytest.mark.parametrize("ask,status", [(1, "low"), (None, "fair"), (None, "slightly_high"), (None, "high")])
def test_evaluate_statuses(ask, status):
    p = client.post("/predict", json=GOOD).json()["predicted_price"]
    mult = {"low": 0.5, "fair": 1.0, "slightly_high": 1.2, "high": 1.6}[status]
    r = client.post("/evaluate-price", json=dict(GOOD, asking_price=p * mult)).json()
    assert r["price_status"] == status and "difference_pct" in r


def test_invalid_input():
    assert client.post("/predict", json=dict(GOOD, ram=-1)).status_code == 422
    assert client.post("/predict", json=dict(GOOD, brand="Nonexistent")).status_code == 422
    bad = {k: v for k, v in GOOD.items() if k != "ram"}
    assert client.post("/predict", json=bad).status_code == 422
    assert client.post("/evaluate-price", json=GOOD).status_code == 422  # asking_price required


def test_model_unavailable(tmp_path):
    c = TestClient(create_app(Predictor(model_dir=tmp_path)))
    assert c.get("/health").json()["status"] == "degraded"
    assert c.post("/predict", json=GOOD).status_code == 503
    assert c.get("/models").status_code == 503
