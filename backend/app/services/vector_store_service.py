import os
os.environ.setdefault("KMP_DUPLICATE_LIB_OK", "TRUE")
import json
import logging
from pathlib import Path
from typing import List, Dict, Any, Optional, Tuple
import numpy as np
import faiss
import chromadb

from app.core.config import settings

logger = logging.getLogger("agriai.vector_store")

class VectorStoreService:
    """
    Hybrid Vector Store maintaining synchronized ChromaDB and FAISS layers.
    
    Architecture & Synchronization Logic:
      - ChromaDB: Serves as the persistent canonical storage of chunk texts, 
        embeddings, and rich metadata.
      - FAISS: Serves as the ultra-fast in-memory/on-disk vector search engine
        using IndexFlatIP (Inner Product = Cosine Similarity for normalized vectors).
      - Stable ID Mapping: Vector position `i` in FAISS strictly maps to 
        a stable UUID-based `chunk_id` stored in `id_map.json`.
      - On document ingestion: Chunks and embeddings are added to ChromaDB, 
        FAISS is incrementally updated with the new vectors, and index is persisted.
      - On document deletion: Chunks are deleted from ChromaDB by document_id,
        and FAISS index is cleanly re-indexed from remaining ChromaDB vectors,
        guaranteeing zero index drift or orphaned entries.
      - On backend restart: Both stores are loaded. If FAISS is missing or desynchronized,
        it automatically reconstructs its index from ChromaDB canonical records.
    """

    COLLECTION_NAME = "agriai_knowledge_base"
    DIMENSION = 1024  # Matches Horizon-Labs/multilingual-embedding-small

    def __init__(self, chroma_path: Optional[Path] = None, faiss_path: Optional[Path] = None):
        self.chroma_path = chroma_path or settings.CHROMA_PATH
        self.faiss_path = faiss_path or settings.FAISS_PATH
        self.faiss_index_file = self.faiss_path / "index.faiss"
        self.faiss_map_file = self.faiss_path / "id_map.json"

        # Ensure directories exist
        self.chroma_path.mkdir(parents=True, exist_ok=True)
        self.faiss_path.mkdir(parents=True, exist_ok=True)

        # Initialize ChromaDB client and collection
        self.chroma_client = chromadb.PersistentClient(path=str(self.chroma_path))
        self.collection = self.chroma_client.get_or_create_collection(
            name=self.COLLECTION_NAME,
            metadata={"hnsw:space": "cosine"}
        )

        # FAISS state
        self.faiss_index: Optional[faiss.IndexFlatIP] = None
        self.id_list: List[str] = []  # Index in list == FAISS vector position

        # Load and synchronize
        self._initialize_and_sync()

    def _initialize_and_sync(self):
        """Loads FAISS index from disk or rebuilds it from ChromaDB if missing/desynced."""
        chroma_count = self.collection.count()
        logger.info(f"ChromaDB collection '{self.COLLECTION_NAME}' has {chroma_count} chunks.")

        if self.faiss_index_file.exists() and self.faiss_map_file.exists():
            try:
                self.faiss_index = faiss.read_index(str(self.faiss_index_file))
                with open(self.faiss_map_file, "r", encoding="utf-8") as f:
                    self.id_list = json.load(f)

                if self.faiss_index.ntotal == len(self.id_list) == chroma_count:
                    logger.info(f"FAISS index loaded cleanly with {self.faiss_index.ntotal} vectors in sync with ChromaDB.")
                    return
                else:
                    logger.warning(
                        f"FAISS sync mismatch: FAISS ntotal={self.faiss_index.ntotal}, "
                        f"id_list={len(self.id_list)}, ChromaDB={chroma_count}. Triggering re-index."
                    )
            except Exception as e:
                logger.error(f"Failed to load existing FAISS index: {e}. Rebuilding...")

        # Rebuild or initialize empty
        if chroma_count > 0:
            self._rebuild_faiss_from_chroma()
        else:
            self._init_empty_faiss()

    def _init_empty_faiss(self):
        """Initializes a fresh, empty FAISS IndexFlatIP."""
        self.faiss_index = faiss.IndexFlatIP(self.DIMENSION)
        self.id_list = []
        self._save_faiss()

    def _save_faiss(self):
        """Persists current FAISS index and chunk ID map to disk."""
        if self.faiss_index is not None:
            faiss.write_index(self.faiss_index, str(self.faiss_index_file))
            with open(self.faiss_map_file, "w", encoding="utf-8") as f:
                json.dump(self.id_list, f, indent=2)

    def _rebuild_faiss_from_chroma(self):
        """Reconstructs the FAISS index directly from ChromaDB canonical embeddings."""
        logger.info("Rebuilding FAISS index from ChromaDB...")
        chroma_data = self.collection.get(include=["embeddings"])
        ids = chroma_data.get("ids", [])
        embeddings = chroma_data.get("embeddings")

        self.faiss_index = faiss.IndexFlatIP(self.DIMENSION)
        self.id_list = []

        if ids and embeddings is not None and len(embeddings) > 0:
            emb_arr = np.array(embeddings, dtype="float32")
            faiss.normalize_L2(emb_arr)
            self.faiss_index.add(emb_arr)
            self.id_list = list(ids)

        self._save_faiss()
        logger.info(f"FAISS index successfully rebuilt with {self.faiss_index.ntotal} vectors.")

    def add_chunks(self, chunks: List[Dict[str, Any]], embeddings: np.ndarray) -> int:
        """
        Atomically adds document chunks and embeddings to both ChromaDB and FAISS.
        
        Args:
            chunks: List of dictionaries containing at least:
                    - chunk_id: str
                    - text: str
                    - metadata: Dict[str, Any]
            embeddings: 2D numpy array of shape (N, 1024), float32.
            
        Returns:
            Number of chunks successfully indexed.
        """
        if not chunks or len(chunks) == 0:
            return 0

        num_chunks = len(chunks)
        if embeddings.shape[0] != num_chunks:
            raise ValueError(f"Mismatch: {num_chunks} chunks but embeddings has shape {embeddings.shape}")

        # Ensure float32 normalized
        emb_matrix = np.ascontiguousarray(embeddings, dtype="float32")
        faiss.normalize_L2(emb_matrix)

        ids = [c["chunk_id"] for c in chunks]
        texts = [c["text"] for c in chunks]
        metadatas = []

        for c in chunks:
            meta = dict(c.get("metadata", {}))
            meta["chunk_id"] = c["chunk_id"]
            # Ensure all values are primitives for ChromaDB
            clean_meta = {}
            for k, v in meta.items():
                if v is None:
                    continue
                if isinstance(v, (str, int, float, bool)):
                    clean_meta[k] = v
                else:
                    clean_meta[k] = str(v)
            metadatas.append(clean_meta)

        # 1. Add to ChromaDB
        self.collection.add(
            ids=ids,
            embeddings=emb_matrix.tolist(),
            documents=texts,
            metadatas=metadatas
        )

        # 2. Add to FAISS index
        self.faiss_index.add(emb_matrix)
        self.id_list.extend(ids)

        # 3. Save FAISS to disk
        self._save_faiss()

        logger.info(f"Added {num_chunks} chunks to ChromaDB & FAISS. Total count: {self.faiss_index.ntotal}")
        return num_chunks

    def search(
        self,
        query_embedding: np.ndarray,
        top_k: int = 5,
        similarity_threshold: float = 0.35,
        crop_filter: Optional[str] = None,
        query_text: Optional[str] = None,
    ) -> List[Dict[str, Any]]:
        """
        Searches FAISS for top-k similar chunks, maps positions to chunk IDs,
        and retrieves corresponding metadata and texts from ChromaDB.
        
        Args:
            query_embedding: 1D or 2D array of query vector (dimension 1024).
            top_k: Maximum number of relevant chunks to retrieve.
            similarity_threshold: Minimum cosine similarity score.
            crop_filter: Optional crop name filter (e.g., "Papaya").
            
        Returns:
            List of result dicts sorted by relevance score descending.
        """
        if self.faiss_index is None or self.faiss_index.ntotal == 0:
            return []

        q_vec = np.ascontiguousarray(query_embedding, dtype="float32")
        if q_vec.ndim == 1:
            q_vec = q_vec.reshape(1, -1)
        faiss.normalize_L2(q_vec)

        # Retrieve a larger pool when crop_filter is set so target-crop chunks are not crowded out
        pool_multiplier = 10 if crop_filter else 3
        search_k = min(max(top_k * pool_multiplier, 50 if crop_filter else top_k * 3), self.faiss_index.ntotal)
        scores, indices = self.faiss_index.search(q_vec, search_k)

        matched_scores = scores[0]
        matched_indices = indices[0]

        candidate_ids = []
        candidate_scores = {}
        for score, idx in zip(matched_scores, matched_indices):
            if idx < 0 or idx >= len(self.id_list):
                continue
            if score < similarity_threshold:
                continue
            chunk_id = self.id_list[idx]
            candidate_ids.append(chunk_id)
            candidate_scores[chunk_id] = float(score)

        if not candidate_ids:
            return []

        # Retrieve rich data from ChromaDB
        chroma_res = self.collection.get(
            ids=candidate_ids,
            include=["documents", "metadatas"]
        )

        results = []
        retrieved_ids = chroma_res.get("ids", [])
        retrieved_docs = chroma_res.get("documents", [])
        retrieved_metas = chroma_res.get("metadatas", [])

        # Optional lightweight hybrid lexical boost on candidates passing semantic threshold
        query_tokens = []
        if query_text:
            stop = {"what", "which", "when", "where", "with", "that", "this", "from", "for", "and", "the", "are", "how", "should", "mentioned", "discussed"}
            query_tokens = [t for t in query_text.lower().split() if len(t) > 3 and t not in stop]

        for cid, doc, meta in zip(retrieved_ids, retrieved_docs, retrieved_metas):
            # Apply crop filter if provided and present in metadata
            if crop_filter and meta:
                doc_crop = meta.get("crop")
                if doc_crop and doc_crop.lower() != crop_filter.lower():
                    continue

            base_score = candidate_scores.get(cid, 0.0)
            rank_score = base_score
            if query_tokens and doc:
                doc_lower = doc.lower()
                matches = sum(1 for tok in query_tokens if tok in doc_lower)
                rank_score += min(matches * 0.025, 0.15)

            results.append({
                "chunk_id": cid,
                "text": doc,
                "metadata": meta or {},
                "score": round(base_score, 4),
                "_rank_score": rank_score,
            })

        # Sort by hybrid rank score descending and deduplicate identical chunk text
        results.sort(key=lambda x: x["_rank_score"], reverse=True)
        deduped = []
        seen_texts = set()
        for item in results:
            item.pop("_rank_score", None)
            norm_text = (item.get("text") or "").strip()
            if norm_text and norm_text not in seen_texts:
                seen_texts.add(norm_text)
                deduped.append(item)
                if len(deduped) >= top_k:
                    break
        return deduped

    def delete_document(self, document_id: str) -> int:
        """
        Deletes all chunks belonging to a document from ChromaDB and
        resynchronizes the FAISS index cleanly.
        
        Returns:
            Number of chunks deleted.
        """
        # Find matching chunk IDs
        chroma_records = self.collection.get(
            where={"document_id": document_id},
            include=["metadatas"]
        )
        matching_ids = chroma_records.get("ids", [])
        if not matching_ids:
            return 0

        # Delete from ChromaDB
        self.collection.delete(ids=matching_ids)
        logger.info(f"Deleted {len(matching_ids)} chunks for document '{document_id}' from ChromaDB.")

        # Rebuild FAISS index from remaining ChromaDB records
        self._rebuild_faiss_from_chroma()
        return len(matching_ids)

    def count(self) -> int:
        """Returns total vector count in index."""
        return self.faiss_index.ntotal if self.faiss_index else 0

    def reset(self):
        """Clears all records from ChromaDB and resets FAISS."""
        try:
            self.chroma_client.delete_collection(self.COLLECTION_NAME)
        except Exception:
            pass
        self.collection = self.chroma_client.get_or_create_collection(
            name=self.COLLECTION_NAME,
            metadata={"hnsw:space": "cosine"}
        )
        self._init_empty_faiss()
