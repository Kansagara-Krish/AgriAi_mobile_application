import uuid
import json
import logging
from typing import Dict, Any, List, Optional
from sqlalchemy.orm import Session
from fastapi import HTTPException, status

from app.core.config import settings
from app.models.db_models import ChatConversation, ChatMessage, User
from app.database.repository import SqliteDiagnosisRepository
from app.services.vector_store_service import VectorStoreService
from app.services.embedding_service import MultilingualEmbeddingService
from app.services.language_service import LanguageService
from app.services.intent_service import IntentService
from app.services.llm_service import LocalLLMService

logger = logging.getLogger("agriai.chat_service")

class ChatOrchestrationService:
    """
    End-to-end Chat Orchestrator connecting:
      1. Authentication & User Isolation
      2. Multi-turn Session Memory
      3. Multilingual Detection (en, gu, hi)
      4. Multilingual Intent Classification & Crop Extraction
      5. Existing AgriAI Diagnosis & Decision Pipeline Grounding
      6. ChromaDB + FAISS RAG Retrieval
      7. OpenAI (gpt-4o) Grounded Synthesis
      8. Safety Response Validation & Persistence
    """

    def __init__(
        self,
        vector_store: VectorStoreService,
        embedding_service: MultilingualEmbeddingService,
        llm_service: LocalLLMService
    ):
        self.vector_store = vector_store
        self.embedding_service = embedding_service
        self.llm_service = llm_service
        self.history_window = settings.CHAT_HISTORY_WINDOW

    def process_chat(
        self,
        user_message: str,
        user: User,
        db: Session,
        conversation_id: Optional[str] = None,
        diagnosis_id: Optional[str] = None,
        language: str = "auto"
    ) -> Dict[str, Any]:
        """
        Processes a farmer's chat turn following the complete 13-step workflow.
        """
        # 1. Conversation Management & User Isolation
        conv = None
        if conversation_id:
            conv = db.query(ChatConversation).filter(
                ChatConversation.conversation_id == conversation_id
            ).first()
            if not conv:
                raise HTTPException(
                    status_code=status.HTTP_404_NOT_FOUND,
                    detail=f"Conversation '{conversation_id}' not found."
                )
            if conv.user_id != user.id:
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail="Access to another user's conversation is forbidden."
                )
        else:
            conversation_id = f"conv_{uuid.uuid4().hex[:12]}"
            conv = ChatConversation(
                conversation_id=conversation_id,
                user_id=user.id,
                title=user_message[:50],
                detected_language="en"
            )
            db.add(conv)
            db.commit()

        # 2. Multi-turn Conversation Memory
        past_messages = (
            db.query(ChatMessage)
            .filter(ChatMessage.conversation_id == conversation_id)
            .order_by(ChatMessage.created_at.asc())
            .all()
        )
        recent_history = [m.to_dict() for m in past_messages[-self.history_window:]]

        # 3. Detect Language (en, gu, hi)
        detected_lang = LanguageService.detect_language(
            text=user_message,
            preferred=None if language == "auto" else language
        )
        conv.detected_language = detected_lang

        # 4. Extract Crop Mention from query or past turns
        crop_mentioned = IntentService.extract_crop(user_message)
        if not crop_mentioned:
            for past in reversed(recent_history):
                c = IntentService.extract_crop(past.get("message", ""))
                if c:
                    crop_mentioned = c
                    break

        # 5. Fetch Existing AgriAI Diagnosis Data
        agri_context = {}
        active_warnings = []
        repo = SqliteDiagnosisRepository(db)

        target_diag_id = diagnosis_id
        if not target_diag_id:
            # Check if mentioned in previous turns
            for past in reversed(recent_history):
                if past.get("diagnosis_id"):
                    target_diag_id = past["diagnosis_id"]
                    break

        # If still no diagnosis_id, look up user's most recent diagnosis for context
        if target_diag_id:
            diag_record = None
            if str(target_diag_id).isdigit():
                diag_record = repo.get_by_id(int(target_diag_id))
            if not diag_record:
                diag_record = repo.get_by_sample_id(str(target_diag_id))

            if diag_record:
                agri_context = diag_record
                active_warnings.extend(diag_record.get("warnings", []))
                if not crop_mentioned:
                    crop_mentioned = diag_record.get("crop")
        # 6. Intent Classification (preliminary check before auto-attaching unrequested diagnosis)
        has_explicit_diag = bool(agri_context and agri_context.get("leaf_disease"))
        has_crop = bool(crop_mentioned or (agri_context and agri_context.get("crop")))
        prelim_intent = IntentService.classify_intent(
            message=user_message,
            has_diagnosis=has_explicit_diag,
            has_crop=has_crop
        )

        if not target_diag_id and prelim_intent != "crop_faq":
            # Check latest diagnosis if crop matches and user is asking about their diagnosis/soil/recommendation
            recent_diagnoses = repo.list_all(limit=1, crop=crop_mentioned)
            if recent_diagnoses:
                agri_context = recent_diagnoses[0]
                active_warnings.extend(agri_context.get("warnings", []))

        if crop_mentioned and "crop" not in agri_context:
            agri_context["crop"] = crop_mentioned

        # Final Intent Classification
        has_diagnosis = bool(agri_context and agri_context.get("leaf_disease"))
        has_crop = bool(crop_mentioned or (agri_context and agri_context.get("crop")))
        intent = IntentService.classify_intent(
            message=user_message,
            has_diagnosis=has_diagnosis,
            has_crop=has_crop
        )

        follow_up_required = (intent == "missing_info")

        # 7. RAG Knowledge Base Retrieval
        rag_results = []
        if intent in ["crop_faq", "recommendation_explanation", "diagnosis_explanation", "soil_explanation"]:
            try:
                q_emb = self.embedding_service.embed_query(user_message)
                rag_results = self.vector_store.search(
                    query_embedding=q_emb,
                    top_k=settings.TOP_K,
                    similarity_threshold=settings.SIMILARITY_THRESHOLD,
                    crop_filter=crop_mentioned,
                    query_text=user_message,
                )
            except Exception as e:
                logger.error(f"Error during RAG retrieval: {e}")

        # 8. Generate Grounded Multilingual Answer
        answer = self.llm_service.generate(
            intent=intent,
            user_message=user_message,
            language=detected_lang,
            agri_context=agri_context,
            rag_context=rag_results,
            conversation_history=recent_history,
            warnings=active_warnings
        )

        # 9. Format Source References
        source_refs = []
        for r in rag_results:
            meta = r.get("metadata", {})
            source_refs.append({
                "document_id": meta.get("document_id", "doc_unknown"),
                "document_name": meta.get("document_name", "knowledge_base"),
                "page": int(meta.get("page_number", 1)),
                "chunk_id": r.get("chunk_id", ""),
                "score": r.get("score"),
                "snippet": r.get("text", "")[:180] + "..." if len(r.get("text", "")) > 180 else r.get("text", "")
            })

        # 10. Persist Conversation & Messages in Database
        user_msg_record = ChatMessage(
            conversation_id=conversation_id,
            sender="user",
            message=user_message,
            language=detected_lang,
            intent=intent,
            diagnosis_id=target_diag_id,
            follow_up_required=False
        )
        asst_msg_record = ChatMessage(
            conversation_id=conversation_id,
            sender="assistant",
            message=answer,
            language=detected_lang,
            intent=intent,
            diagnosis_id=target_diag_id,
            sources_json=json.dumps(source_refs),
            warnings_json=json.dumps(active_warnings),
            follow_up_required=follow_up_required
        )
        db.add(user_msg_record)
        db.add(asst_msg_record)
        db.commit()

        # 11. Return API Response
        return {
            "conversation_id": conversation_id,
            "language": detected_lang,
            "intent": intent,
            "answer": answer,
            "sources": source_refs,
            "warnings": active_warnings,
            "follow_up_required": follow_up_required
        }

    def get_conversation_history(self, conversation_id: str, user: User, db: Session) -> Dict[str, Any]:
        """
        Retrieves full history of a conversation with strict user isolation.
        """
        conv = db.query(ChatConversation).filter(
            ChatConversation.conversation_id == conversation_id
        ).first()
        if not conv:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail=f"Conversation '{conversation_id}' not found."
            )
        if conv.user_id != user.id:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Access to another user's conversation is forbidden."
            )

        messages = (
            db.query(ChatMessage)
            .filter(ChatMessage.conversation_id == conversation_id)
            .order_by(ChatMessage.created_at.asc())
            .all()
        )
        return {
            "conversation_id": conv.conversation_id,
            "title": conv.title,
            "detected_language": conv.detected_language,
            "created_at": conv.created_at.isoformat() if conv.created_at else None,
            "messages": [m.to_dict() for m in messages]
        }

    def delete_conversation_history(self, conversation_id: str, user: User, db: Session) -> bool:
        """
        Deletes a conversation and all its messages with strict user isolation.
        """
        conv = db.query(ChatConversation).filter(
            ChatConversation.conversation_id == conversation_id
        ).first()
        if not conv:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail=f"Conversation '{conversation_id}' not found."
            )
        if conv.user_id != user.id:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Access to another user's conversation is forbidden."
            )

        db.delete(conv)
        db.commit()
        return True
