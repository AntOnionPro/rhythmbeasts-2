// Estallidos, lineas de velocidad, puntos de imprenta y globos.
var INK=hex('160c22'),CREAM=hex('fff3d0');
// estallido de puntas irregulares
function star(cx,cy,rx,ry,n,seed,dent){var P=[];for(var i=0;i<n*2;i++){var a=(i+(hash(i,seed,1)-.5)*.5)/(n*2)*6.2832,k=i%2?dent:1-.22*hash(i,seed,2);P.push([cx+Math.cos(a)*rx*k,cy+Math.sin(a)*ry*k])}return P}
function grow(P,cx,cy,k){return P.map(function(p){var d=Math.hypot(p[0]-cx,p[1]-cy);return [cx+(p[0]-cx)*(d+k)/d,cy+(p[1]-cy)*(d+k)/d]})}
function off(P,x,y){return P.map(function(p){return [p[0]+x,p[1]+y]})}
function flat(c){return function(){return c}}
// puntos de imprenta: k(x,y) da el tamano 0..1
function dots(b,step,c,k,ok){for(var y=0;y<H;y++)for(var x=0;x<W;x++){if(ok&&!ok(x,y))continue;var j=Math.floor(y/step),o=(j&1)*step/2,u=((x+o)%step)-step/2+.5,v=(y%step)-step/2+.5;if(Math.hypot(u,v)<k(x,y)*step*.72)b.set(x,y,c)}}
// lineas hacia un punto: libres dentro del radio
function rays(b,cx,cy,n,seed,c,r0,rv,wide,ok){for(var y=0;y<H;y++)for(var x=0;x<W;x++){if(ok&&!ok(x,y))continue;var u=x-cx,v=(y-cy)*(rays.sy||1),d=Math.hypot(u,v),a=(Math.atan2(v,u)/6.28319+.5)*n,i=Math.floor(a)%n,r=r0+rv*hash(i,seed,3);if(d<r)continue;var q=Math.abs(a-Math.floor(a)-.5)/n*6.28319*d;if(q<wide*hash(i,seed,4)*(d-r)/100)b.set(x,y,c)}}
// globo de dialogo con pico hacia (tx,ty)
function bubble(b,cx,cy,rx,ry,tx,ty,c,seed){var P=star(cx,cy,rx,ry,20,seed,.9),s=tx<cx?-1:1,m=(cx+tx*2)/3,T=[[m-12,cy+ry*.55],[m+12,cy+ry*.55],[tx,ty]],T2=[[m-18,cy+ry*.5],[m+18,cy+ry*.5],[tx+s*1,ty+8]];
 poly(b,off(grow(P,cx,cy,5),4,5),flat(INK));poly(b,grow(P,cx,cy,5),flat(INK));poly(b,T2,flat(INK));poly(b,grow(P,cx,cy,2),flat(c));poly(b,P,flat(CREAM));poly(b,T,flat(CREAM))}
