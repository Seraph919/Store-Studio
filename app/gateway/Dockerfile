# Stage 1: Build front static files
FROM node:lts-slim AS frontend

RUN addgroup --gid 10001 appgroup && \
    adduser --uid 10001 --gid 10001 \
    --disabled-password --gecos "" appuser

WORKDIR /app

RUN chown appuser:appgroup /app

USER appuser

COPY --chown=appuser:appgroup ./client/package*.json ./client/

RUN npm --prefix ./client ci

COPY --chown=appuser:appgroup ./client/ ./client/

RUN npm --prefix ./client run build

# Stage 2: Build Caddy with Coraza WAF
FROM caddy:2-builder-alpine AS builder

RUN xcaddy build \
    --with github.com/corazawaf/coraza-caddy/v2 \
    --replace golang.org/x/net=golang.org/x/net@v0.64.0 \
    --replace github.com/klauspost/compress=github.com/klauspost/compress@v1.20.2

# Stage 3: Production runtime
FROM caddy:2-alpine

RUN apk upgrade --no-cache

COPY --from=builder /usr/bin/caddy /usr/bin/caddy
COPY --from=frontend /app/client/dist /srv

COPY Caddyfile /etc/caddy/Caddyfile

EXPOSE 80 443 443/udp