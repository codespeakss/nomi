#!/usr/bin/env bash
set -euo pipefail

FLAG_DIR="$HOME/Library/Application Support/WeatherSpeaker"
FLAG_FILE="$FLAG_DIR/.disabled"

mkdir -p "$FLAG_DIR"
if [ -f "$FLAG_FILE" ]; then
  echo "[WeatherSpeaker] 播报已是关闭状态。"
else
  : > "$FLAG_FILE"
  echo "[WeatherSpeaker] 已关闭播报（创建禁用标记）。"
fi
