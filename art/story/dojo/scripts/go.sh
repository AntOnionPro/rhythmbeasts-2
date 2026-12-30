#!/bin/bash
# Genera el arte del dojo con LibreSprite. Uso: go.sh [poses|sugi|hall|floor ...]
set -e; cd "$(dirname "$0")"
WOLF=../../../characters/wolf/scripts; PANDA=../../../characters/panda/scripts; CHERRY=../../../stages/cherry/scripts; T=$(mktemp -d); OUT=../../../../assets/story/dojo
LAYERS="atras brazo-lejano pierna-lejana pierna-cercana torso patas-sentado orejas cabeza cara sombrero baston mano-lejana brazo-cercano efectos"
PARTS="$WOLF/lib.js $PANDA/pieces.js $PANDA/panda.js"
sed '/^var SKY/,$d' $CHERRY/cherry_stage.js > $T/cherry.js; SCENE="$CHERRY/lib.js $T/cherry.js"
# nombre, ancho, alto, cuadros, columnas, etiquetas, capas y guiones
make(){ python3 -I $WOLF/template_frames.py $T/$1.ase $2 $3 $4 "$6" $7
 { cat $8; echo "spr.saveAs('$PWD/../$1.ase',true);"; } > $T/$1.js; libresprite -b $T/$1.ase --script $T/$1.js
 libresprite -b ../$1.ase --sheet $OUT/$1.png --sheet-width $(($2*$5)) --data $T/$1.json; }
poses(){ make poses 112 96 13 8 "" "$LAYERS" "$PARTS $PANDA/panda_frames.js poses.js"; }
sugi(){ make sugi 112 96 27 8 "" "$LAYERS" "$PARTS $PANDA/panda_frames.js sugi_look.js sugi.js"; }
hall(){ make hall 512 216 1 1 "" sala "$SCENE hall.js"; }
floor(){ make floor 256 128 1 1 "" piso "$SCENE floor.js"; }
for n in ${@:-poses sugi hall floor}; do $n; done
