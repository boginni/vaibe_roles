#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

env_file="$HOME/.config/job_radar/env"
if [ -f "$env_file" ]; then
  set -a
  source "$env_file"
  set +a
fi

exec dart run bin/collect.dart "$@"
