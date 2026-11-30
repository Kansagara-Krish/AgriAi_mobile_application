import pytest
import numpy as np
import shutil
import tempfile
from pathlib import Path

from app.services.vector_store_service import VectorStoreService

def test_empty_index_search(temp_vector_store):
    assert temp_vector_store.count() == 0
    q = np.random.randn(1024).astype("float32")
    results = temp_vector_store.search(q, top_k=5)
    assert len(results) == 0

def test_add_and_search_document(temp_vector_store):
    dim = 1024
    chunks = [
        {
            "chunk_id": "chunk_doc1_p1_0",
            "text": "Papaya leaf disease powdery mildew symptoms include white fungal coating.",
            "metadata": {"document_id": "doc_1", "page_number": 1, "crop": "Papaya"}
        },
        {
            "chunk_id": "chunk_doc1_p1_1",
            "text": "Cotton and Castor bacterial blight symptoms and management.",
            "metadata": {"document_id": "doc_1", "page_number": 1, "crop": "Castor"}
        }
    ]
    # Synthetic vectors
    v1 = np.ones(dim, dtype="float32")
    v2 = -np.ones(dim, dtype="float32")
    embs = np.vstack([v1, v2])

    added = temp_vector_store.add_chunks(chunks, embs)
    assert added == 2
    assert temp_vector_store.count() == 2

    # Query matching v1
    res = temp_vector_store.search(v1, top_k=2, similarity_threshold=0.5)
    assert len(res) >= 1
    assert res[0]["chunk_id"] == "chunk_doc1_p1_0"
    assert "powdery mildew" in res[0]["text"]
    assert res[0]["score"] > 0.99

def test_restart_persistence_and_sync():
    """Verifies that ChromaDB + FAISS retain state after full restart and re-load."""
    temp_dir = Path(tempfile.mkdtemp(prefix="test_persist_"))
    chroma_dir = temp_dir / "chroma"
    faiss_dir = temp_dir / "faiss"

    try:
        # Step 1: Create store and add records
        vs1 = VectorStoreService(chroma_path=chroma_dir, faiss_path=faiss_dir)
        dim = 1024
        chunks = [
            {
                "chunk_id": "chunk_pers_0",
                "text": "Guava canker control and copper oxychloride dosage.",
                "metadata": {"document_id": "doc_pers", "page_number": 1, "crop": "Guava"}
            }
        ]
        v = np.random.randn(1, dim).astype("float32")
        vs1.add_chunks(chunks, v)
        assert vs1.count() == 1

        # Step 2: Simulate restart by instantiating new service pointing to same directory
        vs2 = VectorStoreService(chroma_path=chroma_dir, faiss_path=faiss_dir)
        assert vs2.count() == 1

        # Search on restarted service
        res = vs2.search(v[0], top_k=1, similarity_threshold=0.5)
        assert len(res) == 1
        assert res[0]["chunk_id"] == "chunk_pers_0"
        assert "Guava canker" in res[0]["text"]

    finally:
        shutil.rmtree(temp_dir, ignore_errors=True)

def test_delete_document_and_resync():
    """Verifies deletion from ChromaDB and FAISS resynchronization."""
    temp_dir = Path(tempfile.mkdtemp(prefix="test_del_"))
    chroma_dir = temp_dir / "chroma"
    faiss_dir = temp_dir / "faiss"

    try:
        vs = VectorStoreService(chroma_path=chroma_dir, faiss_path=faiss_dir)
        dim = 1024
        chunks_doc1 = [
            {
                "chunk_id": "chunk_d1_0",
                "text": "Document 1 content on Cumin blight.",
                "metadata": {"document_id": "doc_1", "page_number": 1, "crop": "Cumin"}
            }
        ]
        chunks_doc2 = [
            {
                "chunk_id": "chunk_d2_0",
                "text": "Document 2 content on Brinjal wilt.",
                "metadata": {"document_id": "doc_2", "page_number": 1, "crop": "Brinjal"}
            }
        ]

        vs.add_chunks(chunks_doc1, np.random.randn(1, dim).astype("float32"))
        vs.add_chunks(chunks_doc2, np.random.randn(1, dim).astype("float32"))
        assert vs.count() == 2

        # Delete doc_1
        deleted = vs.delete_document("doc_1")
        assert deleted == 1
        assert vs.count() == 1

        # Verify only doc_2 remains in FAISS and Chroma
        all_res = vs.collection.get()
        assert all_res["ids"] == ["chunk_d2_0"]

    finally:
        shutil.rmtree(temp_dir, ignore_errors=True)

def test_reupload_same_document():
    temp_dir = Path(tempfile.mkdtemp(prefix="test_reup_"))
    chroma_dir = temp_dir / "chroma"
    faiss_dir = temp_dir / "faiss"

    try:
        vs = VectorStoreService(chroma_path=chroma_dir, faiss_path=faiss_dir)
        dim = 1024
        chunks = [
            {
                "chunk_id": "chunk_same_0",
                "text": "Initial text of document.",
                "metadata": {"document_id": "doc_same", "page_number": 1}
            }
        ]
        vs.add_chunks(chunks, np.random.randn(1, dim).astype("float32"))
        assert vs.count() == 1

        # Delete old and upload updated version
        vs.delete_document("doc_same")
        assert vs.count() == 0

        chunks_v2 = [
            {
                "chunk_id": "chunk_same_0",
                "text": "Updated text of document.",
                "metadata": {"document_id": "doc_same", "page_number": 1}
            }
        ]
        vs.add_chunks(chunks_v2, np.random.randn(1, dim).astype("float32"))
        assert vs.count() == 1

    finally:
        shutil.rmtree(temp_dir, ignore_errors=True)
