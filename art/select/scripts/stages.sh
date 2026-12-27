#!/bin/bash
# Miniaturas de la eleccion: los cuatro escenarios de stage_thumbs.png y, en el centro, una
# franja de cada uno con el dado encima. Uso: stages.sh miniaturas dado salida
set -e
t=$1; w=$(mktemp -d); trap 'rm -rf "$w"' EXIT
for i in 0 1 2 3; do
  magick "$t" -crop 112x63+$((i * 112))+0 +repage "$w/$i.png"
  a=$((i * 28 + 10)); b=$((a + 28)); [ $i = 0 ] && a=-30; [ $i = 3 ] && b=150
  magick -size 112x63 xc:black -fill white +antialias -draw "polygon $a,0 $b,0 $((b - 20)),63 $((a - 20)),63" "$w/m.png"
  magick "$w/$i.png" "$w/m.png" -alpha off -compose CopyOpacity -composite "$w/s$i.png"
done
magick -size 112x63 xc:'#0c0916' "$w"/s[0-3].png -layers flatten -modulate 62,80 "$2" -geometry +30+5 -composite "$w/r.png"
magick "$w/0.png" "$w/1.png" "$w/r.png" "$w/2.png" "$w/3.png" +append -strip PNG32:"$3"
