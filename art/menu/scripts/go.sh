#!/bin/bash
# Genera la fuente del menu: las letras de font.ase y los signos que dibuja font.py.
cd "$(dirname "$0")"
F=../../../assets/fonts/menu; w=$(mktemp -d); trap 'rm -rf "$w"' EXIT
libresprite -b ../font.ase --save-as "$w/letters.png" >/dev/null 2>&1
python3 -I font.py "$w/letters.png" $F/menu_font.png ../font_letters.fnt $F/menu_font.fnt
