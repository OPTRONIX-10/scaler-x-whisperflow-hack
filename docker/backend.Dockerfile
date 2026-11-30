FROM ghcr.io/astral-sh/uv:python3.12-bookworm-slim
# Libraries used by the OCR engine.
RUN apt-get update \
    && apt-get install -y --no-install-recommends libgl1 libglib2.0-0 libgomp1 \
    && rm -rf /var/lib/apt/lists/*
ADD https://github.com/OPTRONIX-10/bolkar_backend.git#master /app
WORKDIR /app
RUN uv sync --locked --no-dev && useradd --system bolkar && mkdir /data && chown bolkar /data
ENV PATH="/app/.venv/bin:${PATH}" BOLKAR_DB=/data/bolkar.db PYTHONUNBUFFERED=1
USER bolkar
EXPOSE 8000
HEALTHCHECK --interval=5s --timeout=5s --start-period=60s --retries=12 \
    CMD ["python", "-c", "import urllib.request as r; r.urlopen('http://localhost:8000/api/config')"]
CMD ["bolkar-backend"]
