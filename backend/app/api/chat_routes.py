from typing import Dict, Any, Optional
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.api.deps import get_db, get_chat_service
from app.api.auth_routes import get_current_user
from app.models.db_models import User
from app.schemas.chat import (
    ChatRequest,
    ChatResponse,
    ConversationHistoryResponse
)
from app.services.chat_service import ChatOrchestrationService

router = APIRouter(prefix="/chat", tags=["Multilingual Chatbot"])

@router.post("", response_model=ChatResponse, summary="Send a message to the grounded AgriAI chatbot")
def send_chat_message(
    payload: ChatRequest,
    current: tuple[User, dict] = Depends(get_current_user),
    db: Session = Depends(get_db),
    chat_service: ChatOrchestrationService = Depends(get_chat_service)
) -> ChatResponse:
    """
    Submits a user query in English, Gujarati, or Hindi.
    
    Workflows executed:
      - Authenticates caller and isolates multi-turn conversation.
      - Detects query language deterministically (en, gu, hi).
      - Classifies intent (diagnosis, confidence, gradcam, soil, shap, recommendation, faq).
      - Injects verified AgriAI ML results & active warnings into context.
      - Retrieves top relevant agricultural knowledge chunks from FAISS & ChromaDB.
      - Synthesizes grounded response strictly avoiding hallucinations.
      - Preserves conversation history.
    """
    user = current[0]
    result = chat_service.process_chat(
        user_message=payload.message,
        user=user,
        db=db,
        conversation_id=payload.conversation_id,
        diagnosis_id=payload.diagnosis_id,
        language=payload.language
    )
    return ChatResponse(**result)


@router.get("/history/{conversation_id}", response_model=ConversationHistoryResponse, summary="Retrieve conversation history")
def get_conversation_history(
    conversation_id: str,
    current: tuple[User, dict] = Depends(get_current_user),
    db: Session = Depends(get_db),
    chat_service: ChatOrchestrationService = Depends(get_chat_service)
) -> ConversationHistoryResponse:
    """
    Retrieves full chronological dialogue history for a specific conversation.
    Enforces user isolation (users cannot access other users' chat logs).
    """
    user = current[0]
    history = chat_service.get_conversation_history(
        conversation_id=conversation_id,
        user=user,
        db=db
    )
    return ConversationHistoryResponse(**history)


@router.delete("/history/{conversation_id}", summary="Delete a conversation history")
def delete_conversation_history(
    conversation_id: str,
    current: tuple[User, dict] = Depends(get_current_user),
    db: Session = Depends(get_db),
    chat_service: ChatOrchestrationService = Depends(get_chat_service)
) -> Dict[str, Any]:
    """
    Deletes a conversation session and all its associated messages.
    Enforces user isolation.
    """
    user = current[0]
    success = chat_service.delete_conversation_history(
        conversation_id=conversation_id,
        user=user,
        db=db
    )
    return {
        "status": "success",
        "message": f"Conversation '{conversation_id}' deleted successfully."
    }
