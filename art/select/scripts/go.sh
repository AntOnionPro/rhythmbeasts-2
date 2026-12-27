#!/bin/bash
cd "$(dirname "$0")"
run(){ n=$1; w=$2; h=$3; shift 3; python3 -I template.py tpl-$n.ase $w $h "$@"; { cat lib.js charlib.js wolf_head.js question.js die.js; echo "var PIG=(function(){"; cat ../../characters/pig/scripts/pig.js; echo "return function(x,y,p){DX=x;DY=y;return render(p)}})();"; echo "var PANDA=(function(){"; cat ../../characters/panda/scripts/{pieces,panda}.js; echo "return function(x,y,p){DX=x;DY=y;K=1;return render(p)}})();"; echo "var EAGLE=(function(){"; cat ../../characters/eagle/scripts/{pieces,eagle}.js; echo "return function(x,y,p){DX=x;DY=y;K=1;return render(p)}})();"; echo "var OUT='$PWD/$n.ase';"; cat $n.js; } > run-$n.js
libresprite -b tpl-$n.ase --script run-$n.js 2>&1 | grep -E 'Error|at '; libresprite -b --all-layers $n.ase --save-as $n.png >/dev/null 2>&1; }
run hall 860 400 muro arcos piso
run frame 316 90 marco
run unknown 52 72 figura
run random 52 72 figura
run random_small 52 52 figura
run portraits 260 52 fondo figura
run sky 640 360 cielo montes nubes
# Las caras de la pelea.
libresprite -b --all-layers --layer figura portraits.ase --save-as faces.png >/dev/null 2>&1; magick faces.png -crop 36x36+7+2 +repage -strip PNG32:wolf_portrait.png; magick faces.png -crop 36x36+168+2 +repage -strip PNG32:pig_portrait.png; magick faces.png -crop 36x36+63+1 +repage -strip PNG32:panda_portrait.png; magick faces.png -crop 36x36+218+2 +repage -strip PNG32:eagle_portrait.png
