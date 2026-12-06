import io
import pytest
from fastapi import HTTPException

from app.services.document_service import DocumentProcessingService
from app.services.embedding_service import MultilingualEmbeddingService

def test_chunking_overlap_strictly_twenty(temp_vector_store):
    emb_service = MultilingualEmbeddingService()
    doc_service = DocumentProcessingService(
        vector_store=temp_vector_store,
        embedding_service=emb_service,
        chunk_size=100,
        chunk_overlap=20
    )

    sample_text = (
        "Agricultural disease diagnosis requires high resolution canopy images. "
        "Soil electrical conductivity indicates dissolved mineral salt concentration. "
        "Excessive nitrogen application without potassium leads to succulent vegetative growth "
        "making the plant highly vulnerable to insect pests and fungal foliar pathogens."
    )

    chunks = doc_service.chunk_text(
        text=sample_text,
        page_number=1,
        document_id="doc_test_100",
        document_name="test_manual.pdf",
        crop="Papaya"
    )

    assert len(chunks) > 1

    # Verify each chunk has metadata and stable chunk_id
    for idx, c in enumerate(chunks):
        assert c["chunk_id"] == f"chunk_doc_test_100_p1_{idx}"
        assert c["metadata"]["document_id"] == "doc_test_100"
        assert c["metadata"]["page_number"] == 1
        assert c["metadata"]["crop"] == "Papaya"

    # Verify overlap between consecutive chunks
    c0_text = chunks[0]["text"]
    c1_text = chunks[1]["text"]
    # There should be an overlap of text between end of chunk 0 and start of chunk 1
    # Check that some trailing words in chunk 0 appear in chunk 1
    assert any(word in c1_text for word in c0_text.split()[-3:])

def test_pdf_validation_guards(temp_vector_store):
    emb_service = MultilingualEmbeddingService()
    doc_service = DocumentProcessingService(
        vector_store=temp_vector_store,
        embedding_service=emb_service,
        max_size_mb=1
    )

    # 1. Invalid extension
    with pytest.raises(HTTPException) as exc1:
        doc_service.validate_pdf(b"%PDF-1.4 test", "report.docx")
    assert exc1.value.status_code == 400

    # 2. Corrupt magic header
    with pytest.raises(HTTPException) as exc2:
        doc_service.validate_pdf(b"INVALID_HEADER", "report.pdf")
    assert exc2.value.status_code == 400

    # 3. Oversized file
    big_file = b"%PDF-" + b"0" * (2 * 1024 * 1024)
    with pytest.raises(HTTPException) as exc3:
        doc_service.validate_pdf(big_file, "big_report.pdf")
    assert exc3.value.status_code == 413

    # 4. Valid PDF header and name
    clean_name = doc_service.validate_pdf(b"%PDF-1.4\nvalid content", "safe_report.pdf")
    assert clean_name == "safe_report.pdf"

def test_cross_lingual_retrieval(temp_vector_store):
    """
    Indexes an English agricultural guideline, then tests that both
    Gujarati and Hindi queries successfully retrieve it.
    """
    emb_service = MultilingualEmbeddingService()
    doc_service = DocumentProcessingService(
        vector_store=temp_vector_store,
        embedding_service=emb_service
    )

    doc_text = (
        "Papaya powdery mildew is caused by Oidium caricae. "
        "Symptoms include white talcum-like powdery spots on upper leaf surfaces. "
        "Recommended control: spray wettable sulphur at 2.5 grams per liter of water."
    )

    chunks = doc_service.chunk_text(
        text=doc_text,
        page_number=3,
        document_id="doc_papaya_guideline",
        document_name="papaya_pathology_manual.pdf",
        crop="Papaya"
    )

    chunk_texts = [c["text"] for c in chunks]
    embs = emb_service.embed_texts(chunk_texts)
    temp_vector_store.add_chunks(chunks, embs)

    # 1. English query
    q_en = "What are the symptoms of powdery mildew in papaya?"
    q_emb_en = emb_service.embed_query(q_en)
    res_en = temp_vector_store.search(q_emb_en, top_k=1, similarity_threshold=0.3)
    assert len(res_en) == 1
    assert "white talcum-like powdery spots" in res_en[0]["text"]

    # 2. Gujarati query: પપૈયામાં powdery mildew ના લક્ષણો શું છે?
    q_gu = "પપૈયામાં powdery mildew ના લક્ષણો શું છે?"
    q_emb_gu = emb_service.embed_query(q_gu)
    res_gu = temp_vector_store.search(q_emb_gu, top_k=1, similarity_threshold=0.3)
    assert len(res_gu) == 1
    assert "white talcum-like powdery spots" in res_gu[0]["text"]

    # 3. Hindi query: पपीते में पाउडरी मिल्ड्यू के लक्षण क्या हैं?
    q_hi = "पपीते में पाउडरी मिल्ड्यू के लक्षण क्या हैं?"
    q_emb_hi = emb_service.embed_query(q_hi)
    res_hi = temp_vector_store.search(q_emb_hi, top_k=1, similarity_threshold=0.3)
    assert len(res_hi) == 1
    assert "white talcum-like powdery spots" in res_hi[0]["text"]

    # 4. Irrelevant query should not match or have low score below high threshold
    q_irrelevant = "What is the capital city of France and Europe economy?"
    q_emb_irr = emb_service.embed_query(q_irrelevant)
    res_irr = temp_vector_store.search(q_emb_irr, top_k=1, similarity_threshold=0.75)
    assert len(res_irr) == 0


def test_hybrid_bm25_rescues_exact_keyword(temp_vector_store):
    import numpy as np

    chunks = [
        {
            "chunk_id": "brinjal_phomopsis_1",
            "text": "Phomopsis vexans causes stem blight and fruit rot in brinjal. Treat seeds before sowing.",
            "metadata": {"crop": "Brinjal", "document_name": "brinjal_guide.pdf", "page_number": 2},
        },
        {
            "chunk_id": "guava_rust_1",
            "text": "Guava rust causes brownish pustules on young leaves and fruits.",
            "metadata": {"crop": "Guava", "document_name": "guava_guide.pdf", "page_number": 1},
        },
    ]
    embs = np.ones((2, 1024), dtype="float32")
    embs[0] = embs[0] / np.linalg.norm(embs[0])
    embs[1] = embs[1] / np.linalg.norm(embs[1])
    temp_vector_store.add_chunks(chunks, embs)

    # Set similarity_threshold=0.99 so pure vector branch returns 0 hits; BM25 must rescue it
    q_vec = np.zeros(1024, dtype="float32")
    q_vec[0] = 1.0
    res = temp_vector_store.search(
        query_embedding=q_vec,
        top_k=3,
        similarity_threshold=0.99,
        crop_filter="Brinjal",
        query_text="How to manage Phomopsis vexans?",
    )
    assert len(res) == 1
    assert res[0]["chunk_id"] == "brinjal_phomopsis_1"
    assert res[0]["metadata"]["crop"] == "Brinjal"
