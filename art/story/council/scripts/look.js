// La ropa de los tres del consejo: Hana con kimono y flor, Bo ancho y con babero, y Mei con bufanda.
var ROBE=pal('3c1838 5c2450 84386c b05c8c'),SASH=pal('a86424 dc9c34 fcd058'),TEAL=pal('0c3c48 14606c 249494 5cc8b8'),BIB=pal('983040 cc4c50 f08478');
function put(p){var a=ux,c=vx;if(p.wide){ux=function(x){return (x-DX-31)/(K*p.wide)+31};vx=function(x){return (x-31)*K*p.wide+31+DX}}var o=frame(p);if(p.dress)p.dress(o,p);ux=a;vx=c;return o}
function spot(p,q,neck){var t=(p.t||0)*Math.PI/180,s=p.sit?6:0,v=rotp([q[0],q[1]+s],t,HIP);v=[v[0]+(p.x||0),v[1]+(p.y||0)];if(neck){v[0]+=(p.hx||0);v[1]+=(p.hy||0)}return v}
function hana(o,p){var b=o.torso,c=spot(p,[31,42]);
 // Kimono cruzado, con faja dorada
 recolor(b,SNOW,[ROBE[0],ROBE[1],ROBE[1],ROBE[2],ROBE[3]],function(){return true});recolor(b,FUR,[ROBE[0],ROBE[0],ROBE[1],ROBE[2],ROBE[3]],function(){return true});
 for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(b.has(x,y)){var X=ux(x)-c[0],Y=uy(y)-c[1],i=(y*W+x)*4;if(b.d[i]==LN[0]&&b.d[i+2]==LN[2])continue;if(Y<3&&Math.abs(X-6+(Y+12)*.45)<1.5)b.set(x,y,IVORY);if(Y>3&&Y<8)b.set(x,y,SASH[Y<4.4?2:Y>6.8?0:1])}
 // Flor de cerezo junto a la oreja
 var f=spot(p,[26,11],1);b=o.sombrero;for(var k=0;k<5;k++){var a=k*1.257-1.57;solid(b,[sell([f[0]+Math.cos(a)*3.6,f[1]+Math.sin(a)*3.6,2.9,2.9,2])],pal('dc749e f6a8c2 ffd4e0'),{lift:.2})}solid(b,[sell([f[0],f[1],1.9,1.9,2])],SASH,{line:0})}
function bo(o,p){var b=o.torso,c=spot(p,[31,42]);for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(b.has(x,y)){var X=ux(x)-c[0]-5,Y=uy(y)-c[1],i=(y*W+x)*4;if(b.d[i]==LN[0]&&b.d[i+2]==LN[2])continue;if(Y>-9&&Y<7-X*X*.05&&Math.abs(X)<9)b.set(x,y,((x>>2)+(y>>2))%2?BIB[1]:IVORY)}}
function mei(o,p){var b=o.sombrero,n=spot(p,[34,34.5],0);area(b,[[n[0]-13,n[1]-1],[n[0]-24,n[1]+3+(p.c||0)],[n[0]-22,n[1]+7+(p.c||0)],[n[0]-25,n[1]+11+(p.c||0)],[n[0]-10,n[1]+4]],TEAL[1]);solid(b,[sell([n[0],n[1],15,4.4,2.6,(p.t||0)*Math.PI/180])],TEAL,{lift:.2});
 for(var i=-2;i<3;i++)b.line(vx(n[0]+i*5),vy(n[1]-2),vx(n[0]+i*5-2),vy(n[1]+2),1,TEAL[1])}
var BUN=pal('d8b88c f4e0bc fff8e8');function bun(x,y,r){return function(b){solid(b,[sell([x,y,r,r*.82,2.2])],BUN,{lift:.3})}}
