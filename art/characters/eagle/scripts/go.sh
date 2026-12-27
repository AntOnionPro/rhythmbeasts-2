#!/bin/bash
# Genera los .ase del Águila y de su viento con LibreSprite y exporta sus hojas de cuadros, todas
# a la vez. Uso: go.sh [eagle|comic|whirl|gust|dizzy|shadow ...]; sin nombres las crea todas.
set -e; cd "$(dirname "$0")"
WOLF=../../wolf/scripts
TAGS="idle:0:4 blink:4:1 preen:5:3 shake:8:2 look:10:2 walk:12:8 run:20:8 jump:28:3 attack_1:31:4 attack_2:35:5 block:40:2 hit:42:2 launched:44:2 ko:46:8 glide:54:4 air_jump:58:3 lift:61:3 stun:64:3 meditate:67:5 takeoff:72:2 dive:74:2"
BODY="$WOLF/lib.js pieces.js eagle.js eagle_frames.js"; WIND="$WOLF/lib.js pieces.js eagle.js wind.js"
LAYERS="atras cola ala-lejana pierna-lejana pierna-cercana torso cabeza ala-cercana efectos"
T=$(mktemp -d); OUT=../../../../assets/characters/eagle
# nombre, ancho y alto del cuadro, columnas, cuadros, etiquetas, capas, guiones y dibujo.
make(){ local n=$1 w=$2 h=$3 c=$4 f=$5 t=$6 l=$7 js=$8 draw=$9
 python3 -I $WOLF/template_frames.py $T/$n.ase $w $h $f "$t" $l
 { cat $js; echo "$draw;spr.saveAs('$PWD/../$n.ase',true);"; } > $T/$n.js
 libresprite -b $T/$n.ase --script $T/$n.js
 libresprite -b ../$n.ase --sheet $OUT/$n.png --sheet-width $((w*c)) --data $T/$n.json; }
each(){ echo "for(var i=0;i<$1;i++)(function(i){put(i,function(b){$2(b,i)})})(i)"; }
eagle(){ make eagle 112 96 8 76 "$TAGS" "$LAYERS" "$BODY" "F.forEach(function(p,f){var o=frame(p);for(var i=0;i<spr.layerCount;i++)spr.layer(i).cel(f).image.putImageData(o[spr.layer(i).name].d)})"; }
comic(){ make eagle_comic 112 96 3 3 "attack:0:1 hurt:1:1 win:2:1" aguila "$BODY eagle_comic.js" ""; }
whirl(){ make whirl 64 80 6 12 "warning:0:4 whirl:4:8" viento "$WIND" "$(each 12 whirl)"; }
gust(){ make gust 64 40 6 6 "blow:0:6" viento "$WIND" "$(each 6 gust)"; }
dizzy(){ make dizzy 48 20 6 6 "turn:0:6" estrellas "$WIND" "$(each 6 dizzy)"; }
shadow(){ make shadow 64 16 3 3 "search:0:1 locked:1:2" sombra "$WIND" "$(each 3 shadow)"; }
PIDS=(); for n in ${@:-eagle comic whirl gust dizzy shadow}; do $n & PIDS+=($!); done
for p in "${PIDS[@]}"; do wait $p; done
