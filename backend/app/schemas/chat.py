from typing import Optional, List, Dict, Any
from pydantic import BaseModel, Field, field_validator

class ChatRequest(BaseModel):
    message: str = Field(..., min_length=1, description="Farmer question or message in English, Gujarati, or Hindi")
    conversation_id: Optional[str] = Field(None, description="Existing conversation ID for multi-turn chat")
    diagnosis_id: Optional[str] = Field(None, description="Optional diagnosis record ID or sample ID to explain")
    diagnosis_ids: Optional[List[str]] = Field(None, description="Optional list of diagnosis/sample IDs to compare or analyze together")
    images_base64: Optional[List[str]] = Field(None, description="Optional base64 leaf images (raw base64 or data URI) for multimodal vision")
    language: str = Field("auto", description="Desired response language: auto, en, gu, or hi")

    @field_validator("message")
    @classmethod
    def reject_blank_message(cls, value: str) -> str:
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("message_must_not_be_blank")
        return cleaned

class SourceReference(BaseModel):
    document_id: str = Field(..., description="Unique ID of source document")
    document_name: str = Field(..., description="Filename of source PDF")
    page: int = Field(..., description="Page number of cited chunk")
    chunk_id: str = Field(..., description="Stable chunk ID in ChromaDB/FAISS")
    score: Optional[float] = Field(None, description="Cosine similarity score (0 to 1)")
    snippet: Optional[str] = Field(None, description="Explanatory text snippet from retrieved chunk")

class ChatResponse(BaseModel):
    conversation_id: str = Field(..., description="Conversation ID tracking this dialogue")
    language: str = Field(..., description="Language code of response: en, gu, or hi")
    intent: str = Field(..., description="Classified intent (e.g., diagnosis_explanation, soil_explanation, crop_faq)")
    answer: str = Field(..., description="Grounded, domain-verified response in the farmer's language")
    sources: List[SourceReference] = Field(default_factory=list, description="Retrieved RAG document references")
    warnings: List[str] = Field(default_factory=list, description="Active decision-engine or model confidence warnings")
    follow_up_required: bool = Field(False, description="True if required crop/diagnosis info is missing")

class MessageItem(BaseModel):
    id: int
    sender: str
    message: str
    language: str
    intent: Optional[str] = None
    diagnosis_id: Optional[str] = None
    sources: List[Dict[str, Any]] = Field(default_factory=list)
    warnings: List[str] = Field(default_factory=list)
    follow_up_required: bool = False
    created_at: Optional[str] = None

class ConversationHistoryResponse(BaseModel):
    conversation_id: str
    title: Optional[str] = None
    detected_language: str
    created_at: Optional[str] = None
    messages: List[MessageItem]
