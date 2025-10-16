FROM node:22-alpine AS node

WORKDIR /app

COPY web ./web

RUN cd web && npm install && npm run build

FROM python:3.12.7-slim

WORKDIR /app

COPY . .

COPY --from=node /app/web/out ./web/out
ENV HOME=/app
ENV XDG_CACHE_HOME=/app/.cache
ENV UV_CACHE_DIR=/app/.cache/uv
ENV PIP_CACHE_DIR=/app/.cache/pip
ENV UV_LINK_MODE=copy
ENV UV_COMPILE_BYTECODE=1
ENV PYTHONWARNINGS="ignore::SyntaxWarning:nakuru.*"

RUN apt update \
    && apt install gcc -y \
    && mkdir -p /app/.cache/uv /app/.cache/pip \
    && chmod -R 777 /app/.cache \
    && python -m pip install --no-cache-dir uv \
    && uv sync \
    && uv cache clean -a || true \
    && rm -rf /app/.cache/uv/* /app/.cache/pip/* \
    && chmod -R 777 /app/.cache /app/.venv \
    && mkdir -p /app/temp /app/data/metadata /app/data/logs /app/data/labels /app/plugins \
    && chmod -R 777 /app \
    && touch /.dockerenv
ENV PATH="/app/.venv/bin:$PATH"
EXPOSE 7860

CMD [ "/app/.venv/bin/python", "main.py" ]