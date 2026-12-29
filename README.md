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
- **Synchronized Vector Store:** Dual-tier architecture using **ChromaDB** as the canonical persistent document store and **FAISS** (`IndexFlatIP`) for ultra-fast vector retrieval with automated restart rebuilds, widened crop-filtered candidate pools, and cache-level deduplication.
- **Table-Aware PDF Ingestion & Chunking:** Extracts structured PDF tables into `- Key: Value` rows in reading order (`PyMuPDF` `find_tables()`), cleans blank spaces/page numbers, and splits text with `CHUNK_SIZE = 750` and `CHUNK_OVERLAP = 90` (`156` indexed vectors across all 5 crop PDFs).
- **Crop-Type & Grounding Guardrails:** Refuses ungrounded advice when a requested crop has neither matching RAG chunks nor matching diagnosis/soil records, preserves Salinity Lockout & low-confidence warnings, and defends against prompt injection.
- **Multi-Test Comparison & Multimodal Vision:** Farmers can attach up to 3 previous test records (`diagnosis_ids`) with leaf/Grad-CAM thumbnail previews to compare results or have `gpt-4o` visually inspect attached leaf images alongside EfficientNetB0 predictions.
- **Grounded Explainer Layer:** Powered by OpenAI (`gpt-4o`) with a deterministic Grounded Rule Engine offline fallback to explain diagnosis records, Grad-CAM, SHAP, and PDFs without hallucinations.
- **Multilingual Support:** Answers in the user's native language (**English**, **Gujarati**, **Hindi**) with automated Unicode script detection.

### 5. Authentication & Farmer Profile
- Secure Argon2 password hashing, JWT bearer tokens, profile management, and logout revocation.
- Dual-database support: Local SQLite default with seamless **MongoDB Atlas** integration and graceful fallback.
- Farmer profile tracks cultivated crops, land area, irrigation methods, and location (village, district, state).

### 6. Modern Flutter UI Architecture
- **Persistent Bottom Navigation:** Unified `MainNavigationShell` preserving page state across Dashboard, Leaf Vision, Advisory, and History with zero tab-switching reloads.
- **Animated Active Indicator:** Smooth, moving dock indicator for active tab transitions.
- **Adaptive Collapsible Header:** Scroll-driven responsive contraction/expansion with backend connectivity status indicator.

### 7. Farm Planner & Local Reminders
- **Local planning:** Farm Planner combines location-aware weather, a crop calendar, pest and disease guidance, and recent diagnosis context.
- **Farm reminders:** Farmers can create, edit, complete, snooze, and delete reminders for field checks, pest checks, irrigation, or another task. Each reminder can include a crop and a date/time.
- **Language-aware messages:** Reminder labels and notification text use the app's selected English, Gujarati, or Hindi language when the notification is scheduled.
- **Private device storage:** Reminder records are stored locally on the device with Flutter SharedPreferences; they are not uploaded or synchronized between devices.
- **Location-independent access:** The reminder calendar remains available if a farmer skips or denies location access. Weather, crop-calendar, and pest guidance still require location access.

### 8. Android Notifications
- Android asks for notification permission when the farmer first creates a reminder. A saved reminder can exist without an alert if permission is declined; notifications can be enabled later from Farm Planner.
- Scheduled reminders can appear while AgriAI is closed. They use Android's notification channel, the device's configured notification sound and vibration, and are restored after a device restart.
- Delivery uses Android's inexact, battery-aware scheduling. Battery saver and manufacturer background limits can delay alerts; a force-stopped app may not deliver them until it is opened again.
- This release schedules farmer-created reminders. It does not send live weather or pest alerts while the app is closed; that requires a remote push service and server-side alert setup.


### 9. Farmer Field Notes
- Farmers can create private notes with speech-to-text descriptions in the selected app language and attach photos.
- Notes are saved on the device first and sync to the signed-in farmer account when a connection is available. Each farmer can access only their own notes.
- Titles are suggested from the transcript and can be edited. Notes keep the transcript and photos, not audio recordings.

### 10. Mandi Prices and Soil Test Labs
- **Mandi prices:** the Farmer Market Prices page fetches the public Farmer.in feed, supports refresh and search, and shows available crop, market, variety, date, and price fields.
- **Soil test labs:** a small animated finder on Soil Test and Advisory reads the included Gujarat lab directory and filters by the farmer's saved district. Farmers can switch to all Gujarat or search the directory.
- The lab directory contains district and address information, so the finder presents district matches rather than claiming live GPS-distance ranking. Farmers are asked to confirm details before travelling.
---

## RAG & AI Model Specifications

All RAG and LLM parameters are configured in `backend/app/core/config.py` and overridable via `backend/.env`:

| Parameter / Component | Value / Implementation | Source File |
|---|---|---|
| **Primary LLM** | OpenAI `gpt-4o` (`temperature = 0.2`, `max_tokens = 1024`, multimodal `image_url` vision support) with deterministic Grounded Rule Engine fallback | `backend/app/services/llm_service.py` |
| **Embedding Model** | `Horizon-Labs/multilingual-embedding-small` (1024-dimensional, L2-normalized) | `backend/app/services/embedding_service.py` |
| **Chunk Size** | `750` characters (`CHUNK_SIZE = 750`), boundary-aware splitting (`\n\n`, `\n`, `. `, `। `, `? `, `! `) | `backend/app/services/document_service.py` |
| **Chunk Overlap** | `90` characters (`CHUNK_OVERLAP = 90`) | `backend/app/services/document_service.py` |
| **PDF Extraction & Guards** | PyMuPDF (`fitz`) with table-aware `find_tables()` row formatting, whitespace cleanup, and `pypdf` fallback; `.pdf` + `%PDF-` magic header check; `MAX_PDF_SIZE_MB = 25` | `backend/app/services/document_service.py` |
| **Vector Stores & Sync** | Canonical persistent **ChromaDB** + fast **FAISS** (`IndexFlatIP` cosine similarity) mapped via `id_map.json`, with auto-rebuild on startup/delete | `backend/app/services/vector_store_service.py` |
| **Retrieval Settings** | `TOP_K = 7`, `SIMILARITY_THRESHOLD = 0.40`, `crop_filter` with widened FAISS pool (`max(top_k * 10, 50)`) + hybrid lexical boost | `backend/app/services/vector_store_service.py` |
| **Chat Guardrails & Memory** | Strict crop-type guardrail, `diagnosis_ids` multi-test comparison (up to 3), `CHAT_HISTORY_WINDOW = 10` turns (last 6 sent to LLM) | `backend/app/services/chat_service.py` |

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

#### Build the Android APK

From `frontend/`, build a release APK with:

```powershell
flutter pub get
flutter gen-l10n
flutter build apk --release
```

The generated APK is `frontend/build/app/outputs/flutter-apk/app-release.apk`. The current project copy is also available at `AgriAI_latest.apk` in the repository root. Install it on an Android device, open Farm Planner, and allow notifications when prompted to receive scheduled reminders.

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
| `POST` | `/api/documents/upload` | Upload, clean tables/whitespace, & index agricultural PDF (`CHUNK_SIZE = 750`, `CHUNK_OVERLAP = 90`) |
| `GET` | `/api/documents` | List all indexed documents, chunk counts, and metadata |

### 4. Multilingual Grounded Chatbot (`/api/chat`)
| Method | Endpoint | Description |
|---|---|---|
| `POST` | `/api/chat` | Send question in English, Gujarati, or Hindi with single/multi-test grounding (`diagnosis_id` / `diagnosis_ids`) and vision context |
| `GET` | `/api/chat/history/{id}`| Fetch multi-turn conversation turn history |


### 5. Farmer Field Notes (`/api/notes`)
| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/notes` | List notes owned by the authenticated farmer |
| `PUT` | `/api/notes/{note_id}` | Save or update a farmer-owned note and its photo metadata |
| `GET` | `/api/notes/{note_id}/photos/{photo_id}` | Fetch a private note photo after owner authorization |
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
