import os
from pathlib import Path
from pydantic_settings import BaseSettings

BASE_DIR = Path(__file__).resolve().parent.parent.parent  # Points to AgriAI_Application/backend

class Settings(BaseSettings):
    PROJECT_NAME: str = "AgriAI Diagnostic and Recommendation Backend"
    API_V1_PREFIX: str = "/api"
    
    # Paths
    BASE_DIR: Path = BASE_DIR
    TRAINED_MODELS_DIR: Path = BASE_DIR / "trained_models"
    UPLOADS_DIR: Path = BASE_DIR / "uploads"
    REPORTS_DIR: Path = BASE_DIR / "reports"
    LOCAL_DB_DIR: Path = BASE_DIR.parent / "local_database"
    
    # Database
    DATABASE_URL: str = f"sqlite:///{LOCAL_DB_DIR / 'agriai.db'}"
    MONGODB_URI: str | None = None
    MONGODB_DB_NAME: str = "agriai"
    AUTH_SECRET_KEY: str = "agriai_super_secret_jwt_key_2026_for_mongodb_atlas_auth_tokens"
    
    # Model Artifact Paths
    CNN_SAVEDMODEL_DIR: Path = TRAINED_MODELS_DIR / "cnn" / "efficientnetb0_savedmodel"
    CNN_LABELS_PATH: Path = TRAINED_MODELS_DIR / "cnn" / "label_encoding.json"
    CNN_METADATA_PATH: Path = TRAINED_MODELS_DIR / "cnn" / "efficientnetb0_metadata.json"
    
    SOIL_MODEL_PATH: Path = TRAINED_MODELS_DIR / "soil" / "xgb_soil_health_best.joblib"
    SOIL_FEATURES_PATH: Path = TRAINED_MODELS_DIR / "soil" / "soil_model_features.json"
    
    FERT_MODEL_PATH: Path = TRAINED_MODELS_DIR / "fertilizer" / "xgb_fertilizer_recommendation_best.joblib"
    FERT_FEATURES_PATH: Path = TRAINED_MODELS_DIR / "fertilizer" / "fertilizer_model_features.json"
    FERT_LABELS_PATH: Path = TRAINED_MODELS_DIR / "fertilizer" / "fertilizer_label_mapping.json"
    FERT_LOOKUP_PATH: Path = TRAINED_MODELS_DIR / "fertilizer" / "fertilizer_prescriptions_lookup.json"
    
    KB_CSV_PATH: Path = TRAINED_MODELS_DIR / "knowledge_base" / "fertilizer_knowledge_base.csv"
    
    # Chatbot & RAG Storage Paths
    DATA_DIR: Path = BASE_DIR / "data"
    CHROMA_PATH: Path = BASE_DIR / "data" / "chroma"
    FAISS_PATH: Path = BASE_DIR / "data" / "faiss"
    DOCUMENTS_DIR: Path = BASE_DIR / "data" / "documents"

    # AI Models
    EMBEDDING_MODEL: str = "Horizon-Labs/multilingual-embedding-small"
    LLM_MODEL_PATH: str = ""
    LLM_MODEL_TYPE: str = "qwen3"  # qwen3, transformers, gguf, grounded_rule_engine
    LLM_TEMPERATURE: float = 0.2
    LLM_MAX_NEW_TOKENS: int = 512

    # RAG Configuration
    CHUNK_SIZE: int = 500
    CHUNK_OVERLAP: int = 20
    TOP_K: int = 5
    SIMILARITY_THRESHOLD: float = 0.35
    MAX_PDF_SIZE_MB: int = 25
    CHAT_HISTORY_WINDOW: int = 10

    # CORS
    CORS_ORIGINS: list[str] | str = ["*"]
    
    # Server host and port
    HOST: str = "0.0.0.0"
    PORT: int = 8000

    class Config:
        env_file = (str(BASE_DIR / ".env"), ".env")
        extra = "allow"

settings = Settings()

# Ensure directories exist
settings.UPLOADS_DIR.mkdir(parents=True, exist_ok=True)
settings.REPORTS_DIR.mkdir(parents=True, exist_ok=True)
settings.LOCAL_DB_DIR.mkdir(parents=True, exist_ok=True)
settings.DATA_DIR.mkdir(parents=True, exist_ok=True)
settings.CHROMA_PATH.mkdir(parents=True, exist_ok=True)
settings.FAISS_PATH.mkdir(parents=True, exist_ok=True)
settings.DOCUMENTS_DIR.mkdir(parents=True, exist_ok=True)
