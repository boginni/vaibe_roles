#!/usr/bin/env bash
# Installs the collector as a background tray app for the current user:
# builds it, starts it at login and starts it now. Run again after changing
# the collector's code to rebuild it.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
service="$(dirname "$here")"
repo="$(cd "$service/../.." && pwd)"
app_id=flutter-jobs-collector
dest="${XDG_DATA_HOME:-$HOME/.local/share}/$app_id"
state="${XDG_STATE_HOME:-$HOME/.local/state}/$app_id"
autostart="${XDG_CONFIG_HOME:-$HOME/.config}/autostart/$app_id.desktop"
launcher="${XDG_DATA_HOME:-$HOME/.local/share}/applications/$app_id.desktop"
env_file="$repo/secrects/collector.env"

if [ ! -f "$env_file" ]; then
  echo "Missing $env_file: copy components/job_collector_service/collector.example.env there first." >&2
  exit 1
fi

if ! command -v dart >/dev/null; then
  echo "dart isn't on PATH." >&2
  exit 1
fi

if ! python3 -c "import gi; gi.require_version('AyatanaAppIndicator3', '0.1')" 2>/dev/null; then
  echo "Installing the tray icon library for Python (asks for your password)..."
  sudo apt-get install -y gir1.2-ayatanaappindicator3-0.1
fi

mkdir -p "$dest/icons" "$state" "$(dirname "$autostart")" "$(dirname "$launcher")"

echo "Building the collector..."
(cd "$service" && dart compile exe bin/collect.dart -o "$dest/collect.new" >/dev/null)
mv "$dest/collect.new" "$dest/collect"
cp "$here/job_collector_tray.py" "$dest/"
cp "$here"/icons/*.svg "$dest/icons/"

for file in "$autostart" "$launcher"; do
  cat > "$file" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Flutter Jobs collector
Comment=Searches for Flutter jobs in the background; status in the top bar
Exec=python3 "$dest/job_collector_tray.py" --collector "$dest/collect" --env-file "$env_file"
Icon=$dest/icons/$app_id-waiting.svg
Terminal=false
X-GNOME-Autostart-enabled=true
DESKTOP
done

"$here/stop.sh"
setsid python3 "$dest/job_collector_tray.py" --collector "$dest/collect" --env-file "$env_file" \
  >>"$state/tray.log" 2>&1 </dev/null &

echo "Installed. The radar icon is in the top bar and starts at every login."
echo "Log: $state/collector.log"
