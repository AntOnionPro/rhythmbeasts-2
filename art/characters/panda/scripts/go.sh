#!/bin/bash
# Genera los .ase del Panda y de sus abanicos y pétalos con LibreSprite y exporta sus hojas de
# cuadros, todas a la vez. Uso: go.sh [panda|comic|fan|gust|impact|around|ring|run ...]; sin nombres las crea todas.
set -e; cd "$(dirname "$0")"
WOLF=../../wolf/scripts
TAGS="idle:0:4 blink:4:1 eat:5:3 scratch:8:2 hum:10:2 walk:12:8 run:20:8 jump:28:3 attack_1:31:4 attack_2:35:5 block:40:2 hit:42:2 launched:44:2 ko:46:8 sit:54:7 throw_near:61:3 throw_far:64:3 dance:67:6 catapulta:73:7 pertiga:80:9 flor:89:10 voltereta:99:5 aire_1:104:5 aire_2:109:5"
BODY="$WOLF/lib.js $WOLF/turn.js pieces.js panda.js panda_frames.js panda_moves.js"; PETALS="$WOLF/lib.js pieces.js panda.js petals.js"
MOVES="catapulta:0:7 pertiga:7:9 flor:16:10 voltereta:26:5 aire_1:31:5 aire_2:36:5"; BREEZE="$PETALS breeze.js panda_petals.js"
LAYERS="atras brazo-lejano pierna-lejana pierna-cercana torso patas-sentado orejas cabeza cara sombrero baston mano-lejana brazo-cercano efectos"
T=$(mktemp -d); OUT=../../../../assets/characters/panda
# nombre, ancho y alto del cuadro, columnas, cuadros, etiquetas, capas, guiones y dibujo.
make(){ local n=$1 w=$2 h=$3 c=$4 f=$5 t=$6 l=$7 js=$8 draw=$9
 python3 -I $WOLF/template_frames.py $T/$n.ase $w $h $f "$t" $l
 { cat $js; echo "$draw;spr.saveAs('$PWD/../$n.ase',true);"; } > $T/$n.js
 libresprite -b $T/$n.ase --script $T/$n.js
 libresprite -b ../$n.ase --sheet $OUT/$n.png --sheet-width $((w*c)) --data $T/$n.json; }
panda(){ make panda 112 96 8 114 "$TAGS" "$LAYERS" "$BODY" "F.forEach(function(p,f){var o=frame(p);for(var i=0;i<spr.layerCount;i++)spr.layer(i).cel(f).image.putImageData(o[spr.layer(i).name].d)})"; }
comic(){ make panda_comic 112 96 3 3 "attack:0:1 hurt:1:1 win:2:1" panda "$BODY panda_comic.js" ""; }
fan(){ make fan 48 48 10 10 "fly:0:8 floor:8:2" abanico "$PETALS" "for(var i=0;i<10;i++)(function(i){put(i,function(b){i<8?flying(b,i):resting(b,i-8)})})(i)"; }
gust(){ make gust 96 56 4 8 "blow:0:8" petalos "$PETALS" "for(var i=0;i<8;i++)(function(i){put(i,function(b){gust(b,i)})})(i)"; }
impact(){ make fan_impact 64 64 6 6 "burst:0:6" petalos "$PETALS" "for(var i=0;i<6;i++)(function(i){put(i,function(b){hit(b,i)})})(i)"; }
# Los pétalos de los combos y de los golpes en el aire, detrás y delante del cuerpo.
around(){ local l; for l in atras:back frente:front; do make panda_petals_${l#*:} 176 144 8 41 "$MOVES" ${l%:*} "$BREEZE" "DX=56;DY=56;K=.87;for(var f=0;f<41;f++){BACK=new Buf();FRONT=new Buf();AROUND[f]();spr.layer(0).cel(f).image.putImageData((spr.layer(0).name=='atras'?BACK:FRONT).d)}" & done; wait; }
# Los aros de sus combos y lo que deja al correr.
ring(){ make panda_ring 96 128 7 21 "" aros "$BREEZE" "for(var f=0;f<21;f++){BACK=FRONT=new Buf();ringFrame(Math.floor(f/7),f%7);spr.layer(0).cel(f).image.putImageData(BACK.d)}"; }
run(){ make panda_run 64 64 8 8 "run:0:8" petalos "$BREEZE" "for(var f=0;f<8;f++){BACK=FRONT=new Buf();runFrame(f);spr.layer(0).cel(f).image.putImageData(BACK.d)}"; }
PIDS=(); for n in ${@:-panda comic fan gust impact around ring run}; do $n & PIDS+=($!); done
for p in "${PIDS[@]}"; do wait $p; done
