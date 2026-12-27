#!/bin/bash
# Genera el bambú y el tambor con LibreSprite.
set -e; cd "$(dirname "$0")"; OUT=../../../../assets/stages/cherry; T=$(mktemp -d)
object(){ python3 -I template_frames.py $T/$1.ase $2 44 3 "" $1
 { cat lib.js charlib.js; echo "var OUT='$PWD/../$1.ase';"; cat $1.js; } > $T/$1.js; libresprite -b $T/$1.ase --script $T/$1.js
 libresprite -b ../$1.ase --sheet "$OUT/$1.png" --sheet-width $(($2*3)) --data $T/x.json; }
object spring 64
object drum 48
