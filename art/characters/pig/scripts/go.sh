#!/bin/bash
# Genera los .ase del Cerdo y de su fuego con LibreSprite y exporta sus hojas de cuadros, todas a la
# vez. Uso: go.sh [pig|comic|fireball|impact|flames|blaze|rocket|ring|run ...]; sin nombres las crea todas.
set -e; cd "$(dirname "$0")"
WOLF=../../wolf/scripts
TAGS="idle:0:4 blink:4:1 laugh:5:3 fists:8:2 play:10:2 walk:12:8 run:20:8 jump:28:3 attack_1:31:4 attack_2:35:5 block:40:2 hit:42:2 launched:44:2 ko:46:8 special:54:7 flames:61:4 dive:65:5 emerge:70:5 cohete:75:7 llamarada:82:9 meteoro:91:12 aire_1:103:4 aire_2:107:5"
MOVES="cohete:0:7 llamarada:7:9 meteoro:16:12 aire_1:28:4 aire_2:32:5"
BODY="$WOLF/lib.js $WOLF/turn.js fire.js pig.js pig_frames.js pig_moves.js"; FIRE="$WOLF/lib.js fire.js"
T=$(mktemp -d); OUT=../../../../assets/characters/pig
# nombre, ancho y alto del cuadro, columnas, cuadros, etiquetas, capas, guiones y dibujo.
make(){ local n=$1 w=$2 h=$3 c=$4 f=$5 t=$6 l=$7 js=$8 draw=$9
 python3 -I $WOLF/template_frames.py $T/$n.ase $w $h $f "$t" $l
 { cat $js; echo "$draw;spr.saveAs('$PWD/../$n.ase',true);"; } > $T/$n.js
 libresprite -b $T/$n.ase --script $T/$n.js
 libresprite -b ../$n.ase --sheet $OUT/$n.png --sheet-width $((w*c)) --data $T/$n.json; }
pig(){ make pig 112 96 8 112 "$TAGS" "cola brazo-lejano pierna-lejana torso pierna-cercana cabeza cara brazo-cercano efectos lodo" "$BODY" "F.forEach(function(p,f){var o=frame(p);for(var i=0;i<spr.layerCount;i++)spr.layer(i).cel(f).image.putImageData(o[spr.layer(i).name].d)})"; }
comic(){ make pig_comic 112 96 3 3 "attack:0:1 hurt:1:1 win:2:1" cerdo "$BODY pig_comic.js" ""; }
fireball(){ make fireball 112 48 3 6 "fly:0:6" fuego "$FIRE" "for(var i=0;i<6;i++)(function(i){put(i,function(b){fireball(b,90,24,1,i/6)})})(i)"; }
impact(){ make fireball_impact 80 80 6 6 "burst:0:6" fuego "$FIRE" "for(var i=0;i<6;i++)(function(i){put(i,function(b){burst(b,40,40,i/5.5)})})(i)"; }
# El fuego de los combos y de los golpes en el aire, detrás y delante del cuerpo, y el puño que vuela.
blaze(){ for l in atras:back frente:front; do make pig_fire_${l#*:} 176 144 8 37 "$MOVES" ${l%:*} "$FIRE heat.js pig_fire.js" "" & done; wait; }
rocket(){ make pig_rocket 112 40 5 10 "leave:0:2 go:2:6 back:8:2" cohete "$WOLF/lib.js fire.js pig.js pig_rocket.js" ""; }
# Los aros de sus combos y lo que deja al correr.
ring(){ make pig_ring 96 128 7 21 "" aros "$FIRE heat.js pig_ring.js" ""; }
run(){ make pig_run 64 64 8 8 "run:0:8" brasas "$FIRE heat.js pig_run.js" ""; }
# Cada cuadro se repite a lo ancho del piso.
flames(){ make flames 96 64 1 14 "start:0:3 burn:3:8 end:11:3" fuego "$FIRE" "[.18,.45,.78].forEach(function(g,i){put(i,function(b){floorFire(b,i+5,g)})});for(var i=0;i<8;i++)(function(i){put(3+i,function(b){floorFire(b,i,1)})})(i);[.7,.4,.16].forEach(function(g,i){put(11+i,function(b){floorFire(b,i,g)})})"; }
PIDS=(); for n in ${@:-pig comic fireball impact flames blaze rocket ring run}; do $n & PIDS+=($!); done
for p in "${PIDS[@]}"; do wait $p; done
