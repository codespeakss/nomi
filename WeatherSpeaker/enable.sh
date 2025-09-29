#!/usr/bin/env bash
set -euo pipefail

FLAG_DIR="$HOME/Library/Application Support/WeatherSpeaker"
FLAG_FILE="$FLAG_DIR/.disabled"

mkdir -p "$FLAG_DIR"
if [ -f "$FLAG_FILE" ]; then
  rm -f "$FLAG_FILE"
  echo "[WeatherSpeaker] 已启用播报（移除禁用标记）。"
else
  echo "[WeatherSpeaker] 播报已是启用状态。"
fi
