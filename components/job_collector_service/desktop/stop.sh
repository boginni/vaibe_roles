#!/usr/bin/env bash
# Stops the running collector tray, if any.
set -euo pipefail

pid_file="${XDG_STATE_HOME:-$HOME/.local/state}/flutter-jobs-collector/tray.pid"
pid="$(cat "$pid_file" 2>/dev/null || true)"

if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
  kill "$pid"
  for _ in $(seq 50); do
    kill -0 "$pid" 2>/dev/null || exit 0
    sleep 0.1
  done
fi
