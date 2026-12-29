#!/bin/bash
# Dibuja con LibreSprite las piezas del álbum y las guarda en assets/album. Las fotos se
# componen con el arte del juego.
set -e; cd "$(dirname "$0")"; G=$(realpath ../../../assets); D=$G/album; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$D/cards" "$D/photos"
L="table book tabs photo tape bits ramps cards shapes font"
python3 -I template.py "$T/a.ase" 860 400 1 $L
python3 -I photos.py "$G" "$T/img.js"
{ cat lib.js "$T/img.js" album_lib.js; echo "var OUT='$(realpath ..)/pieces.ase';"; cat pieces.js; } > "$T/a.js"
libresprite -b "$T/a.ase" --script "$T/a.js" > "$T/log" 2>&1; if grep -iE 'error|exception|NO LAYER' "$T/log"; then exit 1; fi
for l in $L; do libresprite -b --layer $l ../pieces.ase --sheet "$T/$l.png" --data "$T/$l.json" >/dev/null 2>&1 & done; wait
c() { magick "$T/$1.png" -crop "$2" +repage -strip "PNG32:$D/$3.png"; }
c table 860x400+0+0 table; c book 640x360+0+0 book; c tabs 525x56+0+0 tabs; c tabs 49x7+0+56 icons
c photo 210x130+353+52 photo; c tape 236x32+340+44 tape; c ramps 6x9+0+0 ramps
c bits 58x58+10+10 slot_small; c bits 74x43+130+10 slot_wide; c bits 108x98+260+10 slot_big
c bits 68x68+5+125 cursor_small; c bits 84x53+125+125 cursor_wide; c bits 118x108+255+125 cursor_big
magick "$T/bits.png" -crop 60x14+441+9 +repage -trim +repage -strip "PNG32:$D/new.png"
c bits 35x35+503+43 stamp; c bits 40x13+560+10 counter; c bits 8x7+610+10 dot_on; c bits 7x7+620+10 dot_off; c bits 7x7+630+10 news; c bits 20x24+640+10 question
i=0; for n in wolf pig panda eagle turtle lava cherry farm sky beach eruption oink petals hunt acid_storm steel_resolve cerezos_y_bambu rapid_response; do
  s=62x62; case $n in lava|cherry|farm|sky|beach) s=78x47;; esac
  c cards $s+$((i % 8 * 80))+$((i / 8 * 70)) cards/$n; i=$((i + 1)); done
i=0; for n in wolf pig panda eagle turtle; do c shapes 36x36+$((i * 40))+0 cards/${n}_shape; i=$((i + 1)); done
F=$G/fonts/album; mkdir -p "$F"; magick "$T/font.png" -crop 144x78+0+0 +repage -strip "PNG32:$F/album_font.png"
{ echo 'info face="RhythmBeastsAlbum" size=8 bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=0,0 outline=0'
  echo 'common lineHeight=11 base=8 scaleW=144 scaleH=78 pages=1 packed=0'; echo 'page id=0 file="album_font.png"'
  echo "chars count=$(($(grep -c GLYPH "$T/log") + 1))"; echo 'char id=32 x=0 y=0 width=0 height=0 xoffset=0 yoffset=0 xadvance=3 page=0 chnl=15'
  grep -o 'GLYPH.*' "$T/log" | while read -r _ i x y w; do echo "char id=$i x=$x y=$y width=9 height=13 xoffset=-1 yoffset=-2 xadvance=$((w + 1)) page=0 chnl=15"; done; } > "$F/album_font.fnt"
