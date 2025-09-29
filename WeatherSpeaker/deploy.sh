#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$SCRIPT_DIR"
PLIST_SRC="$PROJECT_DIR/LaunchAgents/com.local.WeatherSpeaker.plist"
PLIST_DEST="$HOME/Library/LaunchAgents/com.local.WeatherSpeaker.plist"
LABEL="com.local.WeatherSpeaker"
DOMAIN="gui/$(id -u)"

# Build first
"$PROJECT_DIR/build.sh"

# Prepare LaunchAgents directory
mkdir -p "$HOME/Library/LaunchAgents"

# Render plist by replacing placeholder USER_NAME with actual $HOME-based path
TMP_PLIST="$(mktemp)"
sed "s|/Users/USER_NAME|$HOME|g" "$PLIST_SRC" > "$TMP_PLIST"

# Validate plist before install
if ! plutil -lint "$TMP_PLIST" >/dev/null; then
  echo "[Deploy] ERROR: Generated plist is invalid." >&2
  plutil -lint "$TMP_PLIST" || true
  exit 1
fi

# Install plist
cp "$TMP_PLIST" "$PLIST_DEST"
rm -f "$TMP_PLIST"

# Unload existing agent if loaded (legacy-compatible)
echo "[Deploy] Unloading any existing agent..."
launchctl unload "$PLIST_DEST" >/dev/null 2>&1 || true

# Load and enable (legacy-compatible)
echo "[Deploy] Loading LaunchAgent with -w ..."
launchctl load -w "$PLIST_DEST"

echo "[Deploy] Done. You can view logs at:"
echo "  $HOME/Library/Logs/WeatherSpeaker.out.log"
echo "  $HOME/Library/Logs/WeatherSpeaker.err.log"
