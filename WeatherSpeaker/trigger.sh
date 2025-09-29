#!/usr/bin/env bash
set -euo pipefail

LABEL="com.local.WeatherSpeaker"
DOMAIN="gui/$(id -u)"
PLIST_DEST="$HOME/Library/LaunchAgents/$LABEL.plist"

if [[ ! -f "$PLIST_DEST" ]]; then
  echo "[Trigger] $PLIST_DEST not found. Please run deploy.sh first." >&2
  exit 1
fi

echo "[Trigger] Kicking off $DOMAIN/$LABEL ..."
# -k to kill existing instance before starting a new one
launchctl kickstart -k "$DOMAIN/$LABEL"

echo "[Trigger] Done. Check logs:"
echo "  $HOME/Library/Logs/WeatherSpeaker.out.log"
echo "  $HOME/Library/Logs/WeatherSpeaker.err.log"
