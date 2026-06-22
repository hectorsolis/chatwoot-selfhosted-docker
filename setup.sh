#!/usr/bin/env bash
# Setup de Chatwoot self-hosted en Docker. Idempotente: puedes correrlo varias veces.
set -euo pipefail

cd "$(dirname "$0")"

if [[ ! -f .env ]]; then
  echo "→ Creando .env desde .env.example"
  cp .env.example .env
  # Genera secretos seguros automáticamente
  SKB="$(openssl rand -hex 64)"
  PGP="$(openssl rand -hex 16)"
  RDP="$(openssl rand -hex 16)"
  # macOS y Linux compatibles
  sed -i.bak "s|^SECRET_KEY_BASE=.*|SECRET_KEY_BASE=${SKB}|" .env
  sed -i.bak "s|^POSTGRES_PASSWORD=.*|POSTGRES_PASSWORD=${PGP}|" .env
  sed -i.bak "s|^REDIS_PASSWORD=.*|REDIS_PASSWORD=${RDP}|" .env
  sed -i.bak "s|^REDIS_URL=.*|REDIS_URL=redis://:${RDP}@redis:6379|" .env
  rm -f .env.bak
  echo "  ⚠  Revisa FRONTEND_URL y la sección SMTP en .env antes de continuar."
else
  echo "→ .env ya existe, no se sobrescribe."
fi

echo "→ Validando docker-compose..."
docker compose config >/dev/null

echo "→ Levantando base de datos y migrando..."
docker compose up -d postgres redis
docker compose run --rm db-prepare

echo "→ Levantando Chatwoot (rails + sidekiq)..."
docker compose up -d rails sidekiq

echo "✓ Listo. Chatwoot en http://localhost:${CHATWOOT_PORT:-3000} (ponlo detrás de un proxy con HTTPS)."
echo "  Logs: docker compose logs -f rails"
