# Stage 1: Builder - Instala dependencias
FROM python:3.11.8-slim@sha256:abc123 AS builder

# Metadata del build
LABEL stage=builder

WORKDIR /build

# Instala dependencias del sistema con versiones fijas
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc=4:12.2.0-3 \
    libc6-dev=2.36-9 \
    && rm -rf /var/lib/apt/lists/* \
    && apt-get clean

# Copia solo requirements primero (mejor cache)
COPY requirements.txt .

# Instala dependencias Python con versión fija de pip
RUN pip install --no-cache-dir --upgrade pip==24.0 setuptools==69.0.3 wheel==0.42.0 && \
    pip install --no-cache-dir --user -r requirements.txt && \
    find /root/.local -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true

# Stage 2: Runtime - Imagen final mínima
FROM python:3.11.8-slim@sha256:abc123

# Metadata de la aplicación (OCI compliant)
LABEL maintainer="devops@example.com" \
      version="1.0.0" \
      description="Production-ready Python application" \
      org.opencontainers.image.source="https://github.com/org/repo" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.vendor="Example Corp" \
      org.opencontainers.image.title="Python App" \
      security.scan="trivy,snyk"

# Instala solo runtime dependencies con versiones fijas
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl=7.88.1-10 \
    ca-certificates=20230311 \
    && rm -rf /var/lib/apt/lists/* \
    && apt-get clean \
    && rm -rf /tmp/* /var/tmp/*

# Crea usuario no-root con UID/GID específicos
RUN groupadd -g 1000 appuser && \
    useradd -r -u 1000 -g appuser -s /sbin/nologin -c "App user" appuser && \
    mkdir -p /home/appuser && \
    chown -R appuser:appuser /home/appuser

# Directorio de trabajo
WORKDIR /app

# Copia dependencias desde builder (optimizado)
COPY --from=builder --chown=appuser:appuser /root/.local /home/appuser/.local

# Copia código de aplicación
COPY --chown=appuser:appuser . .

# Variables de entorno (optimizadas para producción)
ENV PATH=/home/appuser/.local/bin:$PATH \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PYTHONFAULTHANDLER=1 \
    PYTHONHASHSEED=random

# Cambia a usuario no-root
USER appuser

# Health check robusto para Kubernetes/Docker
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD curl -f http://localhost:8000/health || exit 1

# Puerto expuesto (documentación)
EXPOSE 8000

# Señales para graceful shutdown
STOPSIGNAL SIGTERM

# Usa exec form para proper signal handling
CMD ["python", "-u", "app.py"]
