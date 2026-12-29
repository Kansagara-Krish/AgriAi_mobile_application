import os
import sys

# Ensure clean runtime initialization and OpenMP compatibility on Windows
os.environ.setdefault("USE_TF", "0")
os.environ.setdefault("USE_TORCH", "1")
os.environ.setdefault("TF_CPP_MIN_LOG_LEVEL", "3")
os.environ.setdefault("KMP_DUPLICATE_LIB_OK", "TRUE")

from pathlib import Path
from contextlib import asynccontextmanager

from fastapi import FastAPI, Request
from fastapi.exception_handlers import request_validation_exception_handler
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from fastapi.responses import RedirectResponse

from app.core.config import settings
from app.database.session import init_db
from app.database.mongo import init_mongo_indexes
from app.api.routes import router as api_router
from app.api.auth_routes import router as auth_router
from app.api.chat_routes import router as chat_router
from app.api.document_routes import router as document_router
from app.api.note_routes import router as note_router
from app.api.deps import (
    get_cnn_service,
    get_soil_service,
    get_kb_service,
    get_fertilizer_ml_service,
    get_integration_service,
    get_report_service,
    get_vector_store_service,
    get_embedding_service,
    get_llm_service
)


@asynccontextmanager
async def lifespan(app: FastAPI):
    """
    Application lifespan context manager for startup and shutdown events.
    Initializes database schemas, model caches, and directories.
    """
    print("[STARTUP] Initializing AgriAI SQLite database...")
    init_db()

    print("[STARTUP] Initializing MongoDB Atlas connection & collections...")
    init_mongo_indexes()

    print("[STARTUP] Pre-loading Agronomic & Machine Learning models...")
    try:
        cnn = get_cnn_service()
        soil = get_soil_service()
        kb = get_kb_service()
        fert = get_fertilizer_ml_service()
        get_integration_service()
        get_report_service()
        get_vector_store_service()
        get_embedding_service()
        get_llm_service()
        print("[STARTUP] All AI models, Multilingual RAG, and Agronomic Knowledge Base ready for real-time inference.")
    except Exception as e:
        print(f"[STARTUP WARNING] One or more models could not be preheated: {e}")

    yield

    print("[SHUTDOWN] AgriAI Backend server shutting down gracefully.")


app = FastAPI(
    title=settings.PROJECT_NAME,
    description="Multimodal Precision Agriculture Decision-Support System integrating Leaf Disease Vision (EfficientNetB0), Soil Health Classification (XGBoost + SHAP), and Agronomic Knowledge Base.",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc",
    lifespan=lifespan
)

@app.exception_handler(RequestValidationError)
async def validation_exception_handler(request: Request, exc: RequestValidationError):
    print(f"[VALIDATION 422] {request.method} {request.url.path} -> {exc.errors()}")
    return await request_validation_exception_handler(request, exc)


# CORS configuration for mobile and web clients
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Static file mounts for images and generated PDF reports
app.mount("/uploads", StaticFiles(directory=settings.UPLOADS_DIR), name="uploads")

# Register API routes
app.include_router(api_router, prefix=settings.API_V1_PREFIX)
app.include_router(auth_router, prefix=settings.API_V1_PREFIX)
app.include_router(chat_router, prefix=settings.API_V1_PREFIX)
app.include_router(document_router, prefix=settings.API_V1_PREFIX)
app.include_router(note_router, prefix=settings.API_V1_PREFIX)


@app.get("/", include_in_schema=False)
def root():
    """Redirects root URL to interactive Swagger API documentation."""
    return RedirectResponse(url="/docs")

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "main:app",
        host=settings.HOST,
        port=settings.PORT,
        reload=False
    )
