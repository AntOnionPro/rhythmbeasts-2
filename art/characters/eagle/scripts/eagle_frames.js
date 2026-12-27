// Animación completa. Los primeros 54 cuadros tienen el mismo orden que los de los otros personajes.
var F=[],T2=Math.PI*2,CALM=['calm','calm'],FIRM=['firm','focus'];
function mix(){var o={};for(var i=0;i<arguments.length;i++)for(var k in arguments[i])o[k]=arguments[i][k];return o}
function add(){F.push(mix.apply(null,arguments))}
// Punto medio entre dos alas; d mueve la punta.
function W2(a,c,q,d){var o={},M=function(u,v){return [u[0]+(v[0]-u[0])*q,u[1]+(v[1]-u[1])*q]};['b','a','l','L'].forEach(function(k){o[k]=a[k]+(c[k]-a[k])*q});o.c=M(a.c,c.c);o.w=M(a.w,c.w);if(d){o.w=[o.w[0]+(d[0]||0),o.w[1]+(d[1]||0)];o.c=[o.c[0]+(d[0]||0)*.5,o.c[1]+(d[1]||0)*.5]}if(a.s&&c.s)o.s=M(a.s,c.s);return o}
function V(w,d){return W2(w,w,0,d)}
// Viento: cintas de acuarela.
function ribbon(b,x0,y0,x1,amp,w,C,f){for(var x=x0;x<=x1;x+=.6){var q=(x-x0)/(x1-x0),y=y0+Math.sin(q*7+y0+(f||0))*amp,h=Math.round(w*Math.sin(Math.PI*Math.min(1,q*.8+.05)));for(var k=0;k<h;k++)b.set(Math.round(vx(x)),Math.round(vy(y))+k,C[k==0?4:k==1?3:2])}}
function sweep(b,cx,cy,R,a0,a1,w){for(var y=0;y<H;y++)for(var x=0;x<W;x++){var X=ux(x)-cx,Y=uy(y)-cy,d=Math.hypot(X,Y),a=Math.atan2(Y,X)*180/Math.PI,q=(a-a0)/(a1-a0);if(q<0||q>1)continue;var k=w*Math.pow(q,1.2);if(k<1.2||d>R||d<R-k)continue;var z=(R-d)/k;b.set(x,y,z<.3?SNOW[4]:z<.6?BLUE[4]:TEAL[3])}}
// Alas: plegadas, cruzadas al frente, abiertas, abajo y arriba.
var NF={c:[2,29],w:[8,46],b:72,a:100,l:30,L:16},FF={c:[57,29],w:[54,45],b:106,a:80,l:27,L:15};
var NM={c:[3,29],w:[14,45],b:58,a:62,l:31,L:18},FM={c:[57,29],w:[53,45],b:112,a:106,l:27,L:16};
var NO={c:[4,5],w:[-7,10],b:92,a:184,l:24,L:17},FO={c:[56,4],w:[70,8],b:88,a:-6,l:23,L:19};
var ND={c:[0,20],w:[-9,35],b:82,a:122,l:25,L:20},FD={c:[60,19],w:[69,34],b:98,a:58,l:24,L:19};
var NU={c:[-2,17],w:[1,-1],b:118,a:242,l:24,L:17},FU={c:[62,16],w:[60,-2],b:62,a:-62,l:23,L:16};
var SLAP={s:[22,28],c:[40,16],w:[55,25],b:100,a:10,l:23,L:21},TUCK={s:[40,30],c:[34,40],w:[30,46],b:140,a:110,l:8,L:8,n:5};
var STAND={nf:[23,62],ff:[36,62],face:CALM,nw:NF,fw:FF},AIR={na:.8,fa:.8,tl:130,to:.26};
var i,a;
// En guardia: respira hondo y las plumas suben y bajan.
[[0,0],[-.7,-1.2],[-1.2,-2],[-.6,-1]].forEach(function(q){add(STAND,{hy:q[0],nw:V(NF,[q[1],q[1]*.6]),fw:V(FF,[-q[1],q[1]*.6])})});
add(STAND,{face:['calm','shut']});
// Gestos: se acomoda las plumas, sacude la cabeza y mira a lo lejos.
[[-34,-6,6,0],[-46,-9,10,0],[-38,-7,7,1]].forEach(function(q,n){add(STAND,{h:-8,hx:q[1]*.35,hy:q[2]*.4,face:['calm','shut'],beak:n==1?'open':0,crest:1,nw:W2(NF,ND,.16+n%2*.1)})});
add(STAND,{h:-9,crest:3,face:['calm','shut']});add(STAND,{h:8,crest:2,face:['calm','shut']});
add(STAND,{h:-7,hy:-1,face:['firm','calm']});add(STAND,{h:-7,hy:-1.6,crest:1,face:['firm','calm']});
// Caminar: pasos cortos. Correr: casi vuela, con las alas hacia atrás.
function step(i,s,l,b){var p=i/8*T2,u=function(q){return Math.max(0,Math.sin(q))*l};return {n:[24+Math.cos(p)*s,62-u(p)],f:[35-Math.cos(p)*s,62-u(p+Math.PI)],y:-Math.abs(Math.sin(p))*b,c:Math.cos(p),s:Math.sin(p)}}
for(i=0;i<8;i++){a=step(i,4.6,3,1.2);add(STAND,{t:a.s*3,h:-a.s*3,y:a.y,nf:a.n,ff:a.f,nw:V(NF,[a.c*1.6,a.y]),fw:V(FF,[a.c*1.6,a.y])})}
for(i=0;i<8;i++){a=step(i,7,5,2.4);add(STAND,{t:18,h:-12,x:1,y:a.y-1,nf:[a.n[0]-3,a.n[1]],ff:[a.f[0]-2,a.f[1]],tl:162,face:FIRM,crest:2,
 nw:{c:[1,20+a.y],w:[-8,32+a.c*3],b:78,a:140,l:23,L:19},fw:{s:[42,28],c:[37,24],w:[26,30+a.c*3],b:120,a:150,l:14,L:12}})}
// Salto: aletea hacia abajo, se abre y cae con las alas arriba.
add(STAND,AIR,{t:-4,y:-6,nf:[24,57],ff:[34,56],nw:ND,fw:FD,crest:-1});add(STAND,AIR,{t:2,y:-7,nf:[22,56],ff:[32,56],nw:W2(NO,ND,.4),fw:W2(FO,FD,.4)});add(STAND,AIR,{t:6,y:-4,nf:[22,60],ff:[33,60],nw:W2(NO,NU,.45),fw:W2(FO,FU,.45),crest:3,face:['calm','focus']});
// Golpe 1 (J), aletazo: abre el ala atrás, barre, sostiene y vuelve.
add(STAND,{t:-9,x:-2,nf:[20,62],ff:[36,62],face:FIRM,nw:{s:[17,28],c:[2,10],w:[-7,14],b:88,a:186,l:24,L:18},fw:{c:[55,32],w:[50,44],b:112,a:96,l:20,L:12}});
var S1={t:13,x:3,nf:[17,62],ff:[37,62],tl:150,face:FIRM,beak:'open',crest:-1,nw:SLAP,fw:TUCK};
add(STAND,S1,{fx:function(b){sweep(b,38,34,41,-100,12,11)}});
add(STAND,S1,{nw:V(SLAP,[-2,4])});
add(STAND,{t:5,x:1,nf:[20,62],ff:[37,62],tl:146,face:FIRM,nw:{s:[21,28],c:[26,24],w:[36,38],b:86,a:52,l:25,L:18},fw:W2(FF,FM,1)});
// Golpe 2 (I), garras: se agacha, sube con un aletazo, clava las dos, sostiene y vuelve.
add(STAND,{t:8,y:2,nf:[23,62],ff:[36,62],face:FIRM,nw:W2(NF,NO,.5),fw:W2(FF,FO,.5)});
add(STAND,{t:-20,x:-3,y:-6,nf:[27,55],ff:[36,52],na:-.2,fa:-.3,tl:110,face:FIRM,nw:W2(NO,NU,.6),fw:W2(FO,FU,.5)});
var S2={t:-42,x:-3,y:-8,nf:[41,47],ff:[49,41],na:-.75,fa:-.75,tl:96,face:FIRM,beak:'open',nw:{s:[9,30],c:[-3,8],w:[-9,6],b:106,a:206,l:23,L:16},fw:{s:[28,14],c:[40,-1],w:[50,1],b:66,a:-24,l:20,L:18}};
add(STAND,S2,{fx:function(b){[[60,30],[63,35],[62,42]].forEach(function(q){for(var i=0;i<9;i++)b.rect(Math.round(vx(q[0]+i*.5)),Math.round(vy(q[1]+i*1.05)),i>2&&i<7?2:1,1,i<4?SNOW[4]:ORNG[3])})}});
add(STAND,S2,{t:-38,nf:[40,49],ff:[48,43],nw:mix(S2.nw,{c:[-4,12],w:[-9,14],a:188}),fw:mix(S2.fw,{w:[51,6],a:-10})});
add(STAND,{t:-10,x:-1,y:-3,nf:[25,60],ff:[36,58],na:.1,tl:126,face:FIRM,nw:ND,fw:FD});
// Se cubre envuelta en sus alas.
[0,1].forEach(function(q){add(STAND,{t:-5,x:-2,y:q,h:8,hy:2,face:['worry','shut'],nw:{s:[20,27+q],c:[32,16+q],w:[49,24+q],b:92,a:78,l:26,L:30,k:2},fw:{c:[57,22],w:[56,40],b:112,a:98,l:22,L:16}})});
// Recibe un golpe y se recupera; sale lanzada.
add(STAND,{t:-20,x:-4,y:-1,h:-8,nf:[22,62],ff:[37,60],face:['worry','hurt'],beak:'open',crest:3,nw:W2(NF,NO,.5),fw:W2(FF,FO,.6)});add(STAND,{t:-8,x:-2,face:['worry','shut'],crest:1,nw:W2(NF,ND,.35),fw:W2(FF,FD,.35)});
[0,1].forEach(function(q){add(STAND,{t:-30-q*4,x:-3,y:-5,h:-6,nf:[36,57-q*2],ff:[45,52],na:-.4,fa:-.5,tl:100,face:['worry','wide'],beak:'open',crest:3,nw:{s:[12,30],c:[2,12+q*3],w:[-7,9+q*7],b:94,a:190,l:22,L:16},fw:{s:[32,18],c:[44,3+q*3],w:[56,6+q*6],b:80,a:-8,l:20,L:16}})});
// KO: ocho giros.
for(i=0;i<8;i++)add(STAND,{t:-6,nf:[24,60],ff:[35,60],na:.4,fa:.4,tl:120,face:['worry','hurt'],beak:'open',crest:3,nw:{c:[3,25],w:[2,42],b:80,a:112,l:23,L:17},fw:{c:[56,24],w:[58,41],b:104,a:72,l:22,L:16},spin:-i*45});
// Planea (54-57): las puntas suben y bajan con el viento.
[0,1.6,3,1.6].forEach(function(q,n){add(STAND,AIR,{t:10,y:-6+q*.3,nf:[18,58],ff:[28,59],na:.7,fa:.7,tl:160,nw:V(NO,[0,q]),fw:V(FO,[0,q]),fx:function(b){for(var k=0;k<3;k++){var x=62-((n*13+k*29)%84);b.rect(Math.round(vx(x)),Math.round(vy(46+k*7)),7-k,1,[TEAL,BLUE,VIOL][k][3])}}})});
// Segundo brinco (58-60): alas arriba, aletazo y subida.
add(STAND,AIR,{t:-2,y:-6,nf:[24,58],ff:[34,57],nw:NU,fw:FU,face:['up','calm']});
add(STAND,AIR,{t:-4,y:-9,nf:[24,54],ff:[34,53],tl:112,crest:2,face:['up','calm'],nw:ND,fw:FD,fx:function(b){ribbon(b,2,60,28,1.5,3,TEAL);ribbon(b,30,63,58,1.5,3,BLUE);drops(b,[[10,55,1,BLUE],[50,57,1,TEAL],[30,58,0,VIOL]])}});
add(STAND,AIR,{t:-4,y:-9,nf:[24,55],ff:[33,55],tl:106,face:['up','calm'],nw:{c:[2,26],w:[3,44],b:80,a:104,l:23,L:19},fw:{c:[57,25],w:[58,43],b:100,a:76,l:22,L:18}});
// Viento que levanta (61-63): junta aire abajo, sube las alas y las sostiene.
add(STAND,{t:10,y:1,nf:[21,62],ff:[36,62],face:['calm','shut'],nw:{c:[3,27],w:[14,47],b:70,a:40,l:25,L:18},fw:{c:[57,30],w:[58,46],b:108,a:70,l:22,L:16}});
[0,1].forEach(function(q){add(STAND,{t:-5,nf:[22,62],ff:[36,62],face:q?['calm','shut']:FIRM,beak:q?0:'open',crest:3,nw:V(NU,[0,q*2.4]),fw:V(FU,[0,q*2.4]),fx:function(b){ribbon(b,58,20-q*3,72,1.5,3,TEAL,q*2);ribbon(b,60,34-q*3,74,1.5,3,BLUE,q*2);drops(b,[[64,12-q*3,1,TEAL],[72,27-q*3,0,VIOL]])}})});
// Ráfaga que aturde (64-66): echa las dos alas atrás, sopla con ellas y vuelve.
add(STAND,{t:-10,x:-3,nf:[20,62],ff:[36,62],face:FIRM,nw:{s:[16,28],c:[0,14],w:[-7,22],b:90,a:168,l:23,L:18},fw:{s:[36,24],c:[46,8],w:[56,3],b:70,a:-40,l:19,L:16}});
var S4={t:9,x:-2,nf:[17,62],ff:[34,62],face:FIRM,beak:'open',tl:150,nw:{s:[21,29],c:[40,22],w:[53,31],b:104,a:8,l:22,L:20},fw:{c:[54,8],w:[65,13],b:80,a:-20,l:20,L:18}};
add(STAND,S4,{fx:function(b){ribbon(b,59,24,82,2,4,VIOL);ribbon(b,62,34,84,2,6,BLUE);ribbon(b,60,45,80,2,4,TEAL)}});
add(STAND,{t:3,x:-1,nf:[20,62],ff:[36,62],nw:{s:[21,28],c:[26,24],w:[37,40],b:86,a:56,l:25,L:18},fw:FM});
// Medita (67-70) y abre un ojo (71).
[0,.7,1.2,.7].forEach(function(q){add(STAND,{nf:[23,62],ff:[35,62],h:4,hy:-q,face:['calm','shut'],nw:V(NM,[-q,-q]),fw:V(FM,[q,-q])})});add(STAND,{nf:[23,62],ff:[35,62],h:4,nw:NM,fw:FM});
// Caza: despega (72-73) y cae en picada con las garras (74-75).
add(STAND,AIR,{t:-12,y:-7,nf:[24,56],ff:[34,55],tl:104,face:FIRM,nw:NU,fw:FU});add(STAND,AIR,{t:-12,y:-8,nf:[24,56],ff:[34,55],tl:104,face:FIRM,nw:ND,fw:FD});
[0,1].forEach(function(q){add(STAND,{t:-34,x:-6,y:-12,h:34,nf:[37,57],ff:[46,52],na:.35,fa:.3,tl:128,to:.16,face:FIRM,beak:'open',crest:4,nw:{s:[4,27],c:[-8,13],w:[-8,-1+q],b:128,a:258,l:20,L:15},fw:{s:[24,14],c:[33,4],w:[31,-6+q],b:40,a:-84,l:19,L:13},fx:function(b){[[6,2,14],[24,-6,9],[47,3,13],[58,16,10]].forEach(function(k,n){b.rect(Math.round(vx(k[0])),Math.round(vy(k[1]-q*4)),1,k[2],[TEAL,SNOW,BLUE,VIOL][n][3])})}})});
function spin(b,g){var o=new Buf(),t=-g*Math.PI/180,s=Math.sin(t),k=Math.cos(t),cx=Math.round(vx(31)),cy=Math.round(vy(38));for(var y=0;y<H;y++)for(var x=0;x<W;x++){var u=x-cx,v=y-cy+3,X=Math.round(cx+u*k-v*s),Y=Math.round(cy+u*s+v*k);if(b.has(X,Y)){var n=(Y*W+X)*4;o.set(x,y,[b.d[n],b.d[n+1],b.d[n+2]])}}return o}
function frame(p){var o=render(p);if(p.spin)for(var n in o)o[n]=spin(o[n],p.spin);return o}
