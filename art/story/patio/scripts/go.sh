#!/bin/bash
# Genera el arte del patio con LibreSprite. Uso: go.sh [people|log|sky|yard ...]
set -e; cd "$(dirname "$0")"
WOLF=../../../characters/wolf/scripts; PANDA=../../../characters/panda/scripts; CHERRY=../../../stages/cherry/scripts; T=$(mktemp -d); OUT=../../../../assets/story/patio
LAYERS="atras brazo-lejano pierna-lejana pierna-cercana torso patas-sentado orejas cabeza cara sombrero baston mano-lejana brazo-cercano efectos"
PARTS="$WOLF/lib.js $PANDA/pieces.js $PANDA/panda.js"
sed '/^var SKY/,$d' $CHERRY/cherry_stage.js > $T/cherry.js; SCENE="$CHERRY/lib.js $T/cherry.js"
# nombre, ancho, alto, cuadros, columnas, etiquetas, capas y guiones
make(){ python3 -I $WOLF/template_frames.py $T/$1.ase $2 $3 $4 "$6" $7
 { cat $8; echo "spr.saveAs('$PWD/../$1.ase',true);"; } > $T/$1.js; libresprite -b $T/$1.ase --script $T/$1.js
 libresprite -b ../$1.ase --sheet $OUT/$1.png --sheet-width $(($2*$5)) --data $T/$1.json; }
people(){ make people 112 96 17 8 "" "$LAYERS" "$PARTS $PANDA/panda_frames.js ../../council/scripts/look.js people.js"; }
log(){ make log 120 20 1 1 "" caña "$PARTS log.js"; }
# La pagoda va entre el cielo y el patio, así que son dos dibujos
sky(){ make sky 480 270 1 1 "" cielo "$SCENE yard.js"; }
yard(){ make yard 480 270 1 1 "" patio "$SCENE yard.js"; }
for n in ${@:-people log sky yard}; do $n; done
