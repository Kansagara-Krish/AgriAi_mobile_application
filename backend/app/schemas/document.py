from typing import Optional, List, Any
from pydantic import BaseModel, Field

class DocumentUploadResponse(BaseModel):
    document_id: str = Field(..., description="Unique UUID identifier for the processed document")
    filename: str = Field(..., description="Original filename of the uploaded PDF")
    pages: int = Field(..., description="Total pages processed")
    chunks: int = Field(..., description="Total text chunks indexed into ChromaDB and FAISS")
    status: str = Field(..., description="Status of ingestion: completed or failed")
    message: Optional[str] = Field(None, description="Detailed processing status or warning")

class DocumentItem(BaseModel):
    document_id: str
    document_name: str
    file_size_bytes: int
    page_count: int
    chunk_count: int
    status: str
    error_message: Optional[str] = None
    crop: Optional[str] = None
    topic: Optional[str] = None
    created_at: Optional[str] = None

class DocumentListResponse(BaseModel):
    status: str = "success"
    total_documents: int
    documents: List[DocumentItem]
