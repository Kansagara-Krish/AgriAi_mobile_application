# AgriAI Chatbot — OpenAI Integration & Verification Report

**Date:** 2026-12-01  
**Active LLM:** OpenAI `gpt-4o` (`LLM_MODEL_TYPE="openai"`)  
**Embedding Model:** `Horizon-Labs/multilingual-embedding-small` (1024-dim normalized)  
**Vector Store:** ChromaDB (canonical persistent store) + FAISS `IndexFlatIP` (fast similarity search)

---

## 1. Configuration Summary

- **Environment (`backend/.env`):** Configured `LLM_MODEL_TYPE="openai"`, `OPENAI_MODEL="gpt-4o"`, and `OPENAI_API_KEY` (kept out of git via `.gitignore`).
- **Template (`backend/.env.example`) & Settings (`backend/app/core/config.py`):** Added `OPENAI_API_KEY` and `OPENAI_MODEL` settings while preserving `qwen3`, `transformers`, `gguf`, and `grounded_rule_engine` fallback modes.
- **LLM Service (`backend/app/services/llm_service.py`):**
  - Added OpenAI chat completions integration (`_build_openai_messages`) enforcing the AgriAI system prompt, target language (`en`, `gu`, `hi`), multi-turn history window, and verified diagnosis/RAG context.
  - All responses pass through `validate_response(...)` so active safety warnings (Salinity Lockout, Low Confidence `< 70%`, Crop Mismatch) are never omitted or contradicted.
  - Automatic fallback to `_synthesize_grounded_response(...)` if the OpenAI API is unreachable.

---

## 2. Test Cases Verified (`backend/tests/test_openai_chatbot.py`)

Command: `pytest tests/test_openai_chatbot.py -v` — **4 / 4 PASSED (9.05s)**

| Test Case | Purpose | Result |
|---|---|---|
| `test_openai_diagnosis_multilingual_grounding` | Verifies `gpt-4o` explains `Papaya_Powdery_Mildew` (89.4% confidence) accurately in **English**, **Gujarati**, and **Hindi** | **PASSED** |
| `test_openai_salinity_lockout_and_low_confidence_guardrails` | Verifies `gpt-4o` respects `SALINITY / ALKALINITY LOCKOUT` (EC = 2650 µS/cm, pH = 8.4), blocks chemical NPK/Urea, recommends Gypsum/Leaching, and preserves low-confidence warning | **PASSED** |
| `test_openai_rag_context_grounding` | Verifies `gpt-4o` answers strictly from retrieved RAG chunks (`Mancozeb 75% WP @ 2.5g/L` for Cumin Blight) | **PASSED** |
| `test_openai_ungrounded_question_refusal` | Verifies `gpt-4o` declines out-of-scope queries (e.g., stock prices) when no AgriAI or RAG context exists | **PASSED** |

---

## 3. Ready for PDF RAG Ingestion

The RAG pipeline is ready for your agricultural PDF:
- **Upload Endpoint:** `POST /api/documents/upload` (supports `crop` and `topic` metadata)
- **Chunking:** `CHUNK_SIZE = 500`, `CHUNK_OVERLAP = 20`
- **Cross-lingual Retrieval:** English, Gujarati, and Hindi queries retrieve relevant chunks via `Horizon-Labs/multilingual-embedding-small` + FAISS/ChromaDB and are synthesized by `gpt-4o`.
