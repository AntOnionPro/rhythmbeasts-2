#!/bin/bash
# Genera los efectos de los golpes con LibreSprite y exporta sus hojas de cuadros, todas a la vez.
# Uso: go.sh [knockout_burst|impact_ring|body_fire ...]; sin nombres las crea todas.
set -e; cd "$(dirname "$0")"; T=$(mktemp -d)
# nombre, tamaño, cuadros, ancho de la hoja, capa y otros guiones.
make(){ python3 -I template_frames.py $T/$1.ase $2 $3 $4 "" $6
 { cat lib.js charlib.js $7; echo "var OUT='$PWD/../$1.ase';"; cat $1.js; } > $T/$1.js
 libresprite -b $T/$1.ase --script $T/$1.js
 libresprite -b ../$1.ase --sheet ../../../assets/effects/$1.png --sheet-width $5 --data $T/$1.json; }
knockout_burst(){ make knockout_burst 96 96 8 768 estallido; }
impact_ring(){ make impact_ring 96 128 21 672 aro; }
# Con el mismo fuego del Cerdo.
body_fire(){ make body_fire 64 72 8 512 fuego ../../characters/pig/scripts/fire.js; }
PIDS=(); for n in ${@:-knockout_burst impact_ring body_fire}; do $n & PIDS+=($!); done
for p in "${PIDS[@]}"; do wait $p; done
