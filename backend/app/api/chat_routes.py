from typing import Annotated, Dict, Any, Optional
from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials
from sqlalchemy.orm import Session

from app.api.deps import get_db, get_chat_service, get_mongo_auth
from app.api.auth_routes import bearer_scheme, get_current_user, extract_user_identity
from app.models.db_models import FarmerProfile, User
from app.schemas.chat import (
    ChatRequest,
    ChatResponse,
    ConversationHistoryResponse
)
from app.services.auth_service import get_active_user, hash_password
from app.services.chat_service import ChatOrchestrationService
from app.services.mongo_auth_service import MongoAuthService

router = APIRouter(prefix="/chat", tags=["Multilingual Chatbot"])

DEMO_USER_EMAIL = "demo@agriai.app"


def _get_or_create_demo_user(db: Session) -> User:
    """Returns the shared demo farmer account, creating it if missing."""
    demo_user = db.query(User).filter(User.email == DEMO_USER_EMAIL).first()
    if demo_user is not None:
        return demo_user

    demo_user = User(
        email=DEMO_USER_EMAIL,
        password_hash=hash_password("AgriAI@Demo2026"),
        role="farmer",
    )
    db.add(demo_user)
    db.flush()
    if db.get(FarmerProfile, demo_user.id) is None:
        db.add(
            FarmerProfile(
                user_id=demo_user.id,
                full_name="AgriAI Demo Farmer",
                mobile_number="9999999999",
                country="India",
                state="Gujarat",
                preferred_language="en",
            )
        )
    db.commit()
    db.refresh(demo_user)
    return demo_user


def get_chat_user_or_demo(
    credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(bearer_scheme)],
    mongo_auth: Annotated[MongoAuthService | None, Depends(get_mongo_auth)],
    db: Session = Depends(get_db),
) -> User:
    """
    Resolves authenticated user when a Bearer token is supplied (rejecting invalid tokens),
    or falls back to the demo farmer user when no credentials are provided.
    """
    if credentials is None:
        return _get_or_create_demo_user(db)

    if credentials.scheme.lower() != "bearer":
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="authentication_required",
            headers={"WWW-Authenticate": "Bearer"},
        )

    if mongo_auth is not None:
        user, _profile, _claims = mongo_auth.get_user_from_token(credentials.credentials)
        return extract_user_identity(user)

    user, _claims = get_active_user(db, credentials.credentials)
    return extract_user_identity(user)


@router.post("", response_model=ChatResponse, summary="Send a message to the grounded AgriAI chatbot")
def send_chat_message(
    payload: ChatRequest,
    user: User = Depends(get_chat_user_or_demo),
    db: Session = Depends(get_db),
    chat_service: ChatOrchestrationService = Depends(get_chat_service)
) -> ChatResponse:
    """
    Submits a user query in English, Gujarati, or Hindi.
    Supports both authenticated farmers and demo/guest sessions.
    """
    result = chat_service.process_chat(
        user_message=payload.message,
        user=user,
        db=db,
        conversation_id=payload.conversation_id,
        diagnosis_id=payload.diagnosis_id,
        diagnosis_ids=payload.diagnosis_ids,
        images_base64=payload.images_base64,
        language=payload.language
    )
    return ChatResponse(**result)


@router.get("/conversations", summary="List all saved conversations for current user")
def list_conversations(
    limit: int = 50,
    user: User = Depends(get_chat_user_or_demo),
    db: Session = Depends(get_db),
    chat_service: ChatOrchestrationService = Depends(get_chat_service)
) -> Dict[str, Any]:
    """
    Lists all saved chat conversations for the authenticated farmer (or demo user).
    """
    conversations = chat_service.list_user_conversations(user=user, db=db, limit=limit)
    return {
        "status": "success",
        "count": len(conversations),
        "conversations": conversations
    }


@router.get("/history/{conversation_id}", response_model=ConversationHistoryResponse, summary="Retrieve conversation history")
def get_conversation_history(
    conversation_id: str,
    user: User = Depends(get_chat_user_or_demo),
    db: Session = Depends(get_db),
    chat_service: ChatOrchestrationService = Depends(get_chat_service)
) -> ConversationHistoryResponse:
    """
    Retrieves full chronological dialogue history for a specific conversation.
    Enforces user isolation (users cannot access other users' chat logs).
    """
    history = chat_service.get_conversation_history(
        conversation_id=conversation_id,
        user=user,
        db=db
    )
    return ConversationHistoryResponse(**history)


@router.patch("/history/{conversation_id}/rename", summary="Rename a saved conversation")
def rename_conversation_history(
    conversation_id: str,
    payload: Dict[str, Any],
    user: User = Depends(get_chat_user_or_demo),
    db: Session = Depends(get_db),
    chat_service: ChatOrchestrationService = Depends(get_chat_service)
) -> Dict[str, Any]:
    """
    Renames a saved chat conversation title with strict user isolation.
    """
    title = str(payload.get("title", "")).strip()
    updated = chat_service.rename_conversation(
        conversation_id=conversation_id,
        new_title=title,
        user=user,
        db=db
    )
    return {"status": "success", "conversation": updated}


@router.delete("/history/{conversation_id}", summary="Delete a conversation history")
def delete_conversation_history(
    conversation_id: str,
    user: User = Depends(get_chat_user_or_demo),
    db: Session = Depends(get_db),
    chat_service: ChatOrchestrationService = Depends(get_chat_service)
) -> Dict[str, Any]:
    """
    Deletes a conversation session and all its associated messages.
    Enforces user isolation.
    """
    chat_service.delete_conversation_history(
        conversation_id=conversation_id,
        user=user,
        db=db
    )
    return {
        "status": "success",
        "message": f"Conversation '{conversation_id}' deleted successfully."
    }
