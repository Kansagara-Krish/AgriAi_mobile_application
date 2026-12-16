import datetime
import uuid
import io
import json
import base64
import logging
from pathlib import Path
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
from app.services.disease_labels import disease_pdf_terms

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
        diagnosis_ids: Optional[List[str]] = None,
        images_base64: Optional[List[str]] = None,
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

        # 5. Fetch Existing AgriAI Diagnosis Data (supports single or multi-test comparison)
        agri_context = {}
        active_warnings = []
        repo = SqliteDiagnosisRepository(db)

        requested_ids: List[str] = []
        for raw_id in [diagnosis_id, *(diagnosis_ids or [])]:
            if raw_id is not None:
                s_id = str(raw_id).strip()
                if s_id and s_id not in requested_ids:
                    requested_ids.append(s_id)

        if not requested_ids:
            # Check if mentioned in previous turns
            for past in reversed(recent_history):
                if past.get("diagnosis_id"):
                    requested_ids.append(str(past["diagnosis_id"]))
                    break

        target_diag_id = requested_ids[0] if requested_ids else None
        selected_records: List[Dict[str, Any]] = []
        for req_id in requested_ids[:5]:
            diag_record = None
            if req_id.isdigit():
                diag_record = repo.get_by_id(int(req_id))
            if not diag_record:
                diag_record = repo.get_by_sample_id(req_id)
            if diag_record:
                selected_records.append(diag_record)

        if selected_records:
            agri_context = dict(selected_records[0])
            if len(selected_records) >= 2:
                agri_context["compared_records"] = selected_records
            for rec in selected_records:
                for w in rec.get("warnings", []):
                    if w not in active_warnings:
                        active_warnings.append(w)
            if not crop_mentioned:
                crop_mentioned = selected_records[0].get("crop")
        # 6. Intent Classification (preliminary check before auto-attaching unrequested diagnosis)
        has_explicit_diag = bool(
            agri_context and (agri_context.get("leaf_disease") or agri_context.get("soil_status"))
        )
        has_crop = bool(crop_mentioned or (agri_context and agri_context.get("crop")))
        prelim_intent = IntentService.classify_intent(
            message=user_message,
            has_diagnosis=has_explicit_diag,
            has_crop=has_crop,
            has_leaf_diagnosis=bool(agri_context.get("leaf_disease")),
            has_soil_result=bool(agri_context.get("soil_status")),
        )

        if not target_diag_id and prelim_intent != "crop_faq":
            # Check latest diagnosis if crop matches and user is asking about their diagnosis/soil/recommendation
            recent_diagnoses = repo.list_all(limit=1, crop=crop_mentioned)
            if recent_diagnoses:
                agri_context = recent_diagnoses[0]
                active_warnings.extend(agri_context.get("warnings", []))

        if crop_mentioned and "crop" not in agri_context:
            agri_context["crop"] = crop_mentioned

        # Attach compact summaries of recent tests so farmers can compare past soil/leaf scans
        try:
            recent_all = repo.list_all(limit=5)
            if recent_all:
                agri_context["recent_history_records"] = [
                    {
                        "sample_id": r.get("sample_id"),
                        "timestamp": r.get("timestamp"),
                        "crop": r.get("crop"),
                        "diagnosis_type": r.get("diagnosis_type"),
                        "leaf_disease": r.get("leaf_disease"),
                        "leaf_confidence": r.get("leaf_confidence"),
                        "soil_status": r.get("soil_status"),
                        "soil_confidence": r.get("soil_confidence"),
                        "overall_risk_level": r.get("overall_risk_level"),
                    }
                    for r in recent_all
                ]
        except Exception:
            pass

        # Final Intent Classification
        has_diagnosis = bool(
            agri_context and (agri_context.get("leaf_disease") or agri_context.get("soil_status"))
        )
        has_crop = bool(crop_mentioned or (agri_context and agri_context.get("crop")))
        intent = IntentService.classify_intent(
            message=user_message,
            has_diagnosis=has_diagnosis,
            has_crop=has_crop,
            has_leaf_diagnosis=bool(agri_context.get("leaf_disease")),
            has_soil_result=bool(agri_context.get("soil_status")),
        )

        follow_up_required = (intent == "missing_info")

        # 7. RAG Knowledge Base Retrieval
        rag_results = []
        if intent in ["crop_faq", "recommendation_explanation", "diagnosis_explanation", "soil_explanation"]:
            try:
                rag_query = user_message
                diagnosis_label = str((agri_context or {}).get("leaf_disease") or "").strip()
                if diagnosis_label and "healthy" not in diagnosis_label.casefold():
                    crop_context = str((agri_context or {}).get("crop") or crop_mentioned or "").strip()
                    disease_term = disease_pdf_terms(diagnosis_label)
                    rag_query = f"{user_message}\nCrop: {crop_context}\nRelated disease: {disease_term}"
                q_emb = self.embedding_service.embed_query(rag_query)
                rag_results = self.vector_store.search(
                    query_embedding=q_emb,
                    top_k=settings.TOP_K,
                    similarity_threshold=settings.SIMILARITY_THRESHOLD,
                    crop_filter=crop_mentioned,
                    query_text=rag_query,
                )
            except Exception as e:
                logger.error(f"Error during RAG retrieval: {e}")

        if crop_mentioned and rag_results:
            rag_results = self._filter_rag_by_crop(rag_results, crop_mentioned)

        # 7b. Crop-Type Guardrail: refuse ungrounded advice when no PDF or record exists for the requested crop
        if (
            crop_mentioned
            and intent in ["crop_faq", "recommendation_explanation", "diagnosis_explanation", "soil_explanation"]
            and not rag_results
            and not self._has_matching_crop_record(agri_context, crop_mentioned)
        ):
            answer = self._no_crop_knowledge_message(crop_mentioned, detected_lang)
        else:
            # 8. Generate Grounded Multilingual Answer (with optional leaf/Grad-CAM vision context)
            image_data_urls = []
            for idx, raw_b64 in enumerate((images_base64 or [])[:5], 1):
                clean_b64 = (raw_b64 or "").strip()
                if not clean_b64:
                    continue
                if not clean_b64.startswith("data:image/"):
                    clean_b64 = f"data:image/jpeg;base64,{clean_b64}"
                image_data_urls.append({
                    "label": f"Farmer Attached Image #{idx}",
                    "url": clean_b64,
                })

            vision_records = selected_records if selected_records else ([agri_context] if agri_context else [])
            for rec in vision_records[:5]:
                if len(image_data_urls) >= 5:
                    break
                img_item = self._load_record_image_data_url(rec)
                if img_item:
                    image_data_urls.append(img_item)

            answer = self.llm_service.generate(
                intent=intent,
                user_message=user_message,
                language=detected_lang,
                agri_context=agri_context,
                rag_context=rag_results,
                conversation_history=recent_history,
                warnings=active_warnings,
                image_data_urls=image_data_urls,
            )

        answer = answer.strip() if isinstance(answer, str) else ""
        if not answer:
            logger.error(
                "Chat generation returned an empty answer (intent=%s, language=%s); using the local empty-response message.",
                intent,
                detected_lang,
            )
            answer = {
                "gu": "હમણાં જવાબ તૈયાર થઈ શક્યો નથી. કૃપા કરીને ફરી પ્રયાસ કરો.",
                "hi": "अभी जवाब तैयार नहीं हो सका। कृपया फिर से कोशिश करें।",
            }.get(
                detected_lang,
                "I couldn't prepare a reply just now. Please try again.",
            )
        logger.info(
            "Chat answer ready (intent=%s, characters=%d).",
            intent,
            len(answer),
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
        conv.updated_at = datetime.datetime.utcnow()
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

    def list_user_conversations(self, user: User, db: Session, limit: int = 50) -> List[Dict[str, Any]]:
        """
        Lists all saved conversations belonging to the given user, most recently updated first.
        """
        conversations = (
            db.query(ChatConversation)
            .filter(ChatConversation.user_id == user.id)
            .order_by(ChatConversation.updated_at.desc())
            .limit(limit)
            .all()
        )
        results: List[Dict[str, Any]] = []
        for conv in conversations:
            msg_count = (
                db.query(ChatMessage)
                .filter(ChatMessage.conversation_id == conv.conversation_id)
                .count()
            )
            last_msg = (
                db.query(ChatMessage)
                .filter(ChatMessage.conversation_id == conv.conversation_id)
                .order_by(ChatMessage.created_at.desc())
                .first()
            )
            item = conv.to_dict()
            item["message_count"] = msg_count
            item["last_message"] = (last_msg.message[:120] if last_msg and last_msg.message else "")
            results.append(item)
        return results

    def rename_conversation(
        self,
        conversation_id: str,
        new_title: str,
        user: User,
        db: Session
    ) -> Dict[str, Any]:
        """
        Renames a saved conversation with strict user isolation.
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

        cleaned = new_title.strip()[:200]
        if not cleaned:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Conversation title cannot be empty."
            )
        conv.title = cleaned
        db.commit()
        db.refresh(conv)
        return conv.to_dict()

    @staticmethod
    def _filter_rag_by_crop(rag_results: list, crop_mentioned: str) -> list:
        """Keep only RAG chunks that explicitly belong to or mention the requested crop."""
        crop_lower = crop_mentioned.strip().lower()
        synonyms = IntentService.CROP_SYNONYMS.get(crop_lower, [crop_lower])
        filtered = []
        for chunk in rag_results:
            meta = chunk.get("metadata") or {}
            doc_crop = (meta.get("crop") or "").strip().lower()
            if doc_crop and doc_crop != "general":
                if doc_crop == crop_lower:
                    filtered.append(chunk)
                continue
            haystack = f"{meta.get('document_name', '')} {chunk.get('text', '')}".lower()
            if any(syn in haystack for syn in synonyms):
                filtered.append(chunk)
        return filtered

    @staticmethod
    def _has_matching_crop_record(agri_context: Optional[Dict[str, Any]], crop_mentioned: str) -> bool:
        """Return True only if active diagnosis or recent history contains a record for crop_mentioned."""
        if not agri_context:
            return False
        crop_lower = crop_mentioned.strip().lower()
        if (agri_context.get("crop") or "").strip().lower() == crop_lower:
            return True
        for rec in agri_context.get("recent_history_records") or []:
            if (rec.get("crop") or "").strip().lower() == crop_lower:
                return True
        return False

    @staticmethod
    def _no_crop_knowledge_message(crop_mentioned: str, language: str) -> str:
        """Return a grounded refusal when neither PDF docs nor test records exist for the crop."""
        if language == "gu":
            return (
                f"AgriAI જ્ઞાન ભંડારમાં હાલમાં **{crop_mentioned}** માટે કોઈ અપલોડ કરેલ PDF માર્ગદર્શિકા અથવા "
                f"રોગ/માટી પરીક્ષણનો રેકોર્ડ ઉપલબ્ધ નથી. તેથી હું {crop_mentioned} માટે સલાહ કે ટિપ્સ આપી શકતો નથી. "
                f"કૃપા કરીને પહેલા {crop_mentioned} માટે PDF દસ્તાવેજ અપલોડ કરો અથવા તેનું પાન/માટી પરીક્ષણ કરો."
            )
        if language == "hi":
            return (
                f"AgriAI ज्ञान भंडार में वर्तमान में **{crop_mentioned}** के लिए कोई अपलोड की गई PDF मार्गदर्शिका या "
                f"रोग/मिट्टी परीक्षण रिकॉर्ड उपलब्ध नहीं है। इसलिए मैं {crop_mentioned} के लिए सलाह या सुझाव नहीं दे सकता। "
                f"कृपया पहले {crop_mentioned} से संबंधित PDF दस्तावेज़ अपलोड करें या उसका पत्ती/मिट्टी परीक्षण करें।"
            )
        return (
            f"I do not have any uploaded PDF guide or diagnosis/soil test record for **{crop_mentioned}** "
            f"in the AgriAI knowledge base yet, so I cannot provide growing tips or advice for {crop_mentioned}. "
            f"Please upload a {crop_mentioned} PDF document or run a leaf/soil test for {crop_mentioned} first."
        )

    @staticmethod
    def _load_record_image_data_url(record: Dict[str, Any]) -> Optional[Dict[str, str]]:
        """Loads and resizes a diagnosis record's leaf or Grad-CAM image as a compact base64 JPEG data URI."""
        if not record:
            return None
        for key in ("image_filename", "gradcam_filename"):
            fname = record.get(key)
            if not fname:
                continue
            safe_name = Path(str(fname)).name
            file_path = settings.UPLOADS_DIR / safe_name
            if not file_path.is_file():
                continue
            try:
                try:
                    from PIL import Image
                    with Image.open(file_path) as img:
                        rgb_img = img.convert("RGB")
                        rgb_img.thumbnail((768, 768))
                        buf = io.BytesIO()
                        rgb_img.save(buf, format="JPEG", quality=82, optimize=True)
                        raw_bytes = buf.getvalue()
                        mime = "image/jpeg"
                except Exception:
                    raw_bytes = file_path.read_bytes()
                    ext = file_path.suffix.lower()
                    mime = "image/png" if ext == ".png" else "image/jpeg"

                if not raw_bytes or len(raw_bytes) > 5 * 1024 * 1024:
                    continue
                b64 = base64.b64encode(raw_bytes).decode("ascii")
                return {
                    "label": f"{record.get('crop', 'Crop')} ({record.get('sample_id', '')})",
                    "url": f"data:{mime};base64,{b64}",
                }
            except Exception as e:
                logger.warning(f"Could not read diagnosis image {file_path}: {e}")
        return None
