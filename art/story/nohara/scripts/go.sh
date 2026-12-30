#!/bin/bash
# Genera el arte de Nohara con LibreSprite, y el suelo con Python. Uso: go.sh [home|face|people|portraits|room|door|houses|trees|things|woods|pagodas|treasure|market|training|cherries|land|overview ...]
set -e; cd "$(dirname "$0")"
WOLF=../../../characters/wolf/scripts; PANDA=../../../characters/panda/scripts; CHERRY=../../../stages/cherry/scripts; T=$(mktemp -d); OUT=../../../../assets/story/nohara
LAYERS="atras brazo-lejano pierna-lejana pierna-cercana torso patas-sentado orejas cabeza cara sombrero baston mano-lejana brazo-cercano efectos"
PARTS="$WOLF/lib.js $PANDA/pieces.js $PANDA/panda.js"
# Las maderas, tejas y flores son las del escenario de los cerezos.
sed '/^var SKY/,$d' $CHERRY/cherry_stage.js > $T/cherry.js; SCENE="$CHERRY/lib.js $T/cherry.js"
# nombre, ancho, alto, cuadros, columnas, etiquetas, capas y guiones
make(){ python3 -I $WOLF/template_frames.py $T/$1.ase $2 $3 $4 "$6" $7
 { cat $8; echo "spr.saveAs('$PWD/../$1.ase',true);"; } > $T/$1.js; libresprite -b $T/$1.ase --script $T/$1.js
 libresprite -b ../$1.ase --sheet $OUT/$1.png --sheet-width $(($2*$5)) --data $T/$1.json; }
home(){ make home 112 96 18 6 "nap:0:2 startle:2:1 peek:3:1 chew:4:3 rise:7:3 walk:10:8" "$LAYERS" "$PARTS $PANDA/panda_frames.js home.js"; }
face(){ make face 260 220 33 6 "" cara "$PARTS face.js"; }
people(){ make people 160 912 1 1 "" gente "$PARTS people.js"; }
portraits(){ make portraits 112 96 9 9 "" "$LAYERS" "$PARTS $PANDA/panda_frames.js ../../dojo/scripts/sugi_look.js ../../council/scripts/look.js portraits.js"; }
room(){ make room 480 270 1 1 "" cuarto "$SCENE room.js"; }
door(){ make door 100 144 1 1 "" puerta "$SCENE door.js"; }
houses(){ make houses 640 320 1 1 "" casas "$SCENE houses.js"; }
trees(){ make trees 680 136 1 1 "" arboles "$SCENE trees.js"; }
things(){ make things 320 96 1 1 "" cosas "$SCENE things.js"; }
woods(){ make woods 384 112 1 1 "" bosque "$SCENE woods.js"; }
pagodas(){ make pagodas 460 294 1 1 "" pagodas "$SCENE pagodas.js"; }
treasure(){ make treasure 192 144 1 1 "" tesoro "$SCENE treasure.js"; }
market(){ make market 560 168 1 1 "" mercado "$SCENE market.js"; }
training(){ make training 448 104 1 1 "" entrenan "$PARTS training.js"; }
cherries(){ python3 relief.py $OUT; }
# La forma de cada tierra sale del mapa de la introducción.
land(){ MAP=../../scripts; { echo 'var W=640,H=360;'; sed 1d $MAP/lib.js; sed -n '3,14p' $MAP/map.js; cat land.js; } > $T/land.js; node $T/land.js > $T/land.txt; python3 land.py $T/land.txt; }
# Después de cambiar el suelo, los árboles o las casas. Abre el juego un momento.
overview(){ trap 'rm -rf ../../../../foto_tmp' EXIT; mkdir ../../../../foto_tmp; echo '[gd_scene format=3]
[ext_resource type="Script" path="res://art/story/nohara/scripts/overview.gd" id="1"]
[node name="Foto" type="Node"]
script = ExtResource("1")' > ../../../../foto_tmp/foto.tscn; timeout -k 3 40 godot --path ../../../.. --resolution 320x180 res://foto_tmp/foto.tscn; }
for n in ${@:-home face people portraits room door houses trees things woods pagodas treasure market training cherries land overview}; do $n; done
