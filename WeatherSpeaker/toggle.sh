#!/usr/bin/env bash
set -euo pipefail

FLAG_DIR="$HOME/Library/Application Support/WeatherSpeaker"
FLAG_FILE="$FLAG_DIR/.disabled"

mkdir -p "$FLAG_DIR"
if [ -f "$FLAG_FILE" ]; then
  rm -f "$FLAG_FILE"
  echo "[WeatherSpeaker] 切换为启用播报（移除禁用标记）。"
else
  : > "$FLAG_FILE"
  echo "[WeatherSpeaker] 切换为关闭播报（创建禁用标记）。"
fi
