#!/usr/bin/env bash
set -euo pipefail

# Build the WeatherSpeaker Swift executable in release mode
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$SCRIPT_DIR"

echo "[Build] Building WeatherSpeaker in release mode..."
cd "$PROJECT_DIR"

# Always compile directly with swiftc (bypass SwiftPM)
SRC="${PROJECT_DIR}/Sources/WeatherSpeaker/main.swift"
OUT_DIR="${PROJECT_DIR}/.build/release"
OUT_BIN="${OUT_DIR}/WeatherSpeaker"

if [[ ! -f "$SRC" ]]; then
  echo "[Build] ERROR: Source file not found: $SRC" >&2
  exit 1
fi

mkdir -p "$OUT_DIR"
if command -v xcrun >/dev/null 2>&1; then
  xcrun swiftc -O -o "$OUT_BIN" "$SRC"
else
  swiftc -O -o "$OUT_BIN" "$SRC"
fi

BIN_PATH="$PROJECT_DIR/.build/release/WeatherSpeaker"
if [[ -x "$BIN_PATH" ]]; then
  echo "[Build] Success: $BIN_PATH"
else
  echo "[Build] ERROR: Binary not found at $BIN_PATH" >&2
  exit 1
fi
