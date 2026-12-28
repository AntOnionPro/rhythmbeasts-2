#!/usr/bin/env bash
# Prints the release title, with the codename from project.godot.
# Usage: release-title.sh v0.1.0-alpha.1  ->  Alpha 1: Pineapple
set -euo pipefail

tag="${1:?Uso: release-title.sh vX.Y.Z[-alpha.N]}"
codename="$(sed -n 's/^config\/codename="\(.*\)"$/\1/p' project.godot)"
if [[ -z "$codename" ]]; then
  echo "Falta config/codename en project.godot." >&2
  exit 1
fi

name="$tag"
if [[ "$tag" == *-* ]]; then
  stage="${tag#*-}"
  name="${stage%%.*}"
  name="${name^} ${stage##*.}"
fi

echo "$name: $codename"
