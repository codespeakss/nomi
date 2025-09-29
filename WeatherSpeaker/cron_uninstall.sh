#!/usr/bin/env bash
set -euo pipefail

# Remove the WeatherSpeaker cron entry (every-5-min schedule)

BIN_PATTERN="WeatherSpeaker/.build/release/WeatherSpeaker"

EXISTING="$(crontab -l 2>/dev/null || true)"

if [[ -z "$EXISTING" ]]; then
  echo "[Cron] No existing crontab. Nothing to remove."
  exit 0
fi

FILTERED="$(printf "%s\n" "$EXISTING" | grep -v "$BIN_PATTERN" || true)"

if [[ "$FILTERED" == "$EXISTING" ]]; then
  echo "[Cron] No WeatherSpeaker cron entry found."
  exit 0
fi

printf "%s\n" "$FILTERED" | crontab -

echo "[Cron] Removed WeatherSpeaker cron entry."
