#!/bin/bash
cd "$(dirname "$0")"
run(){ n=$1; w=$2; h=$3; shift 3; python3 -I template.py tpl-$n.ase $w $h "$@"; { cat lib.js charlib.js wolf_head.js; echo "var OUT='$PWD/$n.ase';"; cat $n.js; } > run-$n.js
libresprite -b tpl-$n.ase --script run-$n.js 2>&1 | grep -E 'Error|at '; libresprite -b --all-layers $n.ase --save-as $n.png >/dev/null 2>&1; }
run hall 640 360 muro arcos cadenas piso marco
run portraits 208 52 fondo figura
run sky 640 360 cielo montes nubes
