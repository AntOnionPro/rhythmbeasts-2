#!/bin/bash
# Genera el estallido del KO con LibreSprite y exporta su hoja de cuadros.
set -e; cd "$(dirname "$0")"; T=$(mktemp -d)
python3 -I template_frames.py $T/a.ase 96 96 8 "" estallido
{ cat lib.js charlib.js; echo "var OUT='$PWD/../knockout_burst.ase';"; cat knockout_burst.js; } > $T/a.js
libresprite -b $T/a.ase --script $T/a.js
libresprite -b ../knockout_burst.ase --sheet ../../../assets/effects/knockout_burst.png --sheet-width 768 --data $T/d.json
