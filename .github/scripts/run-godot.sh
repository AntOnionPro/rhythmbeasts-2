#!/usr/bin/env bash
# Runs Godot in headless mode and also fails when it prints errors,
# because Godot can report errors and still exit with code 0.
set -euo pipefail

log="$(mktemp)"
trap 'rm -f "$log"' EXIT

status=0
"${GODOT:-godot}" --headless "$@" 2>&1 | tee "$log" || status=$?

if (( status )); then
  echo "Godot terminó con el código $status." >&2
  exit "$status"
fi
if sed 's/\x1b\[[0-9;]*m//g' "$log" | grep -qE '^[[:space:]]*((SCRIPT |USER |SHADER )?ERROR:|\[GUT ERROR\])'; then
  echo "Godot terminó sin código de error, pero mostró errores." >&2
  exit 1
fi
