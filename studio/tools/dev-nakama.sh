#!/usr/bin/env bash
set -euo pipefail

NAKAMA_DIR="$(cd "$(dirname "$0")/../nakama" && pwd)"
mkdir -p "$NAKAMA_DIR/data"

if command -v docker >/dev/null 2>&1; then
  docker run --rm -p 7350:7350 -p 7349:7349 \
    -v "$NAKAMA_DIR/data:/nakama/data" \
    heroiclabs/nakama:latest
else
  cd "$NAKAMA_DIR"
  go run . --config /dev/null
fi
