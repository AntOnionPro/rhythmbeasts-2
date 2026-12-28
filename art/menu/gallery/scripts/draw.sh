#!/bin/bash
# Dibuja con LibreSprite los fondos del menú y deja sus capas listas para el juego.
# Uso: draw.sh [--export] fondo...   (con --export no los vuelve a dibujar)
set -e; cd "$(dirname "$0")"; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
[ "$1" = --export ] && { export_only=1; shift; }
for name in "$@"; do
	layers=$(sed -n '1s|// capas: ||p' $name.js); O=$T/$name; mkdir "$O"
	if [ -z "$export_only" ]; then
		python3 -I template.py $T/$name.ase 640 360 $layers
		{ cat lib.js common.js; echo "var OUT='$PWD/../$name.ase';"; cat $name.js; } > $T/$name.js
		libresprite -b $T/$name.ase --script $T/$name.js 2>&1 | grep -v "^layer" || true
	fi
	for l in $layers; do libresprite -b --layer $l ../$name.ase --sheet "$O/$l.png" --data $O/$l.json >/dev/null 2>&1 & done; wait
	/usr/bin/python3 -I bake.py $name "$O" ../../../../assets/menu/gallery/$name
done
