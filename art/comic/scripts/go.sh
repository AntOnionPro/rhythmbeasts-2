#!/bin/bash
# Genera con LibreSprite la fuente y los dibujos de comic, y exporta sus hojas.
set -e; cd "$(dirname "$0")"; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; O=../../../assets/comic
make(){ n=$1; w=$2; h=$3; f=$4; shift 4; python3 -I template_frames.py $T/$n.ase $w $h $f "" "$@"
 { cat lib.js shapes.js; echo "var OUT='$PWD/../$n.ase';"; cat $n.js; } > $T/$n.js
 libresprite -b $T/$n.ase --script $T/$n.js | grep -E 'Error|NO LAYER' || true
 libresprite -b ../$n.ase --sheet $O/$n.png --sheet-width $((w*f)) --data $T/$n.json > /dev/null; }
make burst 500 186 1 estallido & make lines 640 360 3 lineas & make bubble 290 166 2 globo &
make finish 640 360 1 fondo impacto marco & make winner 296 348 2 marco & wait
# Alto, grosor, contorno, sombra y borde.
python3 -I font.py big 48 .15 5 5 3 & python3 -I font.py medium 34 .15 4 4 2 &
python3 -I font.py small 20 .15 2 2 2 & python3 -I font.py tiny 15 .125 3 2 2 & wait
