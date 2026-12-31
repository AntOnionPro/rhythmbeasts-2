#!/bin/bash
# Dibuja con LibreSprite las piezas del agujero negro y las pone en assets.
set -e; cd "$(dirname "$(readlink -f "$0")")"; A=$(dirname "$PWD"); O=$(realpath ../../../../assets/stages/blackhole); T=$(mktemp -d); trap 'rm -rf $T' EXIT
one(){ python3 -I template.py $T/$1.ase $2 $3 $4; { cat lib.js comun.js letras-juego.js piezas.js; echo "$5"; echo "spr.saveAs('$A/$1.ase',true);"; } > $T/$1.js
 timeout 100 libresprite -b $T/$1.ase --script $T/$1.js 2>&1 | grep -iE "exception|ReferenceError|TypeError" || true; libresprite -b $A/$1.ase --save-as $O/$1.png >/dev/null 2>&1; }
PUT="function put(b,n,x,y,s,on){var t=new Buf();word(t,n,x,y,s,on);for(var k=0;k<W*H*4;k+=4)if(t.d[k+3])for(var c=0;c<4;c++)b.d[k+c]=t.d[k+c]}"
one rings 2048 560 anillos "draw('anillos',function(b){for(var y=0;y<H;y++)for(var x=0;x<W;x++)b.set(x,y,nacar(x/W,y+.5,x,y))});" &
one ink 640 360 tinta "" &
one stones 640 360 piedras "draw('piedras',function(b){SH.forEach(function(p,i){var r=p[2]-1,n=neon(p[0]/W);for(var y=-r;y<=r;y++)for(var x=-r;x<=r;x++){var a=Math.abs(x)*(.8+hash(i,1,4)*.6)+Math.abs(y)*(.8+hash(i,2,4)*.5);if(a<=r)b.set(p[0]+x,p[1]+y,a>r-1.3?n:FACE[2+(x+y>0?0:2)])}})});" &
one letters 672 208 letras "$PUT draw('letras',function(b){for(var i=0;i<6;i++)for(var o=0;o<2;o++)put(b,'b'+i,i*112+18,10+o*104,51,o)});" &
one orbit 336 168 pares "$PUT draw('pares',function(b){['rh','yt','hm'].forEach(function(n,i){for(var o=0;o<2;o++)put(b,n,i*112+10,8+o*84,[62,64,63][i],o)})});" & wait
