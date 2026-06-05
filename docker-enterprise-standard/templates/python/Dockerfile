# Multi-stage Python Dockerfile
# Follows docker-enterprise-standard

FROM python:3.11-slim AS builder

WORKDIR /build

# Install build dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir --user -r requirements.txt

# Runtime stage
FROM python:3.11-slim

WORKDIR /app

# Install only runtime dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Create non-root user
RUN useradd -m -u 1000 ruladmin

# Copy Python dependencies from builder
COPY --from=builder /root/.local /home/ruladmin/.local

# Copy application code
COPY --chown=ruladmin:ruladmin . .

# Runtime environment variables (no secrets)
ENV PATH=/home/ruladmin/.local/bin:$PATH \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PORT=${PORT:-8080} \
    ENVIRONMENT=${ENVIRONMENT:-development} \
    LOG_LEVEL=${LOG_LEVEL:-info}

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
    CMD curl -f http://localhost:${PORT}/health || exit 1

# Switch to non-root user
USER ruladmin

EXPOSE ${PORT}

# Copy entrypoint script
COPY --chown=ruladmin:ruladmin docker/entrypoint.sh /
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["gunicorn", "--bind", "0.0.0.0:${PORT}", "--workers", "4", "--timeout", "120", "app:app"]
