from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.core import config as cfg
from app.routes.api import router
from app.services.predictor import Predictor


def create_app(predictor: Predictor = None) -> FastAPI:
    app = FastAPI(title=f"{cfg.APP_NAME} API", version=cfg.APP_VERSION,
                  description="Used-smartphone price estimation with a real trained scikit-learn model.")
    app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"])
    app.state.predictor = predictor or Predictor()
    app.include_router(router)
    return app


app = create_app()
