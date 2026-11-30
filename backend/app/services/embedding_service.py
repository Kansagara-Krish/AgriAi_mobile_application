import os
import logging
from typing import List, Union
import numpy as np

# Ensure HuggingFace does not unnecessarily trigger TensorFlow inspection
os.environ["USE_TF"] = "0"
os.environ["USE_TORCH"] = "1"
os.environ["TF_CPP_MIN_LOG_LEVEL"] = "3"

from app.core.config import settings

logger = logging.getLogger("agriai.embedding")

class MultilingualEmbeddingService:
    """
    Singleton service wrapping Horizon-Labs/multilingual-embedding-small.
    Generates 1024-dimensional normalized vector embeddings supporting
    English, Gujarati, and Hindi cross-lingual retrieval.
    """

    DIMENSION = 1024
    _cached_model = None
    _cached_model_name = None

    def __init__(self, model_name: str = settings.EMBEDDING_MODEL):
        self.model_name = model_name
        self.model = None
        self.is_loaded = False
        self._load_model()

    def _load_model(self):
        if MultilingualEmbeddingService._cached_model is not None and MultilingualEmbeddingService._cached_model_name == self.model_name:
            self.model = MultilingualEmbeddingService._cached_model
            self.is_loaded = True
            return

        try:
            from sentence_transformers import SentenceTransformer
            logger.info(f"Loading multilingual embedding model: {self.model_name}...")
            MultilingualEmbeddingService._cached_model = SentenceTransformer(self.model_name)
            MultilingualEmbeddingService._cached_model_name = self.model_name
            self.model = MultilingualEmbeddingService._cached_model
            self.is_loaded = True
            logger.info(f"Multilingual embedding model '{self.model_name}' loaded successfully.")
        except Exception as e:
            logger.error(f"Failed to load SentenceTransformer model '{self.model_name}': {e}")
            logger.warning("Initializing fallback hash-based pseudo-embeddings for test mode.")
            self.is_loaded = False

    def embed_texts(self, texts: List[str]) -> np.ndarray:
        """
        Generates normalized embeddings for a list of document chunks.
        
        Returns:
            np.ndarray of shape (len(texts), 1024), dtype float32.
        """
        if not texts:
            return np.empty((0, self.DIMENSION), dtype="float32")

        if self.is_loaded and self.model is not None:
            embs = self.model.encode(texts, normalize_embeddings=True, show_progress_bar=False)
            return np.array(embs, dtype="float32")

        # Deterministic fallback pseudo-embeddings for tests without internet/weights
        return self._generate_fallback_embeddings(texts)

    def embed_query(self, query: str) -> np.ndarray:
        """
        Generates normalized embedding for a single user query.
        
        Returns:
            1D np.ndarray of shape (1024,), dtype float32.
        """
        return self.embed_texts([query])[0]

    def _generate_fallback_embeddings(self, texts: List[str]) -> np.ndarray:
        """Generates deterministic unit-normalized pseudo-embeddings for fallback testing."""
        embs = []
        for text in texts:
            import hashlib
            seed = int(hashlib.md5(text.encode("utf-8")).hexdigest()[:8], 16)
            rng = np.random.default_rng(seed)
            vec = rng.standard_normal(self.DIMENSION).astype("float32")
            norm = np.linalg.norm(vec)
            if norm > 0:
                vec /= norm
            embs.append(vec)
        return np.array(embs, dtype="float32")
