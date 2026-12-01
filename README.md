# AgriAI

AgriAI is a comprehensive, production-ready precision agriculture platform combining a Flutter mobile/web client with a high-performance FastAPI backend. It delivers crop leaf-disease classification, soil-health prediction, explainable AI (Grad-CAM & SHAP), an integrated agronomic recommendation engine, and a grounded multilingual conversational AI chatbot powered by Retrieval-Augmented Generation (RAG).

Supported crops include **Guava**, **Papaya**, **Brinjal**, **Castor**, and **Cumin**.

---

## Key Features

### 1. Leaf Disease Vision & Diagnosis
- **EfficientNetB0 CNN:** Deep learning classifier recognizing foliar infections across supported crops.
- **Grad-CAM Visual Explanations:** Saliency heatmaps highlighting the exact leaf areas and fungal patches driving model predictions.
- **Photo Input:** Camera capture or gallery selection via the Android photo picker without broad file-storage permissions.

### 2. Soil Health Prediction & Explainability
- **XGBoost Classifier:** Analyzes 23 physicochemical, nutrient, and spectral vegetation indices (pH, EC, N-P-K, LAI, C/N, micronutrients).
- **SHAP Feature Attribution:** TreeExplainer attributing exact impact scores to individual soil readings so farmers understand why soil is classified as Healthy or Unhealthy.

### 3. Multimodal Decision Engine & Lockout Rules
- Combines simultaneous or independent leaf and soil samples with an Agronomic Knowledge Base.
- **Salinity / Alkalinity Lockout Rule:** When soil EC > 2200 µS/cm or pH > 8.0, all chemical fertilizer recommendations are strictly blocked, and agricultural gypsum with leaching irrigation is prescribed.
- **Guardrails:** Flags low model confidence (< 70%), crop-variety mismatches, and unverified cross-plot sample pairings.

### 4. Grounded Multilingual Chatbot & RAG Knowledge Base
- **Local Embedding Engine:** `Horizon-Labs/multilingual-embedding-small` generates 1024-dimensional normalized vector embeddings supporting cross-lingual retrieval.
- **Synchronized Vector Store:** Dual-tier architecture using **ChromaDB** as the canonical persistent document store and **FAISS** (`IndexFlatIP`) for ultra-fast vector retrieval with automated restart rebuilds and cache-level deduplication.
- **Deterministic Chunking:** Document ingestion strictly enforces `chunk_overlap = 20` and `chunk_size = 500`.
- **Grounded Explainer Layer:** Supports OpenAI (`gpt-4o`), local Qwen3 (`transformers` / `gguf`), and a deterministic Grounded Rule Engine fallback to explain diagnosis records, Grad-CAM, SHAP, and PDFs without hallucinations or ungrounded prescriptions.
- **Multilingual Support:** Answers in the user's native language (**English**, **Gujarati**, **Hindi**) with automated Unicode script detection.

### 5. Authentication & Farmer Profile
- Secure Argon2 password hashing, JWT bearer tokens, profile management, and logout revocation.
- Dual-database support: Local SQLite default with seamless **MongoDB Atlas** integration and graceful fallback.
- Farmer profile tracks cultivated crops, land area, irrigation methods, and location (village, district, state).

### 6. Modern Flutter UI Architecture
- **Persistent Bottom Navigation:** Unified `MainNavigationShell` preserving page state across Dashboard, Leaf Vision, Advisory, and History with zero tab-switching reloads.
- **Animated Active Indicator:** Smooth, moving dock indicator for active tab transitions.
- **Adaptive Collapsible Header:** Scroll-driven responsive contraction/expansion with backend connectivity status indicator.

---

## RAG & AI Model Specifications

All RAG and LLM parameters are configured in `backend/app/core/config.py` and overridable via `backend/.env`:

| Parameter / Component | Value / Implementation | Source File |
|---|---|---|
| **Primary LLM** | OpenAI `gpt-4o` (`LLM_MODEL_TYPE="openai"`, `temperature=0.2`, `max_new_tokens=512`), with local Qwen3 (`transformers`/`gguf`) & deterministic Grounded Rule Engine fallback | `backend/app/services/llm_service.py` |
| **Embedding Model** | `Horizon-Labs/multilingual-embedding-small` (1024-dimensional, L2-normalized) | `backend/app/services/embedding_service.py` |
| **Chunk Size** | `500` characters (`CHUNK_SIZE = 500`), boundary-aware splitting (`\n\n`, `\n`, `. `, `। `, `? `, `! `) | `backend/app/services/document_service.py` |
| **Chunk Overlap** | `20` characters (`CHUNK_OVERLAP = 20`) | `backend/app/services/document_service.py` |
| **PDF Extraction & Guards** | PyMuPDF (`fitz`) with `pypdf` fallback; `.pdf` + `%PDF-` magic header check; `MAX_PDF_SIZE_MB = 25` | `backend/app/services/document_service.py` |
| **Vector Stores & Sync** | Canonical persistent **ChromaDB** + fast **FAISS** (`IndexFlatIP` cosine similarity) mapped via `id_map.json`, with auto-rebuild on startup/delete | `backend/app/services/vector_store_service.py` |
| **Retrieval Settings** | `TOP_K = 5`, `SIMILARITY_THRESHOLD = 0.35`, optional `crop_filter` | `backend/app/services/chat_service.py` |
| **Chat Memory Window** | `CHAT_HISTORY_WINDOW = 10` turns (last 6 turns sent in LLM context) | `backend/app/services/chat_service.py` |

---

## Architecture Overview

```text
AgriAI_Application/
├── frontend/             # Flutter (Dart) mobile & web application
│   ├── lib/
│   │   ├── components/   # Adaptive header, floating bottom dock, Grad-CAM viewer
│   │   ├── screens/      # Dashboard, Leaf vision, Soil form, Chatbot, History
│   │   ├── services/     # API service, Auth service, Offline demo storage
│   │   └── l10n/         # Multi-language localization (EN, GU, HI)
├── backend/              # FastAPI Python backend
│   ├── app/
│   │   ├── api/          # Route handlers (auth, diagnostic, chat, documents)
│   │   ├── core/         # Settings, path configs, security tokens
│   │   ├── database/     # SQLite & MongoDB Atlas repositories and sessions
│   │   ├── models/       # SQLAlchemy ORM db models
│   │   ├── schemas/      # Pydantic v2 validation schemas
│   │   └── services/     # CNN, Soil, Fertilizer, RAG, Embeddings, LLM, Vector Store
│   ├── trained_models/   # EfficientNetB0, XGBoost models, Label encoders
│   └── tests/            # Test suite (vector store, RAG, explainers, chat, APIs)
├── documentation/        # Architecture guides, API specs, auth setup
└── tests/                # System integration and end-to-end workflow tests
```

---

## Quickstart Guide

### Prerequisites
- Python 3.10 to 3.12 (virtual environment recommended)
- Flutter SDK 3.13+ (`^3.13.0` up to current stable)
- Android SDK / Chrome browser for running frontend

---

### Backend Setup (PowerShell)

1. Navigate to the `backend/` directory:
   ```powershell
   Set-Location backend
   ```

2. Create and activate a virtual environment:
   ```powershell
   python -m venv .venv
   .\.venv\Scripts\Activate.ps1
   ```

3. Install backend dependencies:
   ```powershell
   python -m pip install --upgrade pip
   python -m pip install -r requirements.txt
   ```

4. Configure environment variables (or copy `.env.example` to `.env`):
   ```powershell
   Copy-Item .env.example .env
   ```

5. Run the server:
   ```powershell
   python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
   ```

Interactive Swagger API docs will be accessible at:  
👉 **http://localhost:8000/docs**

---

### Frontend Setup (Flutter)

1. Navigate to `frontend/`:
   ```powershell
   Set-Location frontend
   ```

2. Fetch packages & generate localizations:
   ```powershell
   flutter pub get
   flutter gen-l10n
   ```

3. Run in browser (Chrome):
   ```powershell
   flutter run -d chrome --web-port=8080
   ```
   Or launch on a connected Android phone / emulator:
   ```powershell
   flutter run
   ```

---

## API Endpoints

### 1. Authentication (`/api/auth`)
| Method | Endpoint | Description |
|---|---|---|
| `POST` | `/api/auth/register` | Register farmer account with hashed credentials |
| `POST` | `/api/auth/login` | Verify credentials & issue JWT access token |
| `GET` | `/api/auth/me` | Fetch active user profile |
| `PUT` | `/api/auth/profile` | Update farmer agricultural profile |
| `POST` | `/api/auth/logout` | Revoke session bearer token |

### 2. Diagnosis & Recommendation (`/api`)
| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/health` | Service health status |
| `GET` | `/api/crops` | List supported crops and common diseases |
| `GET` | `/api/models/status` | Verify loaded CNN & XGBoost model weights |
| `POST` | `/api/disease/predict` | Leaf disease image classification + Grad-CAM |
| `POST` | `/api/soil/predict` | Soil health classification + SHAP explanations |
| `POST` | `/api/integration/analyze`| Multi-modal synthesis & Salinity lockout evaluation |
| `GET` | `/api/history` | Diagnostic records history |

### 3. Knowledge Base Documents & RAG (`/api/documents`)
| Method | Endpoint | Description |
|---|---|---|
| `POST` | `/api/documents/upload` | Upload & index agricultural PDF with `chunk_overlap = 20` |
| `GET` | `/api/documents` | List all indexed documents, chunk counts, and metadata |

### 4. Multilingual Grounded Chatbot (`/api/chat`)
| Method | Endpoint | Description |
|---|---|---|
| `POST` | `/api/chat` | Send question in English, Gujarati, or Hindi with optional diagnosis grounding |
| `GET` | `/api/chat/history/{id}`| Fetch multi-turn conversation turn history |

---

## Testing & Quality Assurance

Run all test suites from `backend/`:

```powershell
Set-Location backend
& "D:\cnn_model\cnn_env\Scripts\python.exe" -m pytest tests -v
```

### Verified Test Suites:
- `test_vector_store.py`: ChromaDB and FAISS dual-indexing, resync, cold start rebuild.
- `test_rag_pipeline.py`: Strict chunk overlap of 20, PDF header validation, cross-lingual retrieval.
- `test_chatbot_explainers.py`: Multi-lingual intent routing, Grad-CAM, SHAP, and Salinity lockout preservation.
- `test_multilingual_chat.py`: Deterministic Gujarati, Hindi, and English query benchmarks.
- `test_api_endpoints.py`: Authenticated endpoints, user isolation, and multi-turn history.
- `test_live_workflow.py`: End-to-end integration across upload, RAG, and safety rule grounding.

---

## Deployment

The project includes production-ready Docker and Render configurations:
- **Dockerfile**: Self-contained container setup with CPU-optimized PyTorch and TensorFlow runtimes.
- **docker-compose.yml**: Orchestrates backend services with volume-persisted databases.
- **render.yaml**: Render deployment blueprint.

---

## License & Security
- Never commit active `.env` files, secrets, or database binaries.
- All uploads and model artifacts are validated through MIME and header guardrails before processing.
