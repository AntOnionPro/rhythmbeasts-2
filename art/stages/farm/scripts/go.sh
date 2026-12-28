#!/bin/bash
# Genera el escenario, la rueda del molino, el lodo y la paja con LibreSprite.
set -e; cd "$(dirname "$0")"; OUT=${OUT:-../../../../assets/stages/farm}; T=$(mktemp -d)
piece(){ python3 -I template_frames.py $T/$1.ase $2 $3 $4 "" $1
 { cat lib.js; echo "var OUT='$PWD/../$1.ase';"; cat $1.js; } > $T/$1.js; libresprite -b $T/$1.ase --script $T/$1.js
 libresprite -b ../$1.ase --sheet "$OUT/$1.png" --sheet-width $(($2*$4)) --data $T/x.json; }
piece wheel 84 84 4
piece mud 72 22 4
piece hay 30 22 2
python3 -I template.py $T/stage.ase 640 360 cielo nubes campo arbol granero torre estructura objetos suelo contorno
{ cat lib.js; echo "var OUT='$PWD/../farm_stage.ase';"; cat farm_stage.js; } > $T/stage.js; libresprite -b $T/stage.ase --script $T/stage.js; libresprite -b ../farm_stage.ase --save-as $OUT/stage.png
