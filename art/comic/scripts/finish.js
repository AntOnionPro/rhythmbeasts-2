// Vineta del golpe que gana la pelea.
var X0=322,Y0=246;
draw('fondo',function(b){b.rect(0,0,W,H,hex('ffc23c'));rays.sy=1;
 dots(b,10,hex('f26a28'),function(x,y){return clamp(Math.hypot(x-X0,y-Y0)/330-.1,0,1.05)});
 rays(b,X0,Y0,44,5,hex('e8402c'),70,50,22);rays(b,X0,Y0,60,9,INK,130,90,15);rays(b,X0,Y0,70,12,CREAM,110,110,6)});
draw('impacto',function(b){var P=star(X0,Y0,122,104,13,4,.45);poly(b,grow(P,X0,Y0,6),flat(INK));poly(b,P,flat(CREAM));poly(b,star(X0,Y0,74,62,11,8,.5),flat(hex('ffe066')))});
draw('marco',function(b){for(var y=0;y<H;y++)for(var x=0;x<W;x++){var d=Math.min(x,y,W-1-x,H-1-y);if(d<6)b.set(x,y,CREAM);else if(d<9)b.set(x,y,INK)}});
spr.saveAs(OUT,true);
