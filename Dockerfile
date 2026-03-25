# ── Builder stage ────────────────────────────────────────────────────────────
FROM python:3.11-slim AS builder

WORKDIR /build

# Install build dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libpq-dev \
    && rm -rf /var/lib/apt/lists/*

# Copy dependency manifest and install into a prefix
COPY pyproject.toml ./
RUN pip install --upgrade pip \
    && pip install --prefix=/install . --no-cache-dir

# ── Final stage ───────────────────────────────────────────────────────────────
FROM python:3.11-slim AS final

WORKDIR /app

# Runtime system dependencies only
RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq5 \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Copy installed packages from builder
COPY --from=builder /install /usr/local

# Copy application source
COPY backend/ ./backend/

# Non-root user for security
RUN useradd -m -u 1000 coruja && chown -R coruja:coruja /app
USER coruja

EXPOSE 8000

CMD ["uvicorn", "backend.app.main:app", "--host", "0.0.0.0", "--port", "8000"]
