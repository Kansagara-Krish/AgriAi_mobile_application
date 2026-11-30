# AgriAI Backend – Render Deployment Guide

This guide walks you through deploying the complete AgriAI backend to [Render](https://render.com) using Docker.

---

## 1. Files Created for Deployment

- [`backend/Dockerfile`](backend/Dockerfile): Multi-stage optimized Dockerfile with CPU-only PyTorch (saving ~2.5 GB), system libraries for OpenCV/PyMuPDF, OpenMP compatibility, and auto-binding to Render's dynamic `$PORT`.
- [`backend/.dockerignore`](backend/.dockerignore): Prevents local databases, test caches, and temporary files from bloating the Docker build image.
- [`render.yaml`](render.yaml): Render Blueprint file specifying the service, persistent disk (`/app/data`), and environment variables.
- [`docker-compose.yml`](docker-compose.yml): For testing the containerized backend locally.

---

## 2. Deploying via Render Dashboard (Manual Setup)

### Step 1: Push Code to GitHub / GitLab
Make sure your latest code and `backend/trained_models/` are pushed to your remote Git repository:
```bash
git add backend/Dockerfile backend/.dockerignore render.yaml docker-compose.yml DEPLOYMENT_RENDER.md
git commit -m "Add Docker and Render deployment configuration"
git push origin main
```

### Step 2: Create Web Service on Render
1. Open [dashboard.render.com](https://dashboard.render.com/) and click **New +** $\rightarrow$ **Web Service**.
2. Connect your Git repository.
3. Configure the fields:
   - **Name**: `agriai-backend`
   - **Root Directory**: `backend`
   - **Runtime**: `Docker`
   - **Region**: Choose the closest region (e.g. `Singapore` or `Frankfurt`).
   - **Instance Type**: **Standard (2 GB RAM)**.
     *(Note: Do not choose the Free 512 MB tier because TensorFlow + PyTorch + SentenceTransformers require ~1.5 GB RAM).*

### Step 3: Attach Persistent Storage (For Vector DB & Documents)
1. In the Web Service configuration, go to **Disks** $\rightarrow$ **Add Disk**.
2. **Name**: `agriai-storage`
3. **Mount Path**: `/app/data`
4. **Size**: `5 GB` (or larger depending on document volume).

### Step 4: Set Environment Variables
Under the **Environment** tab on Render, add:

| Key | Value | Notes |
|---|---|---|
| `API_V1_PREFIX` | `/api` | Base API route prefix |
| `PROJECT_NAME` | `AgriAI Diagnostic and Recommendation Backend` | App name |
| `APP_ENV` | `production` | Environment mode |
| `AUTH_SECRET_KEY` | *(generate a 32+ char secret)* | JWT secret key |
| `AGRIAI_ACCESS_TOKEN_EXPIRE_MINUTES` | `1440` | Token expiration (24h) |
| `MONGODB_URI` | `mongodb+srv://...` | Your MongoDB Atlas connection string |
| `MONGODB_DB_NAME` | `agriai` | Database name |
| `EMBEDDING_MODEL` | `Horizon-Labs/multilingual-embedding-small` | 1024-dim multilingual model |
| `LLM_MODEL_TYPE` | `grounded_rule_engine` | Grounded synthesis & rule explainer |
| `CHROMA_PATH` | `/app/data/chroma` | Persistent ChromaDB path |
| `FAISS_PATH` | `/app/data/faiss` | Persistent FAISS index path |
| `DOCUMENTS_DIR` | `/app/data/documents` | Persistent PDF upload directory |
| `CORS_ORIGINS` | `*` | Or specify your Flutter web domain |

---

## 3. Deploying via Render Blueprint (One-Click)

If using Render Blueprints:
1. In the Render Dashboard, click **New +** $\rightarrow$ **Blueprint**.
2. Select your repository.
3. Render will read [`render.yaml`](render.yaml) automatically and prompt you for missing secrets (like `MONGODB_URI`).
4. Click **Apply**.

---

## 4. Local Testing with Docker (Optional)

Before deploying to the cloud, you can test the container on your local machine:
```bash
docker compose up --build
```
Once started, visit `http://localhost:8000/docs` to inspect the Swagger UI and test endpoints.

---

## 5. Verifying Deployed Service

Once Render finishes deploying:
1. **Health Check**:
   ```bash
   curl https://<your-app>.onrender.com/api/health
   ```
2. **Models Status**:
   ```bash
   curl https://<your-app>.onrender.com/api/models/status
   ```
3. **Interactive Documentation**:
   Visit `https://<your-app>.onrender.com/docs` in your browser.
