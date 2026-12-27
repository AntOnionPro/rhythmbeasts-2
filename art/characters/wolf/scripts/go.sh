#!/bin/bash
# Genera wolf.ase, wolf_trails.ase y wolf_comic.ase con LibreSprite y exporta sus hojas de cuadros.
set -e; cd "$(dirname "$0")"
TAGS="idle:0:4 blink:4:1 stretch:5:3 scratch:8:2 look:10:2 walk:12:8 run:20:8 jump:28:3 attack_1:31:4 attack_2:35:5 block:40:2 hit:42:2 launched:44:2 ko:46:8"
T=$(mktemp -d); OUT=../../../../assets/characters/wolf
python3 -I template_frames.py $T/a.ase 112 96 54 "$TAGS" cola brazo-lejano pierna-lejana torso melena pierna-cercana cabeza cara brazo-cercano
python3 -I template_frames.py $T/b.ase 112 96 12 "attack_1:0:3 attack_1_off:3:3 attack_2:6:3 attack_2_off:9:3" zarpazo
{ cat lib.js charlib.js parts64.js wolf_frames.js; echo "F.forEach(function(p,f){var o=render(p);for(var i=0;i<spr.layerCount;i++)spr.layer(i).cel(f).image.putImageData(o[spr.layer(i).name].d)});spr.saveAs('$PWD/../wolf.ase',true);"; } > $T/a.js
{ cat lib.js charlib.js wolf_trails.js; echo "TF.forEach(function(t,f){var b=new Buf();trail(b,t[0],t[1],t[2]);spr.layer(0).cel(f).image.putImageData(b.d)});spr.saveAs('$PWD/../wolf_trails.ase',true);"; } > $T/b.js
libresprite -b $T/a.ase --script $T/a.js; libresprite -b $T/b.ase --script $T/b.js
libresprite -b ../wolf.ase --sheet $OUT/wolf.png --sheet-width 896 --data $T/d.json
libresprite -b ../wolf_trails.ase --sheet $OUT/wolf_trails.png --sheet-width 672 --data $T/e.json
# Las vinetas del inicio y del final de la pelea.
python3 -I template_frames.py $T/c.ase 112 96 3 "attack:0:1 hurt:1:1 win:2:1" lobo
{ cat lib.js charlib.js parts64.js wolf_frames.js wolf_comic.js; echo "spr.saveAs('$PWD/../wolf_comic.ase',true);"; } > $T/c.js
libresprite -b $T/c.ase --script $T/c.js
libresprite -b ../wolf_comic.ase --sheet $OUT/wolf_comic.png --sheet-width 336 --data $T/f.json
