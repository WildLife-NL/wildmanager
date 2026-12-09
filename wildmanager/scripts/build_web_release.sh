#!/usr/bin/env bash
# Web release build: version = builddatum (vYYYYMMDD), daarna flutter build web --release.
set -e
SCRIPT_DIR="$(dirname "$0")"
"$SCRIPT_DIR/set_version_to_date.sh"
cd "$SCRIPT_DIR/.."

DEV_BASE_URL="${DEV_BASE_URL:-}"
if [[ -z "$DEV_BASE_URL" ]]; then
  if [[ ! -f .env ]]; then
    echo "ERROR: .env ontbreekt en DEV_BASE_URL is niet ingesteld" >&2
    exit 1
  fi
  DEV_BASE_URL="$(grep -E '^[[:space:]]*DEV_BASE_URL[[:space:]]*=' .env | head -n1 | cut -d= -f2- | tr -d '\r' | xargs)"
fi
if [[ -z "$DEV_BASE_URL" ]]; then
  echo "ERROR: DEV_BASE_URL ontbreekt in de omgeving en in .env" >&2
  exit 1
fi

flutter build web --release --dart-define=DEV_BASE_URL="$DEV_BASE_URL"
echo "Web release build done. API: $DEV_BASE_URL"
