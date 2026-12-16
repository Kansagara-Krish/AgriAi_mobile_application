import os
import re
import uuid
import datetime
import logging
import hashlib
from pathlib import Path
from typing import List, Dict, Any, Optional, Tuple
from fastapi import UploadFile, HTTPException, status
from sqlalchemy.orm import Session

from app.core.config import settings
from app.models.db_models import DocumentRecord
from app.services.vector_store_service import VectorStoreService
from app.services.embedding_service import MultilingualEmbeddingService

logger = logging.getLogger("agriai.document_service")

class DocumentProcessingService:
    """
    Production-ready PDF Ingestion and RAG indexing pipeline.
    
    Pipeline Steps:
      1. Validate file (size, MIME type, magic bytes, path traversal protection).
      2. Sanitize filename and save securely.
      3. Extract text per page using PyMuPDF (fitz) with PyPDF fallback.
      4. Clean text (whitespace normalization, preserve structure).
      5. Recursive chunking with configurable chunk_size and strictly chunk_overlap = 20.
      6. Generate multilingual embeddings (1024-d).
      7. Store in ChromaDB and incrementally update FAISS index.
      8. Persist document metadata in SQLite database.
    """

    def __init__(
        self,
        vector_store: VectorStoreService,
        embedding_service: MultilingualEmbeddingService,
        chunk_size: int = settings.CHUNK_SIZE,
        chunk_overlap: int = settings.CHUNK_OVERLAP,
        max_size_mb: int = settings.MAX_PDF_SIZE_MB
    ):
        self.vector_store = vector_store
        self.embedding_service = embedding_service
        self.chunk_size = chunk_size
        self.chunk_overlap = chunk_overlap  # Strictly 20
        self.max_size_bytes = max_size_mb * 1024 * 1024
        self.docs_dir = settings.DOCUMENTS_DIR
        self.docs_dir.mkdir(parents=True, exist_ok=True)

    def validate_pdf(self, file_content: bytes, filename: str) -> str:
        """
        Validates file size, extension, magic header bytes, and sanitizes filename.
        """
        if len(file_content) > self.max_size_bytes:
            raise HTTPException(
                status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
                detail=f"File exceeds maximum allowed size of {self.max_size_bytes // (1024 * 1024)} MB."
            )

        if not filename.lower().endswith(".pdf"):
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Invalid file format. Only PDF files are supported."
            )

        # Validate PDF magic bytes: %PDF-
        if not file_content.startswith(b"%PDF-"):
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Corrupted or invalid PDF file header."
            )

        # Sanitize filename (remove path traversal characters)
        clean_name = os.path.basename(filename)
        clean_name = re.sub(r"[^\w\s.-]", "_", clean_name).strip()
        if not clean_name or clean_name == ".pdf":
            clean_name = f"document_{uuid.uuid4().hex[:8]}.pdf"

        return clean_name

    def extract_text_pages(self, file_path: Path) -> List[Dict[str, Any]]:
        """
        Extracts text and structured tables from each page.
        Converts PDF tables into clean 'Key: Value' / 'Header: Cell' lines in reading order
        and removes redundant whitespace and blank lines.
        """
        pages_data = []

        # Primary extraction using PyMuPDF (fitz) with table-aware layout cleanup
        try:
            import fitz
            doc = fitz.open(str(file_path))
            for page_idx in range(len(doc)):
                page = doc[page_idx]
                raw_text = self._extract_page_with_tables(page)
                cleaned = self._clean_text(raw_text)
                pages_data.append({
                    "page_number": page_idx + 1,
                    "text": cleaned,
                    "is_empty": len(cleaned) == 0
                })
            doc.close()
            return pages_data
        except Exception as fitz_err:
            logger.warning(f"PyMuPDF extraction failed: {fitz_err}. Falling back to pypdf...")

        # Fallback extraction using pypdf
        try:
            import pypdf
            reader = pypdf.PdfReader(str(file_path))
            for page_idx, page in enumerate(reader.pages):
                text = page.extract_text() or ""
                cleaned = self._clean_text(text)
                pages_data.append({
                    "page_number": page_idx + 1,
                    "text": cleaned,
                    "is_empty": len(cleaned) == 0
                })
            return pages_data
        except Exception as pypdf_err:
            raise HTTPException(
                status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
                detail=f"Unable to read or parse PDF contents: {pypdf_err}"
            )

    @staticmethod
    def _extract_page_with_tables(page) -> str:
        """Extracts page text with tables formatted as clean single-line rows in vertical reading order."""
        try:
            tabs = page.find_tables()
            tables = list(tabs.tables) if tabs and tabs.tables else []
        except Exception:
            tables = []

        if not tables:
            return page.get_text("text") or ""

        table_rects = [t.bbox for t in tables]
        elements: List[Tuple[float, str]] = []

        # 1. Add formatted tables
        for tab in tables:
            rows = tab.extract() or []
            clean_rows = []
            for r in rows:
                cells = [re.sub(r"\s+", " ", str(c or "")).strip() for c in r]
                if any(cells):
                    clean_rows.append(cells)
            if not clean_rows:
                continue

            headers = clean_rows[0]
            data_rows = clean_rows[1:] if len(clean_rows) > 1 else []
            formatted_lines = []
            if len(headers) == 2 and data_rows:
                for row in data_rows:
                    left = row[0] if len(row) > 0 else ""
                    right = row[1] if len(row) > 1 else ""
                    if left and right:
                        formatted_lines.append(f"- {left}: {right}")
                    elif left or right:
                        formatted_lines.append(f"- {left or right}")
            elif data_rows:
                for row in data_rows:
                    pairs = [
                        f"{headers[i] if i < len(headers) and headers[i] else f'Col{i+1}'}: {val}"
                        for i, val in enumerate(row)
                        if val
                    ]
                    if pairs:
                        formatted_lines.append("- " + " | ".join(pairs))
            else:
                formatted_lines.append(" | ".join(c for c in headers if c))

            if formatted_lines:
                elements.append((tab.bbox[1], "\n".join(formatted_lines)))

        # 2. Add non-table text blocks
        for blk in page.get_text("blocks") or []:
            if len(blk) < 5:
                continue
            bx0, by0, bx1, by1, btext = blk[0], blk[1], blk[2], blk[3], blk[4]
            cx, cy = (bx0 + bx1) / 2.0, (by0 + by1) / 2.0
            in_table = any(
                tx0 - 2 <= cx <= tx1 + 2 and ty0 - 2 <= cy <= ty1 + 2
                for (tx0, ty0, tx1, ty1) in table_rects
            )
            if not in_table and str(btext).strip():
                elements.append((by0, str(btext).strip()))

        elements.sort(key=lambda item: item[0])
        return "\n\n".join(text for _, text in elements)

    def _clean_text(self, text: str) -> str:
        """Cleans extracted text: strips control chars, blank space, and standalone page numbers."""
        if not text:
            return ""
        # Remove null bytes and non-printable control characters (except newline, tab)
        text = re.sub(r"[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]", "", text)
        lines = []
        for raw_line in text.splitlines():
            line = re.sub(r"[ \t]+", " ", raw_line).strip()
            # Drop standalone page number lines like "1", "Page 2", "2 / 7"
            if re.fullmatch(r"(?:page\s*)?\d+(?:\s*/\s*\d+)?", line, flags=re.IGNORECASE):
                continue
            lines.append(line)
        cleaned = "\n".join(lines)
        # Normalize excessive newlines (keep max 2 for paragraph separation)
        cleaned = re.sub(r"\n{3,}", "\n\n", cleaned)
        return cleaned.strip()

    def chunk_text(
        self,
        text: str,
        page_number: int,
        document_id: str,
        document_name: str,
        crop: Optional[str] = None,
        topic: Optional[str] = None,
        source_sha256: Optional[str] = None
    ) -> List[Dict[str, Any]]:
        """
        Splits text into chunks of maximum size `self.chunk_size` with strictly `self.chunk_overlap = 20`.
        Preserves sentence boundaries where possible.
        """
        if not text or len(text.strip()) == 0:
            return []

        chunks = []
        start = 0
        text_len = len(text)
        chunk_idx = 0

        while start < text_len:
            end = start + self.chunk_size

            if end >= text_len:
                chunk_str = text[start:].strip()
                if chunk_str:
                    heading = self._extract_nearest_heading(text[:start] + "\n" + chunk_str)
                    contextual_text = self._format_contextual_chunk(chunk_str, crop, heading)
                    chunk_id = f"chunk_{document_id}_p{page_number}_{chunk_idx}"
                    chunks.append({
                        "chunk_id": chunk_id,
                        "text": contextual_text,
                        "metadata": {
                            "document_id": document_id,
                            "document_name": document_name,
                            "page_number": page_number,
                            "chunk_id": chunk_id,
                            "chunk_index": chunk_idx,
                            "source": document_name,
                            "crop": crop,
                            "topic": topic,
                            "source_sha256": source_sha256,
                            "created_at": datetime.datetime.utcnow().isoformat()
                        }
                    })
                break

            # Try to break on paragraph or sentence boundary near end
            window = text[start:end]
            split_pos = -1
            for separator in ["\n\n", "\n", ". ", "। ", "? ", "! "]:
                last_sep = window.rfind(separator)
                if last_sep != -1 and last_sep > self.chunk_size * 0.4:
                    split_pos = start + last_sep + len(separator)
                    break

            if split_pos == -1:
                # If no sentence break, break on last whitespace
                last_space = window.rfind(" ")
                if last_space != -1 and last_space > self.chunk_size * 0.4:
                    split_pos = start + last_space + 1
                else:
                    split_pos = end

            chunk_str = text[start:split_pos].strip()
            if chunk_str:
                heading = self._extract_nearest_heading(text[:start] + "\n" + chunk_str)
                contextual_text = self._format_contextual_chunk(chunk_str, crop, heading)
                chunk_id = f"chunk_{document_id}_p{page_number}_{chunk_idx}"
                chunks.append({
                    "chunk_id": chunk_id,
                    "text": contextual_text,
                    "metadata": {
                        "document_id": document_id,
                        "document_name": document_name,
                        "page_number": page_number,
                        "chunk_id": chunk_id,
                        "chunk_index": chunk_idx,
                        "source": document_name,
                        "crop": crop,
                        "topic": topic,
                        "source_sha256": source_sha256,
                        "created_at": datetime.datetime.utcnow().isoformat()
                    }
                })
                chunk_idx += 1

            # Advance by step size (chunk_length - chunk_overlap)
            actual_chunk_len = split_pos - start
            step = max(actual_chunk_len - self.chunk_overlap, 1)
            start += step

        return chunks

    @staticmethod
    def _extract_nearest_heading(text_slice: str) -> str:
        """Finds the most recent section/disease heading in text_slice."""
        for raw_line in reversed(text_slice.splitlines()):
            line = raw_line.strip()
            if not line or len(line) > 85 or line.startswith("- ") or line.startswith("["):
                continue
            if re.match(r"^\d+(?:\.\d+)?\s+[A-Za-z]", line):
                return line
            if not line.endswith((".", ":", ";")) and len(line.split()) <= 10:
                if line.isupper() or line.istitle():
                    return line
        return ""

    @staticmethod
    def _format_contextual_chunk(chunk_str: str, crop: Optional[str], heading: str) -> str:
        """Prefixes chunk text with a contextual [Crop | Section] header if not already present."""
        if chunk_str.startswith("[") and "]" in chunk_str.splitlines()[0]:
            return chunk_str
        parts = [p for p in [crop, heading] if p]
        if not parts:
            return chunk_str
        return f"[{' | '.join(parts)}]\n{chunk_str}"

    def process_and_index_pdf(
        self,
        file: UploadFile,
        db: Session,
        user_id: Optional[int] = None,
        crop: Optional[str] = None,
        topic: Optional[str] = None
    ) -> Dict[str, Any]:
        """
        Executes complete ingestion pipeline for an uploaded PDF.
        """
        try:
            content = file.file.read()
        except Exception as e:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Failed to read file payload: {e}"
            )

        safe_filename = self.validate_pdf(content, file.filename or "document.pdf")
        source_sha256 = hashlib.sha256(content).hexdigest()
        doc_id = str(uuid.uuid4())
        saved_path = self.docs_dir / f"{doc_id}_{safe_filename}"

        # Write to disk securely
        with open(saved_path, "wb") as f:
            f.write(content)

        # Create database record
        doc_record = DocumentRecord(
            document_id=doc_id,
            document_name=safe_filename,
            file_path=str(saved_path),
            file_size_bytes=len(content),
            status="processing",
            crop=crop.capitalize() if crop else None,
            topic=topic,
            uploaded_by_user_id=user_id,
            created_at=datetime.datetime.utcnow()
        )
        db.add(doc_record)
        db.commit()

        try:
            # Extract text per page
            pages = self.extract_text_pages(saved_path)
            total_pages = len(pages)
            doc_record.page_count = total_pages

            all_chunks = []
            empty_pages_count = 0

            for p in pages:
                if p["is_empty"]:
                    empty_pages_count += 1
                    continue
                p_chunks = self.chunk_text(
                    text=p["text"],
                    page_number=p["page_number"],
                    document_id=doc_id,
                    document_name=safe_filename,
                    crop=doc_record.crop,
                    topic=topic,
                    source_sha256=source_sha256
                )
                all_chunks.extend(p_chunks)

            if len(all_chunks) == 0:
                doc_record.status = "completed"
                doc_record.chunk_count = 0
                doc_record.error_message = f"Document contains {total_pages} page(s) but no extractable text."
                db.commit()
                return {
                    "document_id": doc_id,
                    "filename": safe_filename,
                    "pages": total_pages,
                    "chunks": 0,
                    "status": "completed",
                    "message": "Document uploaded successfully, but no extractable text was found on any page."
                }

            # Generate multilingual embeddings
            chunk_texts = [c["text"] for c in all_chunks]
            embeddings = self.embedding_service.embed_texts(chunk_texts)

            # Store in ChromaDB and update FAISS index
            indexed_count = self.vector_store.add_chunks(all_chunks, embeddings)

            doc_record.chunk_count = indexed_count
            doc_record.status = "completed"
            db.commit()

            logger.info(
                f"Successfully ingested '{safe_filename}' (ID: {doc_id}): "
                f"{total_pages} pages ({empty_pages_count} empty), {indexed_count} chunks indexed."
            )

            return {
                "document_id": doc_id,
                "filename": safe_filename,
                "pages": total_pages,
                "chunks": indexed_count,
                "status": "completed",
                "message": f"Successfully indexed {indexed_count} chunks across {total_pages} pages."
            }

        except Exception as e:
            logger.error(f"Error processing PDF '{safe_filename}': {e}", exc_info=True)
            doc_record.status = "failed"
            doc_record.error_message = str(e)
            db.commit()
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail=f"Failed to process and index PDF: {str(e)}"
            )

    def delete_document(self, document_id: str, db: Session) -> bool:
        """
        Deletes a document from disk, database, ChromaDB, and FAISS index.
        """
        doc = db.query(DocumentRecord).filter(DocumentRecord.document_id == document_id).first()
        if not doc:
            return False

        # 1. Delete vectors from ChromaDB and FAISS
        self.vector_store.delete_document(document_id)

        # 2. Delete file from disk
        if doc.file_path and os.path.exists(doc.file_path):
            try:
                os.remove(doc.file_path)
            except Exception as e:
                logger.warning(f"Failed to remove file from disk: {e}")

        # 3. Delete database record
        db.delete(doc)
        db.commit()
        return True
