#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$SCRIPT_DIR"
PLIST_DEST="$HOME/Library/LaunchAgents/com.local.WeatherSpeaker.plist"
LABEL="com.local.WeatherSpeaker"
DOMAIN="gui/$(id -u)"

# Try to boot out if loaded
if launchctl print "$DOMAIN/$LABEL" >/dev/null 2>&1; then
  echo "[Uninstall] Unloading agent..."
  launchctl bootout "$DOMAIN" "$PLIST_DEST" || true
  launchctl disable "$DOMAIN/$LABEL" || true
else
  echo "[Uninstall] Agent not loaded."
fi

# Remove plist if exists
if [[ -f "$PLIST_DEST" ]]; then
  echo "[Uninstall] Removing $PLIST_DEST"
  rm -f "$PLIST_DEST"
else
  echo "[Uninstall] No plist to remove at $PLIST_DEST"
fi

echo "[Uninstall] Done."
