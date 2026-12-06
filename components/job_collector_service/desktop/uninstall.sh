#!/usr/bin/env bash
# Stops the collector tray and removes what install.sh put on this computer.
# Keeps the log folder (~/.local/state/flutter-jobs-collector).
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
app_id=flutter-jobs-collector
dest="${XDG_DATA_HOME:-$HOME/.local/share}/$app_id"

"$here/stop.sh"
rm -f "${XDG_CONFIG_HOME:-$HOME/.config}/autostart/$app_id.desktop"
rm -f "${XDG_DATA_HOME:-$HOME/.local/share}/applications/$app_id.desktop"
rm -f "$dest/collect" "$dest/job_collector_tray.py" "$dest"/icons/*.svg
rmdir "$dest/icons" "$dest" 2>/dev/null || true

echo "Uninstalled. Logs kept in ${XDG_STATE_HOME:-$HOME/.local/state}/$app_id."
