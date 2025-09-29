#!/usr/bin/env bash
set -euo pipefail

# Install a crontab entry to run WeatherSpeaker every 5 minutes
# This bypasses LaunchAgent and uses cron for scheduling.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$SCRIPT_DIR"
BIN="$PROJECT_DIR/.build/release/WeatherSpeaker"
LOG_DIR="$HOME/Library/Logs"
OUT_LOG="$LOG_DIR/WeatherSpeaker.out.log"
ERR_LOG="$LOG_DIR/WeatherSpeaker.err.log"

# Build first to ensure the binary exists
"$PROJECT_DIR/build.sh"

mkdir -p "$LOG_DIR"

# Prepare cron line
CRON_LINE="*/5 * * * * \"$BIN\" >> \"$OUT_LOG\" 2>> \"$ERR_LOG\""

# Fetch current crontab (if any)
EXISTING="$(crontab -l 2>/dev/null || true)"

# If a previous WeatherSpeaker line exists, remove it to avoid duplicates
FILTERED="$(printf "%s\n" "$EXISTING" | grep -v "WeatherSpeaker/.build/release/WeatherSpeaker" || true)"

# Compose new crontab content
NEW_TAB=$(cat <<EOF
$FILTERED
$CRON_LINE
EOF
)

# Install new crontab
printf "%s\n" "$NEW_TAB" | crontab -

echo "[Cron] Installed/Updated crontab entry to run every 5 minutes:"
echo "  $CRON_LINE"
echo "[Cron] Logs:"
echo "  $OUT_LOG"
echo "  $ERR_LOG"
