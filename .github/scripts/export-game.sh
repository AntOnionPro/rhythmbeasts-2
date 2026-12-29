#!/usr/bin/env bash
# Exports the Linux and Windows builds to build/ and checks the results.
set -euo pipefail

run_godot=.github/scripts/run-godot.sh
name=rhythmbeasts-2

rm -rf build/linux build/windows
mkdir -p build/linux build/windows
"$run_godot" --path . --import
"$run_godot" --path . --export-release Linux "build/linux/$name.x86_64"
"$run_godot" --path . --export-release Windows "build/windows/$name.exe"

for file in "linux/$name.x86_64" "linux/$name.pck" "windows/$name.exe" "windows/$name.pck"; do
  if [[ ! -s "build/$file" ]]; then
    echo "Falta el archivo exportado build/$file" >&2
    exit 1
  fi
done

# The Windows build cannot be started here, so only the Linux one is.
# The intro loads the menu in the background: closing the game before it ends shows errors that are
# not real, so it stays open long enough to finish.
GODOT="build/linux/$name.x86_64" timeout 60 "$run_godot" --quit-after 600
