import datetime
from sqlalchemy import Column, Integer, String, Float, DateTime, Text, Boolean, ForeignKey, Index
from sqlalchemy.orm import declarative_base
from app.utils.json_utils import sanitize_json_value

Base = declarative_base()

class DiagnosisRecord(Base):
    """
    Persistent diagnosis entity recording leaf disease analysis,
    soil health predictions, agronomic recommendations, and generated reports.
    Designed with future MongoDB / NoSQL migration readiness.
    """
    __tablename__ = "diagnosis_records"

    id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    sample_id = Column(String(64), unique=True, index=True, nullable=False)
    timestamp = Column(DateTime, default=datetime.datetime.utcnow, nullable=False)
    crop = Column(String(50), nullable=False)
    diagnosis_type = Column(String(30), nullable=False)  # leaf_only, soil_only, integrated
    is_paired_sample = Column(Boolean, default=True)
    
    # Leaf Vision Model outputs
    image_filename = Column(String(255), nullable=True)
    leaf_disease = Column(String(100), nullable=True)
    leaf_confidence = Column(Float, nullable=True)
    top_3_predictions_json = Column(Text, nullable=True)
    gradcam_filename = Column(String(255), nullable=True)
    
    # Soil Health Model outputs
    soil_status = Column(String(50), nullable=True)  # Healthy / Unhealthy
    soil_confidence = Column(Float, nullable=True)
    soil_p_healthy = Column(Float, nullable=True)
    soil_readings_json = Column(Text, nullable=True)
    soil_shap_json = Column(Text, nullable=True)
    
    # Multimodal Decision Engine outputs
    overall_risk_level = Column(String(30), nullable=True)  # Low, Moderate, High, Severe
    fertilizer_prescriptions_json = Column(Text, nullable=True)
    plant_protection_advisory_json = Column(Text, nullable=True)
    agronomic_summary = Column(Text, nullable=True)
    warnings_json = Column(Text, nullable=True)
    
    # Report Reference
    report_pdf_filename = Column(String(255), nullable=True)
    farmer_details_json = Column(Text, nullable=True)
    user_id = Column(Integer, nullable=True)
    is_viewed = Column(Boolean, default=False, nullable=False)
    custom_name = Column(String(120), nullable=True)

    def to_dict(self, include_private: bool = False):
        import json
        record = {
            "id": self.id,
            "sample_id": self.sample_id,
            "custom_name": self.custom_name,
            "timestamp": self.timestamp.isoformat() if self.timestamp else None,
            "crop": self.crop,
            "diagnosis_type": self.diagnosis_type,
            "is_paired_sample": self.is_paired_sample,
            "image_filename": self.image_filename,
            "leaf_disease": self.leaf_disease,
            "leaf_confidence": self.leaf_confidence,
            "top_3_predictions": json.loads(self.top_3_predictions_json) if self.top_3_predictions_json else [],
            "gradcam_filename": self.gradcam_filename,
            "soil_status": self.soil_status,
            "soil_confidence": self.soil_confidence,
            "soil_p_healthy": self.soil_p_healthy,
            "soil_readings": json.loads(self.soil_readings_json) if self.soil_readings_json else {},
            "soil_shap_features": json.loads(self.soil_shap_json) if self.soil_shap_json else [],
            "overall_risk_level": self.overall_risk_level,
            "fertilizer_prescriptions": json.loads(self.fertilizer_prescriptions_json) if self.fertilizer_prescriptions_json else [],
            "plant_protection_advisory": json.loads(self.plant_protection_advisory_json) if self.plant_protection_advisory_json else [],
            "agronomic_summary": self.agronomic_summary,
            "warnings": json.loads(self.warnings_json) if self.warnings_json else [],
            "report_pdf_filename": self.report_pdf_filename,
            "is_viewed": bool(self.is_viewed) if self.is_viewed is not None else False
        }
        if include_private:
            record["farmer_details"] = (
                json.loads(self.farmer_details_json) if self.farmer_details_json else {}
            )
            record["user_id"] = self.user_id
        return sanitize_json_value(record)


class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    email = Column(String(254), unique=True, index=True, nullable=False)
    password_hash = Column(String(255), nullable=False)
    role = Column(String(20), nullable=False, default="farmer")
    created_at = Column(DateTime, default=datetime.datetime.utcnow, nullable=False)
    is_active = Column(Boolean, nullable=False, default=True)
    auth_version = Column(Integer, nullable=False, default=0)


class PasswordResetToken(Base):
    __tablename__ = "password_reset_tokens"

    user_id = Column(
        Integer,
        ForeignKey("users.id", ondelete="CASCADE"),
        primary_key=True,
    )
    code_hash = Column(String(64), nullable=False)
    created_at = Column(DateTime, default=datetime.datetime.utcnow, nullable=False)
    expires_at = Column(DateTime, nullable=False)
    attempts = Column(Integer, nullable=False, default=0)


class FarmerProfile(Base):
    __tablename__ = "farmer_profiles"
    __table_args__ = (
        Index("ix_farmer_profiles_mobile_number", "mobile_number", unique=True),
    )

    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), primary_key=True)
    full_name = Column(String(120), nullable=False)
    mobile_number = Column(String(20), nullable=False)
    whatsapp_opt_in = Column(Boolean, nullable=False, default=False, server_default="0")
    country = Column(String(80), nullable=False, default="India")
    state = Column(String(100), nullable=False, default="Gujarat")
    district = Column(String(100), nullable=True)
    village_city = Column(String(120), nullable=True)
    preferred_language = Column(String(2), nullable=False, default="en")
    farm_name = Column(String(120), nullable=True)
    crops_cultivated = Column(Text, nullable=True)
    farm_size = Column(Float, nullable=True)
    irrigation_method = Column(String(100), nullable=True)
    farming_experience = Column(Integer, nullable=True)


class RevokedToken(Base):
    __tablename__ = "revoked_auth_tokens"

    token_id = Column(String(36), primary_key=True)
    expires_at = Column(DateTime, nullable=False)


class DocumentRecord(Base):
    """
    Metadata record for uploaded agricultural reference documents and PDFs.
    Tracks ingestion state, chunk counts, page counts, and topic tagging.
    """
    __tablename__ = "document_records"

    document_id = Column(String(64), primary_key=True, index=True)
    document_name = Column(String(255), nullable=False)
    file_path = Column(String(500), nullable=False)
    file_size_bytes = Column(Integer, nullable=False)
    page_count = Column(Integer, default=0, nullable=False)
    chunk_count = Column(Integer, default=0, nullable=False)
    status = Column(String(30), default="completed", nullable=False)  # completed, failed, processing
    error_message = Column(Text, nullable=True)
    crop = Column(String(50), nullable=True)
    topic = Column(String(100), nullable=True)
    uploaded_by_user_id = Column(Integer, ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    created_at = Column(DateTime, default=datetime.datetime.utcnow, nullable=False)

    def to_dict(self):
        return {
            "document_id": self.document_id,
            "document_name": self.document_name,
            "file_size_bytes": self.file_size_bytes,
            "page_count": self.page_count,
            "chunk_count": self.chunk_count,
            "status": self.status,
            "error_message": self.error_message,
            "crop": self.crop,
            "topic": self.topic,
            "uploaded_by_user_id": self.uploaded_by_user_id,
            "created_at": self.created_at.isoformat() if self.created_at else None
        }


class ChatConversation(Base):
    """
    Conversation entity grouping chat turns between a user and AgriAI chatbot.
    Enforces user isolation and multi-turn context retention.
    """
    __tablename__ = "chat_conversations"

    conversation_id = Column(String(64), primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    title = Column(String(200), nullable=True)
    detected_language = Column(String(10), default="en", nullable=False)
    created_at = Column(DateTime, default=datetime.datetime.utcnow, nullable=False)
    updated_at = Column(DateTime, default=datetime.datetime.utcnow, onupdate=datetime.datetime.utcnow, nullable=False)

    def to_dict(self):
        def _utc_iso(dt):
            if not dt:
                return None
            return dt.isoformat() if dt.tzinfo else f"{dt.isoformat()}Z"

        return {
            "conversation_id": self.conversation_id,
            "user_id": self.user_id,
            "title": self.title,
            "detected_language": self.detected_language,
            "created_at": _utc_iso(self.created_at),
            "updated_at": _utc_iso(self.updated_at)
        }


class ChatMessage(Base):
    """
    Individual message turn within a ChatConversation.
    Stores user queries, grounded assistant answers, intent, and source citations.
    """
    __tablename__ = "chat_messages"

    id = Column(Integer, primary_key=True, autoincrement=True, index=True)
    conversation_id = Column(String(64), ForeignKey("chat_conversations.conversation_id", ondelete="CASCADE"), nullable=False, index=True)
    sender = Column(String(20), nullable=False)  # "user" or "assistant"
    message = Column(Text, nullable=False)
    language = Column(String(10), default="en", nullable=False)
    intent = Column(String(50), nullable=True)
    diagnosis_id = Column(String(64), nullable=True)
    sources_json = Column(Text, nullable=True)
    warnings_json = Column(Text, nullable=True)
    follow_up_required = Column(Boolean, default=False, nullable=False)
    created_at = Column(DateTime, default=datetime.datetime.utcnow, nullable=False)

    def to_dict(self):
        import json
        return {
            "id": self.id,
            "conversation_id": self.conversation_id,
            "sender": self.sender,
            "message": self.message,
            "language": self.language,
            "intent": self.intent,
            "diagnosis_id": self.diagnosis_id,
            "sources": json.loads(self.sources_json) if self.sources_json else [],
            "warnings": json.loads(self.warnings_json) if self.warnings_json else [],
            "follow_up_required": self.follow_up_required,
            "created_at": (
                self.created_at.isoformat()
                if self.created_at.tzinfo
                else f"{self.created_at.isoformat()}Z"
            ) if self.created_at else None
        }


class VoiceNoteRecord(Base):
    """Private, account-owned voice note metadata for SQLite-backed deployments."""
    __tablename__ = "voice_notes"
    __table_args__ = (
        Index("ix_voice_notes_owner_updated", "owner_id", "updated_at"),
    )

    note_id = Column(String(36), primary_key=True)
    owner_id = Column(String(80), nullable=False, index=True)
    title = Column(String(160), nullable=False)
    transcript = Column(Text, nullable=False, default="")
    language = Column(String(8), nullable=False, default="en")
    created_at = Column(String(40), nullable=False)
    updated_at = Column(String(40), nullable=False)
    photo_ids_json = Column(Text, nullable=False, default="[]")
    is_deleted = Column(Boolean, nullable=False, default=False)
