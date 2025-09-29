#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$SCRIPT_DIR"
BIN="$PROJECT_DIR/.build/release/WeatherSpeaker"

# Ensure built
if [[ ! -x "$BIN" ]]; then
  echo "[Run Once] Binary not found. Building..."
  "$PROJECT_DIR/build.sh"
fi

# Run directly
"$BIN"
