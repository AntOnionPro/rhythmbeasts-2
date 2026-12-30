// La cara de Kim de cerca. Cuadros: 0-3 duerme, 4-6 sobresalto, 7-9 abre un ojo y mira el bambú, 10 lo agarra,
// 11-25 tres mordidas (abre, empuja, muerde, mastica a un lado y al otro), 26 las hojas, 27-29 mastica lleno, 30 traga, 31 se relame, 32 despierto.
W=spr.width;H=spr.height;DX=0;DY=0;K=1;ux=uy=vx=vy=function(v){return v};
function blob(b,x,y,rx,ry,p,o,n,a){return solid(b,[sell([x,y,rx,ry,n||2.2,a||0])],p,o)}
function lid(b,x,y,w,bend,t){for(var i=-w;i<=w;i++)for(var k=0;k<t;k++)b.set(x+i,Math.round(y+bend*(1-i*i/w/w))+k,SNOW[1])}
function eye(b,x,y,s,look){// s: -1 cerrado de gusto, 0 cerrado, 1 abierto, .5 a medias
 if(s<0){lid(b,x,y+4,13,-9,4);return}
 if(s==0){lid(b,x,y,13,6,3);return}
 var r=15*(s>1?1.15:1);for(var j=-r;j<=r;j++)for(var i=-r;i<=r;i++){if(i*i+j*j>r*r)continue;if(j<r-2*r*s)continue;var X=i-look[0],Y=j-look[1],d=Math.hypot(X,Y),c=d<r*.62?(d<r*.36?INKK:hex('5a3a34')):IVORY;if(Math.hypot(X+4,Y+5)<3.6||Math.hypot(X-3,Y-4)<1.8)c=IVORY;b.set(x+i,y+j,c)}
 if(s<1)for(i=-r;i<=r;i++)for(var k=0;k<3;k++)if(Math.abs(i)<Math.sqrt(Math.max(0,r*r-Math.pow(r-2*r*s,2)))+1)b.set(x+i,Math.round(y+r-2*r*s)-k,FURF[0])}
function brow(b,x,y,a,w){for(var i=-w;i<=w;i++)for(var k=0;k<5-Math.abs(i)/w*2;k++)b.set(x+i,Math.round(y+a*i+i*i*.012)+k,FUR[1])}
var MX=134,DARKM=hex('34142a'),TONGUE=hex('c0506c');
// El bambú entra por la boca: los nudos se cuentan desde la punta, para que avancen al morderlo.
function cane(b,x,y,a,l){var c=Math.cos(a),s=Math.sin(a),m=mask(),i,j;for(j=0;j<H;j++)for(i=0;i<W;i++){var t=(i-x)*c+(j-y)*s,u=-(i-x)*s+(j-y)*c;if(t<0||t>l)continue;var n=(l-t+20)%38,w=n<4?10:8.5;if(Math.abs(u)>w)continue;m[j*W+i]=1;b.set(i,j,n<2?CANE[0]:u<-w*.4?CANE[3]:u<w*.35?CANE[2]:CANE[1])}rim(b,m);
 [[-.9,26],[-.2,32],[.6,24]].forEach(function(q){var d=Math.max(l-12,0),X=x+c*d,Y=y+s*d,A=a+q[0],e=[X+Math.cos(A)*q[1],Y+Math.sin(A)*q[1]],n=[-Math.sin(A)*6,Math.cos(A)*6],M=[(X+e[0])/2,(Y+e[1])/2];area(b,[[X,Y],[M[0]+n[0],M[1]+n[1]],e,[M[0]-n[0],M[1]-n[1]]],function(i,j){return (i-M[0])*n[0]+(j-M[1])*n[1]<0?CANE[2]:CANE[1]})})}
function lipy(i,my){return my+5*Math.abs(Math.sin(i/24*Math.PI))}
function mouth(b,p,y){var my=161+y,i,j,k,o=p.o||0,sx=p.sx||0;
 if(p.c){var h=Math.max(o,19);
  for(i=-19;i<=19;i++){var d=h*Math.sqrt(1-i*i/400);for(j=0;j<d+3;j++)b.set(MX+i,my+3+j,j>d?INKK:j>d-7&&o>19?TONGUE:DARKM)}
  cane(b,MX-6,my+12+(o>19?2:0),p.c[0],p.c[1]+6);
  // El labio de arriba lo sujeta; al abrir se ven los dientes.
  for(i=-23;i<=23;i++){var L=Math.round(lipy(i,my+(o>19?-3:1)));for(k=-6;k<0;k++)if(Math.abs(i)<21)b.set(MX+i,L+k,SNOW[2]);for(k=0;k<3;k++)b.set(MX+i,L+k,INKK)}
  if(p.t)[[-9,-1],[1,9]].forEach(function(q){for(i=q[0];i<=q[1];i++){L=Math.round(lipy(i,my+(o>19?-3:1)))+3;for(k=0;k<8;k++)b.set(MX+i,L+k,k==7||i==q[1]?SNOW[0]:IVORY)}});
  if(o<20){for(i=-13;i<=13;i++)for(k=0;k<6;k++)b.set(MX+i-2,Math.round(my+22-i*i*.022)+k,k<3?INKK:SNOW[2])}
 }else{if(p.lick)for(i=-9;i<=9;i++)for(j=0;j<13;j++)if(i*i/81+j*j/150<1)b.set(MX+13+i,my+5+j,i*i/50+j*j/105<1?TONGUE:INKK);
  for(i=-22;i<=22;i++)for(k=0;k<3;k++)b.set(MX+sx+i,Math.round(p.flat?my+9-i*i*.014:lipy(i*24/22,my+2))+k,INKK)}}
// La pata que empuja el bambú: gris oscura, sin rosa.
function paw(b,x,y){var S=[],i;for(i=0;i<=8;i++)S.push(sell([x+10+i*8,y+14+i*10,20+i,20+i,2]));solid(b,S,FURF);blob(b,x+3,y+3,21,19,FUR);[[-12,-9],[-1,-14],[11,-12]].forEach(function(q){blob(b,x+q[0],y+q[1],8,9,FUR,{lift:.1})})}
function crumbs(b,y,n,s){for(var k=0;k<n;k++){var x=MX-20+hash(k,s,7)*56,v=y+184+hash(k,s,8)*24,r=hash(k,s,9)<.5?2:3;b.rect(Math.round(x)-1,Math.round(v)-1,r+2,r+2,CANE[0]);b.rect(Math.round(x),Math.round(v),r,r,CANE[2+k%2])}}
var FR=[{y:6,l:0,r:0,c:[.2,92]},{y:8,l:0,r:0,c:[.26,92]},{y:10,l:0,r:0,c:[.33,92]},{y:8,l:0,r:0,c:[.27,92]},
 {y:-6,l:1.2,r:1.2,c:[-.42,92],q:1},{y:-1,l:1.2,r:1.2,c:[.06,92],q:1},{y:-3,l:1.2,r:1.2,c:[-.16,92],q:1},
 {y:4,l:0,r:.3,k:[2,1],c:[.12,92]},{y:3,l:0,r:.62,k:[3,1],c:[.08,92],b:-5},{y:4,l:0,r:.7,k:[4,6],c:[.04,92],b:-5},{y:3,l:0,r:.7,k:[4,6],c:[.02,92],b:-5,p:1}];
[[92,64,0,.62],[64,38,.35,.8],[38,14,.8,.8]].forEach(function(q){var a=q[0],z=q[1],l=q[2],r=q[3],pw=1;
 FR.push({y:-3,l:l,r:r+.1,k:[3,5],c:[-.05,a],o:27,t:1,p:pw,b:-4},{y:0,l:l,r:r,k:[3,5],c:[0,(a+z)/2],o:25,t:1,p:pw},{y:8,l:0,r:.3,k:[2,3],c:[.05,z],p:pw,n:9,R:.35,L:.35,b:4},{y:4,l:l,r:r,k:[2,1],c:[-.1,z],R:1,n:4},{y:1,l:l,r:r,k:[1,1],c:[.12,z],L:1})});
FR.push({y:2,l:.8,r:.8,k:[2,5],c:[.1,3],R:.7,L:.7},{y:6,l:-1,r:-1,R:1,L:1,flat:1},{y:2,l:-1,r:-1,R:1.15,L:.2,sx:4,b:-3},{y:2,l:-1,r:-1,R:.2,L:1.15,sx:-4,b:-3},{y:-5,l:-1,r:-1,flat:1,b:-5},{y:1,l:1,r:1,k:[2,2],lick:1},{y:0,l:1,r:1,k:[2,0]});
FR.forEach(function(p,f){var b=new Buf(),y=p.y,j,i,R=p.R||0,L=p.L||0;
 blob(b,52,52+y,34,34,FUR);blob(b,196,48+y,32,33,FURF);
 var sq=y>5&&f>10?4:y<-2&&f>10?-3:0,S=[sell([124,128+y,98,80,2.5]),sell([118,150+y,103+sq,63-sq,2.5])];
 if(R)S.push(sell([206,166+y,18+R*9,20+R*6,2.1]));if(L)S.push(sell([32,168+y,18+L*9,20+L*6,2.1]));
 solid(b,S,SNOW,{lift:.34});
 blob(b,92,122+y,27,33,FUR,{lift:-.1},2.1,.4);blob(b,166,122+y,24,32,FUR,{lift:-.1},2.1,-.4);
 eye(b,94,120+y,p.l,p.k||[0,0]);eye(b,164,120+y,p.r,p.k||[0,0]);
 var w=(p.q?-7:0)+(p.b||0);brow(b,86,78+y+(p.q?w:Math.max(w,p.l?w:0)),p.q?-.25:.12,15);brow(b,172,76+y+w,p.q?.25:-.12,14);
 [[52-L*13,164,L],[206+R*10,160,R]].forEach(function(q){var s=1+q[2]*.2;for(var j=-11;j<=11;j++)for(var i=-18;i<=18;i++){var d=i*i/225/s+j*j/81/s;if(d<1&&bay(Math.round(q[0])+i,q[1]+y+j)<.75-i*i/500-j*j/160)b.set(Math.round(q[0])+i,q[1]+y+j,BLUSH)}});
 for(j=-9;j<=9;j++)for(i=-17;i<=17;i++)if(Math.pow(Math.abs(i)/17,2.3)+Math.pow(Math.abs(j)/9,2)<1)b.set(134+i,147+y+j,j<-3&&i<2&&i>-10?FUR[3]:INKK);
 mouth(b,p,y);
 if(p.p){var t=Math.max(p.c[1]*.62,34);paw(b,Math.round(MX-6+Math.cos(p.c[0])*t),Math.round(178+y+Math.sin(p.c[0])*t))}
 if(p.n)crumbs(b,y,p.n,f);
 spr.layer(0).cel(f).image.putImageData(b.d)});
