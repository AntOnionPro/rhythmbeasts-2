#!/bin/bash
# Genera el arte de la cosecha con LibreSprite. Uso: go.sh [kim|canes|grove|ground ...]
set -e; cd "$(dirname "$0")"
WOLF=../../../characters/wolf/scripts; PANDA=../../../characters/panda/scripts; T=$(mktemp -d); OUT=../../../../assets/story/harvest
LAYERS="atras brazo-lejano pierna-lejana pierna-cercana torso patas-sentado orejas cabeza cara sombrero baston mano-lejana brazo-cercano efectos"
TAGS="idle:0:4 stretch:4:4 run:8:8 low:16:3 high:19:3 fly:22:3 spin:25:3 hurt:28:2 land:30:1 eat:31:3"
PARTS="$WOLF/lib.js $PANDA/pieces.js $PANDA/panda.js"
# nombre, ancho, alto, cuadros, columnas, etiquetas, capas y guiones
make(){ python3 -I $WOLF/template_frames.py $T/$1.ase $2 $3 $4 "$6" $7
 { cat $8; echo "spr.saveAs('$PWD/../$1.ase',true);"; } > $T/$1.js; libresprite -b $T/$1.ase --script $T/$1.js
 libresprite -b ../$1.ase --sheet $OUT/$1.png --sheet-width $(($2*$5)) --data $T/$1.json; }
kim(){ make kim 112 96 34 8 "$TAGS" "$LAYERS" "$PARTS $PANDA/panda_frames.js kim.js"; }
canes(){ make canes 192 260 1 1 "" canas "$WOLF/lib.js canes.js"; }
grove(){ make grove 256 200 1 1 "" bosque "$WOLF/lib.js grove.js"; }
ground(){ make ground 256 512 1 1 "" suelo "$WOLF/lib.js ground.js"; }
for n in ${@:-kim canes grove ground}; do $n; done
