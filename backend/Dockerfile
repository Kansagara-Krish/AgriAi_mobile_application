# ==============================================================================
# AgriAI Backend Production Dockerfile for Render / Cloud Containers
# ==============================================================================

FROM python:3.12-slim

# Prevent interactive prompts during apt-get
ENV DEBIAN_FRONTEND=noninteractive

# Install essential system libraries for OpenCV, PyMuPDF, OpenMP, and C++ extensions
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libgl1 \
    libglib2.0-0 \
    libgomp1 \
    curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Step 1: Install CPU-only PyTorch to prevent downloading 2.5GB+ CUDA binaries on cloud
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir torch torchvision --index-url https://download.pytorch.org/whl/cpu

# Step 2: Install application requirements
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Step 3: Copy backend source code and trained ML models
COPY . .

# Step 4: Ensure all runtime directories exist
RUN mkdir -p /app/data/chroma \
             /app/data/faiss \
             /app/data/documents \
             /app/local_database \
             /app/uploads \
             /app/reports

# Runtime environment flags
ENV PORT=8000
ENV HOST=0.0.0.0
ENV PYTHONUNBUFFERED=1
ENV USE_TF=0
ENV USE_TORCH=1
ENV TF_CPP_MIN_LOG_LEVEL=3
ENV KMP_DUPLICATE_LIB_OK=TRUE

EXPOSE 8000

# Render dynamically sets $PORT (usually 10000). Fallback to 8000 if not set.
CMD ["sh", "-c", "uvicorn main:app --host 0.0.0.0 --port ${PORT:-8000}"]
