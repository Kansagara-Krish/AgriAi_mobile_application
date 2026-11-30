from typing import Generator, Optional
from fastapi import Depends
from sqlalchemy.orm import Session
from app.database.session import SessionLocal, get_db
from app.database.repository import BaseDiagnosisRepository, SqliteDiagnosisRepository
from app.database.mongo import get_mongo_db
from app.database.mongo_repository import MongoDiagnosisRepository
from app.services.mongo_auth_service import MongoAuthService
from app.services.cnn_service import CNNLeafDiseaseService
from app.services.soil_service import SoilHealthService
from app.services.fertilizer_service import AgronomicKnowledgeBase, FertilizerMLModel
from app.services.integration_service import MultimodalIntegrationService
from app.services.report_service import ReportService
from app.services.vector_store_service import VectorStoreService
from app.services.embedding_service import MultilingualEmbeddingService
from app.services.llm_service import LocalLLMService
from app.services.document_service import DocumentProcessingService
from app.services.chat_service import ChatOrchestrationService

# Lazy-loaded singletons
_cnn_service = None
_soil_service = None
_kb_service = None
_fertilizer_ml_service = None
_integration_service = None
_report_service = None
_vector_store_service = None
_embedding_service = None
_llm_service = None
_document_service = None
_chat_service = None

# Base dependencies (get_db re-exported from app.database.session)

def get_diagnosis_repo(db: Session = Depends(get_db)) -> BaseDiagnosisRepository:
    """Provides MongoDB Atlas repository when configured, with SQLite fallback."""
    mongo_db = get_mongo_db()
    if mongo_db is not None:
        return MongoDiagnosisRepository(mongo_db)
    return SqliteDiagnosisRepository(db)

def get_mongo_auth() -> Optional[MongoAuthService]:
    mongo_db = get_mongo_db()
    if mongo_db is not None:
        return MongoAuthService(mongo_db)
    return None

def get_cnn_service() -> CNNLeafDiseaseService:
    global _cnn_service
    if _cnn_service is None:
        _cnn_service = CNNLeafDiseaseService()
    return _cnn_service

def get_soil_service() -> SoilHealthService:
    global _soil_service
    if _soil_service is None:
        _soil_service = SoilHealthService()
    return _soil_service

def get_kb_service() -> AgronomicKnowledgeBase:
    global _kb_service
    if _kb_service is None:
        _kb_service = AgronomicKnowledgeBase()
    return _kb_service

def get_fertilizer_ml_service() -> FertilizerMLModel:
    global _fertilizer_ml_service
    if _fertilizer_ml_service is None:
        _fertilizer_ml_service = FertilizerMLModel()
    return _fertilizer_ml_service

def get_integration_service() -> MultimodalIntegrationService:
    global _integration_service
    if _integration_service is None:
        cnn = get_cnn_service()
        soil = get_soil_service()
        kb = get_kb_service()
        fert = get_fertilizer_ml_service()
        _integration_service = MultimodalIntegrationService(cnn, soil, kb, fert)
    return _integration_service

def get_report_service() -> ReportService:
    global _report_service
    if _report_service is None:
        _report_service = ReportService()
    return _report_service

def get_vector_store_service() -> VectorStoreService:
    global _vector_store_service
    if _vector_store_service is None:
        _vector_store_service = VectorStoreService()
    return _vector_store_service

def get_embedding_service() -> MultilingualEmbeddingService:
    global _embedding_service
    if _embedding_service is None:
        _embedding_service = MultilingualEmbeddingService()
    return _embedding_service

def get_llm_service() -> LocalLLMService:
    global _llm_service
    if _llm_service is None:
        _llm_service = LocalLLMService()
    return _llm_service

def get_document_service() -> DocumentProcessingService:
    global _document_service
    if _document_service is None:
        vs = get_vector_store_service()
        emb = get_embedding_service()
        _document_service = DocumentProcessingService(vector_store=vs, embedding_service=emb)
    return _document_service

def get_chat_service() -> ChatOrchestrationService:
    global _chat_service
    if _chat_service is None:
        vs = get_vector_store_service()
        emb = get_embedding_service()
        llm = get_llm_service()
        _chat_service = ChatOrchestrationService(vector_store=vs, embedding_service=emb, llm_service=llm)
    return _chat_service
