// Vineta del ganador: roja para P1 y azul para P2.
var Q=[[4,4],[284,4],[260,336],[4,336]];
function ins(k){return [[Q[0][0]+k,Q[0][1]+k],[Q[1][0]-k,Q[1][1]+k],[Q[2][0]-k,Q[2][1]-k],[Q[3][0]+k,Q[3][1]-k]]}
var MASK=new Buf();poly(MASK,ins(8),flat(INK));function inn(x,y){return MASK.has(x,y)}
[['e8402c','ff7a3c','a81f2e','ffc23c'],['2672c0','4aa8e8','1c4a8c','8fe0f0']].forEach(function(c,f){var b=new Buf();
 poly(b,off(ins(-3),5,5),flat(INK));poly(b,ins(-3),flat(INK));poly(b,ins(0),flat(CREAM));poly(b,ins(5),flat(INK));poly(b,ins(8),flat(hex(c[0])));rays.sy=1;
 rays(b,138,220,40,3,hex(c[1]),30,20,24,inn);
 dots(b,10,hex(c[2]),function(x,y){return clamp((y-110)/230,0,1.05)},inn);
 dots(b,10,hex(c[3]),function(x,y){return clamp((80-y)/110,0,1)},inn);spr.layer(0).cel(f).image.putImageData(b.d)});
spr.saveAs(OUT,true);
