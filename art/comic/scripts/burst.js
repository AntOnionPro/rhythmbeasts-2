// Estallido del inicio de cada round.
var cx=W/2-2,cy=H/2-3,P=star(cx,cy,238,84,17,21,.74),b=new Buf(),t=new Buf();
poly(b,off(grow(P,cx,cy,5),5,6),flat(INK));poly(b,grow(P,cx,cy,5),flat(INK));poly(b,P,flat(hex('e8402c')));
poly(t,grow(P,cx,cy,-13),flat(hex('ffc23c')));
dots(t,8,hex('ff9a2e'),function(x,y){return clamp(Math.hypot((x-cx)/215,(y-cy)/78)*1.05-.1,0,1)},function(x,y){return t.has(x,y)});
for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(t.has(x,y)){var i=(y*W+x)*4;b.set(x,y,[t.d[i],t.d[i+1],t.d[i+2]])}
spr.layer(0).cel(0).image.putImageData(b.d);spr.saveAs(OUT,true);
