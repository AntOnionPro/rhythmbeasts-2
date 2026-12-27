// Globos de los retos: el de P1 apunta a la derecha y el de P2 a la izquierda.
[['d8362c',33,1],['2672c0',35,-1]].forEach(function(o,f){var b=new Buf(),cx=W/2-2,cy=70;bubble(b,cx,cy,134,60,cx+60*o[2],cy+84,hex(o[0]),o[1]);spr.layer(0).cel(f).image.putImageData(b.d)});
spr.saveAs(OUT,true);
