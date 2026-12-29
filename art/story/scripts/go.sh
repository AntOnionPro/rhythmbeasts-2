#!/bin/bash
# Dibuja con LibreSprite el mapa y la introducción de la historia, y guarda sus capas en
# assets/story. Uso: go.sh [map|space|planet|biomes|clouds], o una sola
# escena de biomes: go.sh desert
set -e; cd "$(dirname "$0")"; G=$(realpath ../../..)/assets/story; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$G/map" "$G/intro"
MAP="mar:sea agua0:water_0 agua1:water_1 agua2:water_2 agua3:water_3 selva:jungle atenas:atenas nohara:nohara cristal:crystals pantano:swamp otono:autumn playa:beach parque:park desierto:desert robots:robots catania:catania corn:corn_valley puentes:bridges niebla:fog niebla-pantano:swamp_fog nieve:snow lluvia:rain humo0:smoke_0 humo1:smoke_1 humo2:smoke_2 candados:lock"
SPACE="nebulosa:nebula estrellas-lejos0:far_stars_0 estrellas-lejos1:far_stars_1 estrellas-cerca0:near_stars_0 estrellas-cerca1:near_stars_1 galaxia-grande:big_galaxy galaxias:galaxies luna:moon"
PLANET="tierra:earth nubes:earth_clouds"
# Las escenas de biomes.js: cada una va en su propio .ase y se dibujan a la vez
SCENES="ocean ice desert savanna volcano storm"
declare -A LAYERS=(
 [ocean]="oceano-cielo:ocean_sky oceano-lejos:ocean_far oceano-medio:ocean_middle oceano-cerca:ocean_near aleta0:fin_0 aleta1:fin_1 aves0:birds_0 aves1:birds_1"
 [ice]="hielo-cielo:ice_sky aurora0:aurora_0 aurora1:aurora_1 hielo-lejos:ice_far hielo-medio:ice_middle hielo-pinos:ice_trees hielo-cerca:ice_near copos0:snowflakes_0 copos1:snowflakes_1"
 [desert]="desierto-cielo:desert_sky desierto-lejos:desert_far brillo-sol:sun_glow desierto-medio:desert_middle desierto-cerca:desert_near"
 [savanna]="sabana-cielo:savanna_sky sabana-lejos:savanna_far sabana-medio:savanna_middle sabana-cerca:savanna_near"
 [volcano]="volcan-cielo:volcano_sky volcan-lejos:volcano_far volcan-medio:volcano_middle volcan-cerca:volcano_near brasas:embers"
 [storm]="tormenta-cielo:storm_sky tormenta-nubes0:storm_clouds_0 tormenta-nubes1:storm_clouds_1 gotas0:raindrops_0 gotas1:raindrops_1 rayo0:bolt_0 rayo1:bolt_1 rayo2:bolt_2 bruma-mar:sea_mist"
)
# run nombre ancho alto carpeta ajustes capas...
run() {
  n=$1 w=$2 h=$3 d=$4 set=$5; shift 5
  python3 -I template.py "$T/$n.ase" "$w" "$h" 1 "${@%%:*}"
  { cat lib.js sprites.js; echo "$set;var OUT='$(realpath ..)/$n.ase';"; cat "${JS:-$n}.js"; } > "$T/$n.js"
  libresprite -b "$T/$n.ase" --script "$T/$n.js" > "$T/$n.log" 2>&1
  if grep -iE 'error|exception|NO LAYER|SIN PUENTE' "$T/$n.log"; then return 1; fi
  printf '%s\n' "$@" | N=$n D=$G/$d T=$T xargs -P 6 -I{} bash -c 'l={}; libresprite -b --layer "${l%%:*}" "../$N.ase" --sheet "$T/$N-${l##*:}.png" --data "$T/$N-${l##*:}.json" >/dev/null 2>&1; magick "$T/$N-${l##*:}.png" -strip "PNG32:$D/${l##*:}.png"'
}
BIG="SW=460;SH=300;OX=230;OY=280;HAY_PIE=false"
P=()
A=" ${*:-map space planet biomes clouds} "
for p in ${A/ biomes / $SCENES }; do case $p in
  map) { run map 640 360 map "var PUENTES=[[7,4,false,164],[4,8,false,164],[5,4,true,356],[0,7,true,204],[7,2,true,196],[1,8,true,446],[8,3,true,446]],CAND=[[320,43]]" $MAP
    magick "$G/map/lock.png" -trim +repage -strip "PNG32:$G/map/lock.png"; } & ;;
  space) { run space 960 360 intro "$BIG" $SPACE
    for i in moon; do magick "$G/intro/$i.png" -crop 60x60+450+150 +repage -strip "PNG32:$G/intro/$i.png"; done; } & ;;
  clouds) run clouds 1400 360 intro "$BIG" clouds:clouds & ;;
  planet) run planet 1024 512 intro "$BIG" $PLANET & ;;
  ocean|ice|desert|savanna|volcano|storm) { JS=biomes run "$p" 960 360 intro "$BIG;PARTE=true" ${LAYERS[$p]}
    for i in sun_glow:336x336+312+12 fin_0:60x32+440+158 fin_1:60x32+440+158 bolt_0:220x270+370+0 bolt_1:220x270+370+0 bolt_2:220x270+370+0 birds_0:80x80+425+140 birds_1:80x80+425+140; do
      case " ${LAYERS[$p]} " in *":${i%%:*} "*) magick "$G/intro/${i%%:*}.png" -crop "${i##*:}" +repage -strip "PNG32:$G/intro/${i%%:*}.png" ;; esac
    done; } & ;;
esac; P+=($!); done
for p in "${P[@]}"; do wait "$p"; done
