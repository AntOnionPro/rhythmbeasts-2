#!/usr/bin/env bash
# Packages the builds made by export-game.sh into dist/.
# Usage: package-release.sh v1.2.3
set -euo pipefail

tag="${1:?Uso: package-release.sh vX.Y.Z}"
licenses="$PWD/build/GODOT_LICENSES.txt"

.github/scripts/run-godot.sh --path . --script res://tools/write_engine_licenses.gd -- "$licenses"
rm -rf dist
mkdir dist
for platform in linux windows; do
  folder="rhythmbeasts-2-$tag-$platform-x86_64"
  cp -r "build/$platform" "dist/$folder"
  cp "$licenses" "dist/$folder/"
  cp assets/fonts/honk/OFL.txt "dist/$folder/HONK_FONT_LICENSE.txt"
  (cd dist && zip -qr "$folder.zip" "$folder")
  rm -r "dist/$folder"
done
(cd dist && sha256sum -- *.zip > SHA256SUMS.txt)
