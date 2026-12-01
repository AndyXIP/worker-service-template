# check=skip=InvalidDefaultArgInFrom
# No defaults on purpose: versions come from .mise/config.toml via `mise run build`
ARG PYTHON_VERSION
ARG UV_VERSION

FROM ghcr.io/astral-sh/uv:${UV_VERSION} AS uv

FROM python:${PYTHON_VERSION}-alpine AS build
COPY --from=uv /uv /usr/local/bin/uv

WORKDIR /app
COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-dev

FROM python:${PYTHON_VERSION}-alpine AS final
# Pull in Alpine security fixes not yet in the base image, and remove pip:
# it is unused at runtime and its vendored deps get flagged by Trivy
RUN apk upgrade --no-cache \
    && adduser -D app \
    && rm -rf /usr/local/bin/pip* /usr/local/lib/python*/site-packages/pip* /usr/local/lib/python*/ensurepip
WORKDIR /app

COPY --from=build --chown=app:app /app/.venv ./.venv
COPY --chown=app:app src/ ./src/

USER app

EXPOSE 8000
ENV PATH="/app/.venv/bin:$PATH" \
    PYTHONPATH="/app/src" \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PORT=8000
HEALTHCHECK --interval=30s --timeout=5s --retries=3 CMD ["python", "-c", "import os, urllib.request; urllib.request.urlopen('http://localhost:' + os.environ.get('PORT', '8000') + '/utils/health')"]

CMD ["sh", "-c", "exec python -m main"]
