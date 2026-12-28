#!/usr/bin/env bash
# Checks that a tag can be released: format, project version and branch.
# Usage: check-release-tag.sh v1.2.3 [main-ref]
set -euo pipefail

tag="${1:?Uso: check-release-tag.sh vX.Y.Z [rama]}"
main_ref="${2:-origin/main}"

if [[ ! "$tag" =~ ^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(-(alpha|beta|rc)\.[1-9][0-9]*)?$ ]]; then
  echo "El tag '$tag' no tiene el formato vX.Y.Z o vX.Y.Z-alpha.N." >&2
  exit 1
fi

version="$(sed -n 's/^config\/version="\(.*\)"$/\1/p' project.godot)"
if [[ "$tag" != "v$version" ]]; then
  echo "El tag '$tag' no coincide con la versión '$version' de project.godot." >&2
  exit 1
fi

if ! git merge-base --is-ancestor HEAD "$main_ref"; then
  echo "El commit del tag '$tag' no está en $main_ref." >&2
  exit 1
fi

echo "El tag $tag es válido."
