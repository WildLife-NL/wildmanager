#!/usr/bin/env bash
# Web release build: version = builddatum (vYYYYMMDD), daarna flutter build web --release.
set -e
SCRIPT_DIR="$(dirname "$0")"
"$SCRIPT_DIR/set_version_to_date.sh"
cd "$SCRIPT_DIR/.."

DEV_BASE_URL="${DEV_BASE_URL:-}"
CARTO_API_KEY="${CARTO_API_KEY:-}"
if [[ -f .env ]]; then
  if [[ -z "$DEV_BASE_URL" ]]; then
    DEV_BASE_URL="$(grep -E '^[[:space:]]*DEV_BASE_URL[[:space:]]*=' .env | head -n1 | cut -d= -f2- | tr -d '\r' | xargs)"
  fi
  if [[ -z "$CARTO_API_KEY" ]]; then
    CARTO_API_KEY="$(grep -E '^[[:space:]]*CARTO_API_KEY[[:space:]]*=' .env | head -n1 | cut -d= -f2- | tr -d '\r' | xargs)"
  fi
fi
if [[ -z "$DEV_BASE_URL" ]]; then
  echo "ERROR: DEV_BASE_URL ontbreekt in de omgeving en in .env" >&2
  exit 1
fi
if [[ "${VERCEL:-}" == "1" && -z "$CARTO_API_KEY" ]]; then
  echo "ERROR: CARTO_API_KEY moet voor Vercel zijn ingesteld" >&2
  exit 1
fi

created_env_file=false
if [[ ! -f .env ]]; then
  : > .env
  created_env_file=true
fi
cleanup() {
  if [[ "$created_env_file" == "true" ]]; then
    rm .env
  fi
}
trap cleanup EXIT

flutter build web --release \
  --dart-define=DEV_BASE_URL="$DEV_BASE_URL" \
  --dart-define=CARTO_API_KEY="$CARTO_API_KEY"
echo "Web release build done. API: $DEV_BASE_URL"
