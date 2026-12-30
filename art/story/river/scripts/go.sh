#!/bin/bash
# Genera el arte del río con LibreSprite. Uso: go.sh [people|sky|water|shore|pier|raft|reeds ...]
set -e; cd "$(dirname "$0")"
WOLF=../../../characters/wolf/scripts; PANDA=../../../characters/panda/scripts; CHERRY=../../../stages/cherry/scripts; T=$(mktemp -d); OUT=../../../../assets/story/river
LAYERS="atras brazo-lejano pierna-lejana pierna-cercana torso patas-sentado orejas cabeza cara sombrero baston mano-lejana brazo-cercano efectos"
sed '/^var SKY/,$d' $CHERRY/cherry_stage.js > $T/cherry.js; SCENE="$CHERRY/lib.js $T/cherry.js"
# nombre, ancho, alto, cuadros, columnas, etiquetas, capas y guiones
make(){ python3 -I $WOLF/template_frames.py $T/$1.ase $2 $3 $4 "$6" $7
 { cat $8; echo "spr.saveAs('$PWD/../$1.ase',true);"; } > $T/$1.js; libresprite -b $T/$1.ase --script $T/$1.js
 libresprite -b ../$1.ase --sheet $OUT/$1.png --sheet-width $(($2*$5)) --data $T/$1.json; }
people(){ make people 112 96 9 5 "" "$LAYERS" "$WOLF/lib.js $PANDA/pieces.js $PANDA/panda.js $PANDA/panda_frames.js ../../council/scripts/look.js people.js"; }
sky(){ make sky 480 270 1 1 "" cielo "$SCENE scene.js"; }
water(){ make water 480 158 1 1 "" agua "$SCENE scene.js"; }
shore(){ make shore 640 60 1 1 "" orilla "$SCENE scene.js"; }
pier(){ make pier 190 92 1 1 "" muelle "$SCENE scene.js"; }
raft(){ make raft 212 90 1 1 "" balsa "$SCENE scene.js"; }
reeds(){ make reeds 480 80 1 1 "" juncos "$SCENE scene.js"; }
for n in ${@:-people sky water shore pier raft reeds}; do $n; done
