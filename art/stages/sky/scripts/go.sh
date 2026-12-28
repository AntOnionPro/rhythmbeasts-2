#!/bin/bash
# Genera el escenario, la campana y el fuego con LibreSprite.
set -e; cd "$(dirname "$0")"; OUT=${OUT:-../../../../assets/stages/sky}; T=$(mktemp -d)
piece(){ python3 -I template_frames.py $T/$1.ase $2 $3 $4 "" $1
 { cat lib.js; echo "var OUT='$PWD/../$1.ase';"; cat $1.js; } > $T/$1.js; libresprite -b $T/$1.ase --script $T/$1.js
 libresprite -b ../$1.ase --sheet "$OUT/$1.png" --sheet-width $(($2*$4)) --data $T/x.json; }
piece bell 48 44 3
piece flame 48 96 8
python3 -I template.py $T/stage.ase 640 360 cielo nubes picos acantilados mar pisos arcos ruinas pino suelo contorno
{ cat lib.js; echo "var OUT='$PWD/../sky_stage.ase';"; cat sky_stage.js; } > $T/stage.js; libresprite -b $T/stage.ase --script $T/stage.js; libresprite -b ../sky_stage.ase --save-as $OUT/stage.png
