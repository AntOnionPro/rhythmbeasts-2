// Lineas de velocidad: tres cuadros que se alternan. Dejan libres las barras de vida.
rays.sy=1.5;function free(x,y){return y>50}
for(var f=0;f<3;f++){var b=new Buf();rays(b,320,180,150,7+f*20,INK,260,90,7,free);rays(b,320,180,130,8+f*20,CREAM,285,90,5,free);spr.layer(0).cel(f).image.putImageData(b.d)}
spr.saveAs(OUT,true);
