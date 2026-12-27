// Rueda del molino: 4 cuadros entre un aspa y la siguiente.
var WD=pal('2c1830 6a4a64 b08c98 e4ccc0 fcf0e0');
for(var f=0;f<4;f++){var b=new Buf(),c=41.5;for(var y=0;y<H;y++)for(var x=0;x<W;x++){var u=x-c,v=y-c,d=Math.hypot(u,v),a=(Math.atan2(v,u)-f*Math.PI/32+Math.PI*4)%(Math.PI/8),k=Math.floor((Math.atan2(v,u)-f*Math.PI/32+Math.PI*4)/(Math.PI/8)),w=(a-Math.PI/16)*d,hw=2+(d-13)*.115;
 if(d>13&&d<37.5&&Math.abs(w)<=hw){var e=hw-Math.abs(w)<.9||d<14||d>36.6;b.set(x,y,e?WD[0]:tone(WD,.5+w/hw*.22+(hash(k,1,1)-.5)*.2,x,y,.5))}
 else if(Math.abs(d-26)<.7||Math.abs(d-13)<.7)b.set(x,y,WD[1]);else if(d<13&&Math.abs(w)<.6)b.set(x,y,WD[1]);
 if(d<3.4)b.set(x,y,d>2.4?WD[0]:WD[3])}
 spr.layer(0).cel(f).image.putImageData(b.d)}spr.saveAs(OUT,true);
