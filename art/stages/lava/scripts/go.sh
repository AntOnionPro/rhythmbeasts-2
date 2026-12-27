#!/bin/bash
# Dibuja con LibreSprite el escenario de lava y sus cascadas. Con "erupcion" solo dibuja la del combo.
set -e; cd "$(dirname "$0")"; OUT=../../../../assets/stages/lava; T=$(mktemp -d)
fall(){ python3 -I template_frames.py $T/$1.ase $2 $3 8 "" chorro salpicadura
 { cat lib.js charlib.js; echo "var X0=$4,X1=$5,SEED=$6,OUT='$PWD/../$1.ase';"; cat lava_falls.js; } > $T/$1.js; libresprite -b $T/$1.ase --script $T/$1.js
 libresprite -b --layer chorro ../$1.ase --sheet "$OUT/$1.png" --sheet-width $(($2*8)) --data $T/x.json; libresprite -b --layer salpicadura ../$1.ase --sheet "$OUT/$1_splash.png" --sheet-width $(($2*8)) --data $T/x.json; }
burst(){ python3 -I template_frames.py $T/burst.ase 128 104 16 "" erupcion
 { cat lib.js charlib.js; echo "var OUT='$PWD/../burst.ase';"; cat lava_burst.js; } > $T/burst.js; libresprite -b $T/burst.ase --script $T/burst.js
 libresprite -b ../burst.ase --sheet "$OUT/burst.png" --sheet-width 1024 --data $T/x.json; }
burst; [ "$1" = erupcion ] && exit
fall fall_high 80 128 25 54 67
fall fall_cave 64 66 20 44 61
python3 -I template.py $T/stage.ase 640 360 cielo horizonte acueducto lava rocas roca-derecha columna roca-izquierda techo santuario cuevas pisos contorno
{ cat lib.js; echo "var OUT='$PWD/../lava_stage.ase';"; cat lava_stage.js; } > $T/stage.js; libresprite -b $T/stage.ase --script $T/stage.js; libresprite -b ../lava_stage.ase --save-as $OUT/stage.png
