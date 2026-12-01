from typing import List, Optional, Dict, Any
from fastapi import APIRouter, Depends, UploadFile, File, Form, HTTPException, status
from sqlalchemy.orm import Session

from app.api.deps import get_db, get_document_service
from app.api.auth_routes import get_current_user, extract_user_identity
from app.models.db_models import DocumentRecord, User
from app.schemas.document import (
    DocumentUploadResponse,
    DocumentListResponse,
    DocumentItem
)
from app.services.document_service import DocumentProcessingService

router = APIRouter(prefix="/documents", tags=["Knowledge Base Documents"])

@router.post("/upload", response_model=DocumentUploadResponse, status_code=status.HTTP_201_CREATED, summary="Upload and index an agricultural PDF")
def upload_pdf_document(
    file: UploadFile = File(..., description="Agricultural PDF document"),
    crop: Optional[str] = Form(None, description="Optional target crop hint (Guava, Papaya, Brinjal, Castor, Cumin)"),
    topic: Optional[str] = Form(None, description="Optional agronomic topic (e.g. Pathology, Fertilizer, Irrigation)"),
    current: tuple[User, dict] = Depends(get_current_user),
    db: Session = Depends(get_db),
    doc_service: DocumentProcessingService = Depends(get_document_service)
) -> DocumentUploadResponse:
    """
    Uploads, validates, chunks, embeds, and indexes an agricultural PDF into ChromaDB and FAISS.
    
    Processing guarantees:
      - Validates PDF MIME, magic header bytes, and 25MB maximum size.
      - Extracts text across all pages without silently dropping blank pages.
      - Chunks text with strictly chunk_overlap = 20.
      - Indexes into canonical ChromaDB and updates synchronized FAISS index.
      - Thread-safe and returns structured status.
    """
    user = extract_user_identity(current[0])
    result = doc_service.process_and_index_pdf(
        file=file,
        db=db,
        user_id=user.id,
        crop=crop,
        topic=topic
    )
    return DocumentUploadResponse(**result)


@router.get("", response_model=DocumentListResponse, summary="List all indexed documents")
def list_documents(
    crop: Optional[str] = None,
    current: tuple[User, dict] = Depends(get_current_user),
    db: Session = Depends(get_db)
) -> DocumentListResponse:
    """
    Lists all indexed agricultural documents with chunk counts, page counts, and metadata.
    """
    query = db.query(DocumentRecord)
    if crop:
        query = query.filter(DocumentRecord.crop.ilike(crop.strip()))
    records = query.order_by(DocumentRecord.created_at.desc()).all()

    items = [
        DocumentItem(
            document_id=r.document_id,
            document_name=r.document_name,
            file_size_bytes=r.file_size_bytes,
            page_count=r.page_count,
            chunk_count=r.chunk_count,
            status=r.status,
            error_message=r.error_message,
            crop=r.crop,
            topic=r.topic,
            created_at=r.created_at.isoformat() if r.created_at else None
        )
        for r in records
    ]
    return DocumentListResponse(
        total_documents=len(items),
        documents=items
    )


@router.get("/{document_id}", response_model=DocumentItem, summary="Get details of a specific document")
def get_document_details(
    document_id: str,
    current: tuple[User, dict] = Depends(get_current_user),
    db: Session = Depends(get_db)
) -> DocumentItem:
    """
    Retrieves metadata, page count, and status of a specific document.
    """
    doc = db.query(DocumentRecord).filter(DocumentRecord.document_id == document_id).first()
    if not doc:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Document '{document_id}' not found."
        )
    return DocumentItem(
        document_id=doc.document_id,
        document_name=doc.document_name,
        file_size_bytes=doc.file_size_bytes,
        page_count=doc.page_count,
        chunk_count=doc.chunk_count,
        status=doc.status,
        error_message=doc.error_message,
        crop=doc.crop,
        topic=doc.topic,
        created_at=doc.created_at.isoformat() if doc.created_at else None
    )


@router.delete("/{document_id}", summary="Delete an indexed document")
def delete_document(
    document_id: str,
    current: tuple[User, dict] = Depends(get_current_user),
    db: Session = Depends(get_db),
    doc_service: DocumentProcessingService = Depends(get_document_service)
) -> Dict[str, Any]:
    """
    Deletes a document from the system, removing:
      1. Physical PDF file from disk.
      2. Document record from SQLite.
      3. All chunks and embeddings from ChromaDB.
      4. Vector entries from FAISS (with clean index resynchronization).
    """
    user = extract_user_identity(current[0])
    # Check document exists
    doc = db.query(DocumentRecord).filter(DocumentRecord.document_id == document_id).first()
    if not doc:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Document '{document_id}' not found."
        )

    # Allow uploader or admin to delete
    if doc.uploaded_by_user_id and doc.uploaded_by_user_id != user.id and user.role != "admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You do not have permission to delete this document."
        )

    success = doc_service.delete_document(document_id, db)
    return {
        "status": "success",
        "message": f"Document '{document_id}' and all associated vector chunks deleted successfully."
    }
