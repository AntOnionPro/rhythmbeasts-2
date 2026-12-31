#!/bin/bash
# Genera los .ase del Lobo con LibreSprite y exporta sus hojas de cuadros. Cada hoja va por separado
# y todas a la vez. Uso: go.sh [wolf|trails|fists|air|comic ...]; sin nombres las crea todas.
set -e; cd "$(dirname "$0")"
TAGS="idle:0:4 blink:4:1 stretch:5:3 scratch:8:2 look:10:2 walk:12:8 run:20:8 jump:28:3 attack_1:31:4 attack_2:35:5 block:40:2 hit:42:2 launched:44:2 ko:46:8 special:54:6 colmillo:60:7 acecho:67:11 luna:78:9 aire_1:87:4 aire_2:91:6"
TRAILS="attack_1:0:3 attack_1_off:3:3 attack_2:6:3 attack_2_off:9:3 special_far:12:3 special_far_hot:15:3 special_near:18:3 special_near_hot:21:3"
BODY="lib.js turn.js charlib.js parts64.js wolf_frames.js wolf_moves.js"
MOVES="colmillo:0:7 acecho:7:11 luna:18:9 aire_1:27:4 aire_2:31:6"
T=$(mktemp -d); OUT=../../../../assets/characters/wolf
# nombre, ancho de la hoja, cuadros, etiquetas, capas, guiones y dibujo.
make(){ local n=$1 w=$2 f=$3 t=$4 l=$5 js=$6 draw=$7
 python3 -I template_frames.py $T/$n.ase ${SIZE:-112 96} $f "$t" $l
 { cat $js; echo "$draw;spr.saveAs('$PWD/../$n.ase',true);"; } > $T/$n.js
 libresprite -b $T/$n.ase --script $T/$n.js
 libresprite -b ../$n.ase --sheet $OUT/$n.png --sheet-width $w --data $T/$n.json; }
wolf(){ make wolf 896 97 "$TAGS" "cola brazo-lejano pierna-lejana torso melena pierna-cercana cabeza cara brazo-cercano" "$BODY" "F.forEach(function(p,f){var o=render(p);for(var i=0;i<spr.layerCount;i++)spr.layer(i).cel(f).image.putImageData(o[spr.layer(i).name].d)})"; }
trails(){ make wolf_trails 672 24 "$TRAILS" zarpazo "lib.js charlib.js wolf_trails.js" "TF.forEach(function(t,f){var b=new Buf();t[0]==3?rake(b,t[3],t[1],t[2]):trail(b,t[0],t[1],t[2]);spr.layer(0).cel(f).image.putImageData(b.d)})"; }
fists(){ make wolf_fists 896 97 "$TAGS" puños "$BODY wolf_fists.js" ""; }
# El aire de los combos y de los golpes en el aire, detrás y delante del cuerpo.
air(){ SIZE="176 144" make wolf_air_back 1408 37 "$MOVES" atras "lib.js wolf_air.js" ""; SIZE="176 144" make wolf_air_front 1408 37 "$MOVES" frente "lib.js wolf_air.js" ""; }
# Las viñetas del inicio y del final de la pelea.
comic(){ make wolf_comic 336 3 "attack:0:1 hurt:1:1 win:2:1" lobo "$BODY wolf_comic.js" ""; }
PIDS=(); for n in ${@:-wolf trails fists air comic}; do $n & PIDS+=($!); done
for p in "${PIDS[@]}"; do wait $p; done
