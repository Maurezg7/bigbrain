# BigBrain: un solo contenedor con la web compilada, la API y el contenido.

# 1. Compila el frontend con Bun
FROM oven/bun:1 AS web
WORKDIR /web
COPY web/package.json web/bun.lock ./
RUN bun install --frozen-lockfile
COPY web/ ./
RUN bun run build

# 2. Compila la API en modo release
FROM rust:1-slim-bookworm AS api
WORKDIR /api
COPY api/ ./
RUN cargo build --release

# 3. Imagen final mínima
FROM debian:bookworm-slim
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=api /api/target/release/bigbrain-api ./bigbrain-api
COPY --from=web /web/build ./web/build
COPY content/ ./content/

ENV BIGBRAIN_CONTENT=/app/content \
    BIGBRAIN_WEB=/app/web/build
# El puerto lo fija la plataforma con la variable PORT (8787 por defecto).
EXPOSE 8787
CMD ["./bigbrain-api"]
