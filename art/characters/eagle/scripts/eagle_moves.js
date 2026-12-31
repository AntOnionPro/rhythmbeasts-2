// Combos, rizo al correr y golpes en el aire del Águila: 41 cuadros, después de los 76 de siempre.
// "roll" gira una pose entera [pose, grados hacia adelante, centro, lugar del centro] y "flip" la ve
// del otro lado. El viento que la rodea va aparte, en eagle_wind.js.
var MID=[31,34],FLY={t:72,x:-14,y:-8,h:-36,hy:2,tl:184,to:.16,nf:[-4,39],ff:[-2,46],na:1.5,fa:1.5,face:FIRM,crest:3};
// En horizontal, con las alas en cada parte del giro: abiertas, envuelta, de espaldas y de frente.
function screw(i){return mix(FLY,[
 {nw:{c:[20,8],w:[3,-3],b:152,a:182,l:21,L:15},fw:{s:[36,41],c:[28,57],w:[10,65],b:206,a:178,l:20,L:14}},
 {nw:{s:[36,22],c:[22,20],w:[2,34],b:98,a:166,l:22,L:15,k:2},fw:{s:[36,24],c:[24,14],w:[8,14],b:150,a:178,l:12,L:10}},
 {spine:1,nw:{s:[33,38],c:[24,55],w:[6,63],b:208,a:178,l:21,L:15},fw:{s:[37,25],c:[27,7],w:[10,-3],b:150,a:182,l:20,L:14}},
 {beak:'open',nw:{s:[33,24],c:[20,14],w:[4,17],b:146,a:176,l:13,L:12},fw:{s:[37,43],c:[24,50],w:[4,48],b:206,a:184,l:13,L:12}}][i])}
// Tirabuzón (76-83): se agacha, se lanza, da una vuelta y abre las alas para frenar.
add(STAND,{t:-6,x:-5,y:3,nf:[21,62],ff:[36,62],face:FIRM,nw:W2(NF,NO,.62),fw:W2(FF,FO,.55)});
add(STAND,{t:46,x:-9,y:0,h:-22,nf:[2,60],ff:[12,61],na:.7,fa:.5,tl:168,face:FIRM,crest:3,nw:{c:[12,12],w:[-6,18],b:104,a:168,l:23,L:18},fw:{s:[42,28],c:[40,14],w:[28,8],b:130,a:176,l:16,L:14}});
for(i=0;i<4;i++)add(STAND,screw(i));
add(STAND,AIR,{t:-22,x:0,y:-6,h:6,nf:[30,56],ff:[40,51],na:-.2,fa:-.3,tl:112,to:.3,face:FIRM,beak:'open',crest:3,nw:{s:[12,28],c:[0,6],w:[-8,4],b:102,a:200,l:24,L:16},fw:{s:[34,19],c:[48,0],w:[60,2],b:76,a:-22,l:22,L:19}});
add(STAND,{t:-6,x:-1,y:-1,nf:[23,61],ff:[36,61],tl:126,face:FIRM,nw:W2(NO,ND,.7),fw:W2(FO,FD,.7)});
// Rizo (84-91): aletea, sube las garras y da la vuelta hacia atrás.
var CURLED={t:-42,x:-2,y:-6,h:10,nf:[41,46],ff:[48,40],na:-.8,fa:-.8,tl:104,to:.18,face:FIRM,crest:3,nw:{s:[11,30],c:[0,20],w:[-4,38],b:78,a:128,l:20,L:13},fw:{s:[30,15],c:[42,6],w:[51,14],b:92,a:48,l:15,L:12}};
add(STAND,{t:16,x:-1,y:3,nf:[22,62],ff:[36,62],face:FIRM,nw:W2(NO,NU,.4),fw:W2(FO,FU,.4)});
add(STAND,{t:-24,x:-3,y:-3,nf:[28,59],ff:[40,55],na:.3,fa:-.3,tl:112,face:FIRM,nw:ND,fw:FD});
add({roll:[mix(STAND,CURLED,{beak:'open'}),-46,MID,[30,25]]});
[-104,-168,-226,-288].forEach(function(a){add({roll:[mix(STAND,CURLED),a,MID,[30,28]]})});
add(STAND,AIR,{t:14,y:-2,nf:[22,61],ff:[34,61],na:.2,fa:.2,face:FIRM,crest:2,nw:V(NO,[2,-4]),fw:V(FO,[-2,-4])});
// Huracán (92-101): junta el viento con los ojos cerrados, gira y termina con las alas en alto.
var WIDE={t:0,y:-4,nf:[26,58],ff:[35,58],na:.5,fa:.5,tl:112,to:.3,face:['calm','shut'],crest:3};
add(STAND,{t:4,y:2,h:8,hy:2,nf:[23,62],ff:[36,62],face:['calm','shut'],nw:{s:[20,29],c:[32,18],w:[49,28],b:94,a:82,l:26,L:28,k:2},fw:{c:[57,24],w:[56,42],b:112,a:98,l:22,L:16}});
add(STAND,WIDE,{y:-1,nw:{s:[20,28],c:[24,24],w:[34,38],b:88,a:58,l:25,L:18},fw:{c:[58,14],w:[70,22],b:92,a:22,l:22,L:18}});
var OPEN=mix(STAND,WIDE,{nw:{c:[4,7],w:[-9,14],b:90,a:176,l:24,L:18},fw:{c:[56,6],w:[70,12],b:90,a:2,l:23,L:17}});
var SIDE=mix(STAND,WIDE,{nw:{s:[22,28],c:[38,14],w:[56,20],b:98,a:26,l:23,L:19},fw:{s:[38,26],c:[24,16],w:[8,22],b:104,a:160,l:18,L:14}});
var BEHIND=mix(STAND,WIDE,{spine:1,away:1,nw:{s:[21,27],c:[6,5],w:[-7,12],b:90,a:176,l:24,L:18},fw:{s:[39,27],c:[54,5],w:[68,12],b:90,a:2,l:23,L:18}});
add(OPEN);add(SIDE,{face:FIRM,beak:'open'});add(OPEN,{flip:1,y:-6,fw:mix(OPEN.fw,{w:[66,12],L:16})});add(BEHIND,{y:-7});add(SIDE,{y:-6});
add(STAND,{t:-6,y:-3,nf:[24,60],ff:[35,60],tl:118,face:FIRM,beak:'open',crest:4,nw:V(NU,[0,-1]),fw:V(FU,[0,-1])});
add(STAND,{t:-3,nf:[23,62],ff:[36,62],face:['calm','shut'],crest:2,nw:W2(NO,NU,.3),fw:W2(FO,FU,.3)});
add(STAND,{nf:[23,62],ff:[36,62],face:['calm','shut'],nw:W2(NF,ND,.5),fw:W2(FF,FD,.5)});
// Rizo de avión al correr (102-106): vuela derecha y sube la nariz hasta dar la vuelta.
var PLANE=mix(STAND,FLY,{nw:{c:[18,16],w:[0,20],b:120,a:166,l:19,L:14},fw:{s:[38,30],c:[30,18],w:[18,16],b:140,a:170,l:13,L:11}});
[-48,-116,-186,-256,-318].forEach(function(a){add({roll:[PLANE,a,[29,34],[31,26]]})});
// Tijera (107-111): abre las dos alas y las cruza al frente.
add(STAND,AIR,{t:-14,x:-2,y:-6,nf:[27,56],ff:[37,54],face:FIRM,nw:W2(NO,NU,.35),fw:W2(FO,FU,.35)});
var CUT={t:16,x:2,y:-7,nf:[15,56],ff:[26,58],tl:158,face:FIRM,beak:'open',crest:3,nw:{s:[23,27],c:[44,8],w:[62,22],b:104,a:24,l:22,L:19},fw:{s:[42,33],c:[56,48],w:[66,34],b:72,a:-34,l:15,L:18}};
add(STAND,AIR,CUT);
add(STAND,AIR,CUT,{y:-6,nw:{s:[23,28],c:[42,16],w:[58,34],b:104,a:42,l:22,L:18},fw:{s:[42,32],c:[56,38],w:[68,22],b:70,a:-46,l:15,L:17}});
add(STAND,AIR,{t:6,y:-6,nf:[20,58],ff:[31,58],face:FIRM,nw:{s:[21,27],c:[22,14],w:[26,34],b:88,a:92,l:25,L:18},fw:W2(FO,FD,.6)});
add(STAND,AIR,{t:4,y:-6,nf:[21,58],ff:[32,58],face:FIRM,nw:W2(NO,ND,.35),fw:W2(FO,FD,.35)});
// Picada (112-116): sube las garras y cae con las dos.
add(STAND,AIR,{t:6,y:-7,nf:[24,56],ff:[34,55],face:FIRM,nw:ND,fw:FD});
add(STAND,{t:-46,x:-3,y:-12,h:8,nf:[41,40],ff:[48,34],na:-1,fa:-1,tl:96,face:FIRM,crest:3,nw:{s:[8,26],c:[-6,8],w:[-8,-4],b:118,a:236,l:21,L:15},fw:{s:[26,10],c:[38,-6],w:[44,-14],b:56,a:-62,l:19,L:14}});
[0,1].forEach(function(q){add(STAND,{t:-24,x:-4,y:-10+q*2,h:28,nf:[34,62+q],ff:[45,59+q],na:.5,fa:.4,tl:118,to:.16,face:FIRM,beak:'open',crest:4,nw:{s:[8,25],c:[-6,8+q*2],w:[-7,-8+q*5],b:122,a:256,l:21,L:16},fw:{s:[30,15],c:[42,0],w:[42,-13+q*5],b:52,a:-78,l:20,L:14}})});
add(STAND,AIR,{t:-4,y:-6,nf:[24,59],ff:[35,58],face:FIRM,nw:W2(NO,NU,.4),fw:W2(FO,FU,.4)});
// Junta las capas y agranda el dibujo por píxeles antes de girarlo, para no romper sus líneas.
function roll(q){var id=JSON.stringify(q[0]),r=-q[1]*Math.PI/180,s=Math.sin(r),k=Math.cos(r),cx=Math.round(vx(q[2][0])),cy=Math.round(vy(q[2][1])),tx=vx(q[3][0]),ty=vy(q[3][1]),x,y,n,o={};
 if(!BIG[id]){var w=render(q[0]),g=[];for(y=0;y<128;y++)for(x=0;x<128;x++){var X=x-64+cx,Y=y-64+cy,i=(Y*W+X)*4,c=null;if(X>=0&&Y>=0&&X<W&&Y<H)for(n in w)if(w[n].d[i+3])c=[w[n].d[i],w[n].d[i+1],w[n].d[i+2]];g.push(c)}BIG[id]=up(up(up(g,128),256),512)}
 LAYERS.forEach(function(n){o[n]=new Buf()});var G=BIG[id];
 for(y=0;y<H;y++)for(x=0;x<W;x++){var u=x+.5-tx,v=y+.5-ty,U=(64+u*k-v*s)*8|0,V_=(64+u*s+v*k)*8|0;if(U>=0&&V_>=0&&U<1024&&V_<1024&&G[V_*1024+U])o.torso.set(x,y,G[V_*1024+U])}
 return o}
var LAYERS=['atras','cola','ala-lejana','pierna-lejana','pierna-cercana','torso','cabeza','ala-cercana','efectos'];
function mirror(b){var o=new Buf(),c=Math.round(vx(31))*2;for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(b.has(x,y)){var i=(y*W+x)*4;o.set(c-x,y,[b.d[i],b.d[i+1],b.d[i+2]])}return o}
var frame0=frame;frame=function(p){if(p.roll)return roll(p.roll);var o=frame0(p);if(p.flip)for(var n in o)o[n]=mirror(o[n]);return o};
