// Cinco cerezos irregulares, en casillas de 120 px, y un bambú tupido en la última. La base queda en y=128.
var BASE=128,K5=pal('2a1824 442c30 66443e 8a6250 ae8868'),PALE=pal('a04878 c86c9c e494bc f4b8d4 fcd4e4 fef0f4'),DEEP=pal('701648 962664 bc3c80 dc609c f08cbc fcb8d8');
function branch(b,P,s){for(var i=0;i+1<P.length;i++){var a=P[i],c=P[i+1],n=Math.ceil(Math.hypot(c[0]-a[0],c[1]-a[1])*2);for(var k=0;k<=n;k++){var t=k/n,x=a[0]+(c[0]-a[0])*t,y=a[1]+(c[1]-a[1])*t,r=a[2]+(c[2]-a[2])*t;for(var u=-r;u<=r;u+=.6)b.set(Math.round(x+u),Math.round(y),ton(K5,.6-u/r*.34+(noise((x+u)/2,y/6,s)-.5)*.5,Math.round(x+u),Math.round(y),.3))}}}
// Cada árbol: tronco y ramas, y copas [x, y, ancho, alto, cuántas flores], desde el pie del árbol.
var KIND=[
 {p:PINK,t:[[[0,0,9],[-1,-10,6],[3,-34,5],[-4,-58,3.5]],[[3,-34,4],[22,-52,2.5]],[[0,-40,3.5],[-24,-56,2]]],l:[[-22,-66,24,17,20],[14,-80,28,20,24],[34,-58,16,12,10]]},
 {p:PALE,t:[[[0,0,8],[3,-12,5],[10,-32,4.4],[4,-52,3]],[[9,-32,3.5],[28,-44,2]]],l:[[2,-68,24,18,20],[30,-50,17,12,10],[-16,-50,11,9,6]]},
 {p:DEEP,t:[[[0,0,7],[-2,-10,4.6],[-7,-28,4],[-2,-46,3]]],l:[[-4,-54,21,15,17],[12,-66,14,12,9]]},
 {p:PINK,t:[[[0,0,10],[2,-9,7],[-4,-26,6],[-20,-42,4],[-30,-54,2.5]],[[-3,-26,5],[16,-42,3.5],[30,-50,2]]],l:[[-32,-60,20,14,15],[-2,-70,22,14,17],[32,-56,20,15,15]]},
 {p:PALE,t:[[[0,0,7],[1,-14,4.6],[-3,-44,4],[2,-70,2.6]],[[-2,-44,3],[-17,-58,1.8]]],l:[[2,-92,19,17,17],[-14,-68,16,12,10],[16,-70,13,11,8]]}];
// Las copas son esferas: la luz llega de arriba a la izquierda, y las de atrás quedan en sombra.
// Sin línea alrededor: solo una orilla más oscura del mismo color, abajo y a la derecha, donde no da la luz
function softEdge(b){var L=[],x,y;for(y=1;y<H;y++)for(x=1;x<W;x++)if(!b.has(x,y)){var f=b.has(x,y-1)?(y-1)*W+x:b.has(x-1,y)?y*W+x-1:-1;if(f>=0)L.push([x,y,[b.d[f*4]*.66|0,b.d[f*4+1]*.7|0,b.d[f*4+2]*.76|0]])}L.forEach(function(p){b.set(p[0],p[1],p[2])})}
draw('arboles',function(b){KIND.forEach(function(q,n){var cx=60+n*120,B=new Buf(),Q=new Buf(),dark=hex(n==2?'4c1038':'6c1c4c');
 q.t.forEach(function(P,i){branch(B,P.map(function(p){return [cx+p[0],BASE-1+p[1],p[2]]}),130+n*9+i)});
 [-1,1].forEach(function(k,i){branch(B,[[cx+k*3,BASE-7,3],[cx+k*(q.t[0][0][2]+3),BASE-1,1.4]],180+n*9+i)});
 var low=-1e9;q.l.forEach(function(e){low=Math.max(low,e[1]+e[3])});
 // Sombra de la copa en el tronco
 for(var y=0;y<BASE+low+13;y++)for(var x=0;x<W;x++)if(B.has(x,y)&&(y<BASE+low+9||(x+y)%2)){var j=(y*W+x)*4;B.set(x,y,[B.d[j]*.55,B.d[j+1]*.5,B.d[j+2]*.68])}
 var all=q.l.map(function(e,j){return {x:cx+e[0],y:BASE+e[1],r:e[2]*1.04,s:e[3]*1.22,n:e[4],j:j}}).sort(function(a,c){return a.y-c.y});
 all.forEach(function(e,o){var L=[];for(var i=0;i<e.n*2.2;i++){var a=hash(i,e.j,140+n)*6.28,r=Math.sqrt(hash(i,e.j,150+n)),R=5+hash(i,e.j,160+n)*4;L.push([e.x+Math.cos(a)*r*(e.r-R*.5),e.y+Math.sin(a)*r*(e.s-R*.5),R,Math.sqrt(Math.max(0,1-r*r))*e.r])}
  bloom(Q,L,q.p,170+n+o*5,5,dark,function(x,y){var u=clamp((x-e.x)/(e.r+3),-1,1),v=clamp((y-e.y)/(e.s+3),-1,1),z=Math.sqrt(Math.max(0,1-u*u-v*v)),l=-u*.5-v*.72+z*.42;return l*.52-.2-(o<all.length-1?.07:0)})});
 for(y=0;y<H;y++)for(x=0;x<W;x++){var s=Q.has(x,y)?Q:B.has(x,y)?B:null;if(!s)continue;j=(y*W+x)*4;b.set(x,y,[s.d[j],s.d[j+1],s.d[j+2]])}});
 // Bambú: las cañas de atrás en sombra, las de adelante con luz, y encima las hojas, más claras hacia arriba
 function cane(x0,top,bot,k,l){for(var y=Math.floor(top);y<bot;y++)for(var i=0;i<4;i++)b.set(Math.round(x0)+i,y,ton(LEAF,(y+k*5)%(13+k%3*2)<1?.04:l-i*.2-clamp((62-y)/60,0,.3)-(y>110?.15:0),Math.round(x0)+i,y,.2))}
 for(var k=0;k<8;k++)cane(612+k*6.4,30+hash(k,1,135)*14,108+hash(k,3,135)*6,k,.4);
 for(k=0;k<6;k++)cane(613+k*8.4+hash(k,4,135)*3,24+hash(k,5,135)*20,120+hash(k,6,135)*7,k+3,1.02);
 var S=[];for(k=0;k<84;k++)S.push([616+hash(k,1,136)*44,10+hash(k,2,136)*58,k]);S.sort(function(a,c){return c[1]-a[1]});
 S.forEach(function(p){spray(b,p[0],p[1],p[2]+400,3.6-p[1]/68*3.4-(p[0]-638)/40)});
 softEdge(b)});
