#!/bin/bash
# Pasa los diseños de los escenarios a pixel art con LibreSprite y dibuja sus piezas animadas.
# Uso: go.sh carpeta-de-los-diseños
set -e; D=$(realpath "$1"); cd "$(dirname "$0")"; S=$PWD; A=$S/..; OUT=$S/../../../assets/stages; T=$(mktemp -d)
sheet(){ libresprite -b "$1" --sheet "$2" --sheet-width $3 --data $T/x.json; }
# stage nombre diseño colores realce contraste trama saturación
stage(){ python3 -I template_frames.py $T/$1.ase 640 360 1 "" base
 { echo "var TPL='$T/$1.ase',OUT='$A/$1/$1_stage.ase',K=$3,SHARP=$4,CON=$5,DITH=$6,SAT=$7,BELL_TPL='$T/bell.ase',BELL_OUT='$A/sky/bell.ase';"; cat $1.js pix.js; } > $T/$1.js
 libresprite -b "$D/$2" --script $T/$1.js; libresprite -b $A/$1/$1_stage.ase --save-as $OUT/$1/stage.png; }
# piece carpeta nombre ancho alto cuadros
piece(){ python3 -I template_frames.py $T/$2.ase $3 $4 $5 "" $2; { cat lib.js; echo "var OUT='$A/$1/$2.ase';"; cat $2.js; } > $T/$2.js
 libresprite -b $T/$2.ase --script $T/$2.js; sheet $A/$1/$2.ase $OUT/$1/$2.png $(($3*$5)); }
python3 -I template_frames.py $T/bell.ase 48 44 3 "" bell
stage farm granja-concepto.png 96 1.0 1.1 7 1.35
stage sky cielo-concepto.png 80 1.0 1.12 7 1.35
stage cherry cerezos-concepto.png 88 1.0 1.05 6 1.1
sheet $A/sky/bell.ase $OUT/sky/bell.png 144
piece farm wheel 84 84 4
piece farm mud 104 16 4
piece farm hay 30 22 2
piece sky flame 48 96 8
