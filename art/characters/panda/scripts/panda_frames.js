// Animación completa. Los primeros 54 cuadros tienen el mismo orden que los de los otros personajes.
var F=[],o_,T2=Math.PI*2,CALM=['calm','open'],RAGE=['rage','focus'],JOY=['calm','joy'];
function streaks(b,L,c){L.forEach(function(q){b.rect(Math.round(vx(q[0])),Math.round(vy(q[1])),q[2],1,c)})}
function swoosh(b,cx,cy,R,a0,a1,w,fade){for(var y=0;y<H;y++)for(var x=0;x<W;x++){var X=ux(x)-cx,Y=uy(y)-cy,d=Math.hypot(X,Y),a=Math.atan2(Y,X)*180/Math.PI,q=(a-a0)/(a1-a0);if(q<0||q>1)continue;var k=w*Math.pow(q,1.1);if(k<1.2||d>R||d<R-k)continue;b.set(x,y,d>R-k*.35?IVORY:d>R-k*.7?CANE[3]:CANE[2])}}
var STAND={y:-2,nf:[22,62],ff:[41,62],nh:[10,46],fh:[55,44],fs:-1,fo:1,st:[57,29,-90,68]};
var SEAT={sit:1,st:[9,33,-97,64],sb:1,y:0,nh:[11,52],fh:[51,51],fo:0,face:JOY};
var BACK={st:[20,28,-128,58],sb:1,fo:0};
function mix(){var o={};for(var i=0;i<arguments.length;i++)for(var k in arguments[i])o[k]=arguments[i][k];return o}
function add(){F.push(mix.apply(null,arguments))}
var i,a;
// En guardia: se balancea con la música, como quien no puede dejar de bailar.
[[0,0,0],[1,1,2],[1.6,0,0],[1,-1,-2]].forEach(function(q){add(STAND,{y:-2+q[0],x:q[1],t:q[2],nh:[10+q[1],46+q[0]],fh:[55,44+q[0]*.5]})});
add(STAND,{face:['calm','shut']});
// Gestos, ya sentado: come bambú, se rasca la panza y tararea.
function eat(y,m,l){return mix(SEAT,{fh:[51,39+y],face:['calm',m=='open'?'open':'shut'],mouth:m,fx:function(b){staff(b,[50,32+y,-62,l]);grip(b,o_['brazo-lejano'],[51,39+y])}})}
F.push(eat(5,'open',19));F.push(eat(0,'chew',17));F.push(eat(1,'smile',17));
add(SEAT,{sb:1,fh:[41,49],fo:1,face:['calm','shut'],hx:-1});add(SEAT,{fh:[44,52],fo:1,face:['calm','shut'],hx:-1,hy:1});
add(SEAT,{t:-4,h:-5,fh:[50,50],mouth:'open'});add(SEAT,{t:4,h:5,fh:[52,51],mouth:'smile'});
// Caminar: se bambolea de un lado a otro. Correr: inclinado y con el bastón hacia atrás.
function step(i,s,l,b){var p=i/8*T2,u=function(q){return Math.max(0,Math.sin(q))*l};return {n:[23+Math.cos(p)*s,62-u(p)],f:[40-Math.cos(p)*s,62-u(p+Math.PI)],y:-2-Math.abs(Math.sin(p))*b,c:Math.cos(p),s:Math.sin(p)}}
for(i=0;i<8;i++){a=step(i,5,4,1.6);add(STAND,{t:2+a.s*4,h:-a.s*3,y:a.y,nf:a.n,ff:a.f,nh:[11-a.c*4,46+a.y*.5],fh:[56+a.c*2,43+a.y*.5],st:[58+a.c*2,28+a.y*.5,-88+a.c*4,66]})}
for(i=0;i<8;i++){a=step(i,10,7,3);add(STAND,{t:14,h:-8,x:2,y:a.y,nf:[a.n[0]-1,a.n[1]],ff:a.f,nh:[15-a.c*5,45+a.y*.5],fh:[60+a.c*3,42-a.c*2],fo:0,st:[13,42+a.y*.4,170-a.c*3,60],sb:0,face:['calm','focus']})}
// Salto: sube, flota arriba y cae.
add(STAND,{t:-4,y:-5,nf:[23,61],ff:[40,60],nh:[8,42],fh:[55,34],st:[57,22,-84,62],face:['calm','wide']});add(STAND,{t:3,y:-6,nf:[21,56],ff:[42,56],nh:[8,34],fh:[57,33],st:[59,24,-74,62],mouth:'open',face:JOY});add(STAND,{t:6,y:-4,nf:[22,60],ff:[42,61],nh:[9,27],fh:[57,30],st:[59,17,-80,58],face:['worry','wide']});
// Golpe 1 (J), estocada: recoge, clava, sostiene y vuelve.
add(STAND,{t:-7,x:-4,y:0,nf:[14,62],ff:[40,62],nh:[5,45],fh:[28,43],st:[15,44,-4,72],face:RAGE,mouth:'firm'});
add(STAND,{t:10,x:4,y:0,nf:[12,62],ff:[50,62],nh:[35,43],fh:[60,42],st:[57,42,-3,72],face:RAGE,mouth:'open',fx:function(b){streaks(b,[[69,34,9],[74,49,8],[68,53,7]],IVORY)}});
add(STAND,{t:9,x:3,y:0,nf:[13,62],ff:[49,62],nh:[33,43],fh:[58,42],st:[55,42,-2,72],face:RAGE,mouth:'open'});
add(STAND,{t:2,x:0,y:-1,nf:[18,62],ff:[43,62],nh:[17,48],fh:[55,42],st:[47,40,-30,68],face:['rage','focus'],mouth:'firm'});
// Golpe 2 (I), bastonazo: lo alza, toma impulso, pega, sostiene y vuelve.
add(STAND,{t:-5,x:-1,y:-1,nf:[18,62],ff:[43,61],nh:[7,29],fh:[54,40],fs:1,fo:0,st:[5,10,-98,60],face:RAGE,mouth:'firm'});
add(STAND,{t:-10,x:-2,y:0,nf:[16,62],ff:[45,60],nh:[7,27],fh:[52,39],fs:1,fo:0,st:[0,11,-113,60],face:['rage','wide'],mouth:'open'});
add(STAND,{t:14,x:3,y:0,nf:[14,62],ff:[47,62],nh:[37,43],fh:[56,50],st:[55,49,20,66],face:RAGE,mouth:'open',fx:function(b){swoosh(b,34,42,56,-88,18,13)}});
add(STAND,{t:14,x:3,y:1,nf:[14,62],ff:[47,62],nh:[37,44],fh:[56,51],st:[55,50,20,66],face:RAGE,mouth:'firm',fx:function(b){[[78,60,4],[86,57,3],[72,61,3],[90,61,3]].forEach(function(q){b.rect(Math.round(vx(q[0])),Math.round(vy(q[1])),q[2],2,SNOW[3])})}});
add(STAND,{t:5,x:1,y:-1,nf:[18,62],ff:[44,62],nh:[20,48],fh:[56,45],st:[54,40,-28,66],face:['rage','focus'],mouth:'firm'});
// Se cubre con el bastón cruzado.
[0,1].forEach(function(q){add(STAND,{t:-5,x:-2,y:-1+q,nf:[18,62],ff:[43,62],nh:[34,45+q],fh:[52,30+q],st:[44,37+q,-58,64],face:['worry','shut'],mouth:'firm'})});
// Recibe un golpe y se recupera; sale lanzado.
add(STAND,{t:-17,x:-4,y:-1,h:-6,nf:[19,62],ff:[44,60],nh:[4,34],fh:[48,29],st:[52,20,-62,60],face:['worry','hurt'],mouth:'open'});add(STAND,{t:-7,x:-2,nf:[20,62],ff:[43,62],nh:[8,43],fh:[53,39],st:[56,28,-80,64],face:['worry','shut'],mouth:'firm'});
[0,1].forEach(function(q){add(STAND,{t:-24-q*4,x:-3,y:-4,h:-5,nf:[32,60-q*2],ff:[50,56],nh:[2,27+q*4],fh:[43,24+q*3],st:[47,18+q*3,-52+q*8,56],face:['worry','wide'],mouth:'open'})});
// KO: ocho giros, abrazado a su bastón.
for(i=0;i<8;i++)add(STAND,{t:-8,nf:[21,61],ff:[42,61],nh:[7,38],fh:[52,34],st:[31,36,-52,62],sb:1,fo:0,face:['worry','hurt'],mouth:'open',spin:-i*45});
// Sentarse (54-55), sentado respirando (56-59) y parpadeo (60).
add(STAND,{y:2,t:4,nf:[19,62],ff:[44,62],nh:[11,48],fh:[53,48],st:[40,35,-94,62],sb:1,fo:0,face:CALM});add(SEAT,{y:-3,nh:[8,46],fh:[53,43],st:[12,31,-97,62],face:['calm','wide']});
[0,.6,1.2,.6].forEach(function(q,n){add(SEAT,{y:0,hy:q,nh:[11,52],fh:[51,51+q*.4],face:n==2?JOY:CALM})});add(SEAT,{face:['calm','shut']});
// Especial: lanza un abanico con cada brazo (61-63 el cercano, 64-66 el lejano).
add(STAND,BACK,{t:-9,x:-4,y:-1,nf:[15,62],ff:[41,62],nh:[1,32],fh:[52,39],face:RAGE,mouth:'firm',nf2:[[0,28,17,-115,1.15]]});
add(STAND,BACK,{t:12,x:3,y:-1,nf:[14,62],ff:[48,62],nh:[38,38],fh:[56,46],face:RAGE,mouth:'open',fx:function(b){streaks(b,[[46,32,8],[49,37,11],[46,42,7]],PINK[3])}});
add(STAND,BACK,{t:6,x:1,y:-1,nf:[17,62],ff:[45,62],nh:[32,44],fh:[55,45],face:JOY,mouth:'smile'});
add(STAND,BACK,{t:-8,x:-4,y:-1,nf:[15,62],ff:[41,62],nh:[4,46],fh:[48,28],face:RAGE,mouth:'firm',ff2:[[49,24,17,-62,1.15]]});
add(STAND,BACK,{t:10,x:3,y:-1,nf:[14,62],ff:[48,62],nh:[13,47],fh:[63,38],face:RAGE,mouth:'open',fx:function(b){streaks(b,[[71,32,7],[73,37,9],[71,43,6]],PINK[3])}});
add(STAND,BACK,{t:5,x:1,y:-1,nf:[17,62],ff:[45,62],nh:[13,48],fh:[57,43],face:JOY,mouth:'smile'});
// Danza de pétalos: gira las caderas y abre los abanicos arriba, a los lados y abajo.
[[-8,-3,[3,30],[53,29],-120,-55,0],[0,0,[4,40],[57,39],178,2,1],[9,3,[8,27],[57,31],-100,-35,0],[0,0,[5,46],[56,46],150,30,1],[-10,-3,[1,37],[50,27],-170,-75,0],[8,3,[8,27],[58,40],-105,8,1]].forEach(function(q,n){
 add(STAND,BACK,{t:q[0],h:-q[0]*.6,x:q[1],y:-2+q[6]*1.5,nf:[21+(n%2?-3:0),62-(n==0||n==4?5:0)],ff:[42+(n%2?3:0),62-(n==2?5:0)],nh:q[2],fh:q[3],face:JOY,mouth:n%2?'smile':'open',
  nf2:[[q[2][0],q[2][1],17,q[4],1.15]],ff2:[[q[3][0],q[3][1],17,q[5],1.15]],fx:function(b){for(var k=0;k<9;k++){var g=hash(k,n,3)*T2,d=36+hash(k,n,4)*12,X=Math.round(vx(31+Math.cos(g)*d)),Y=Math.round(vy(36+Math.sin(g)*d*.75));b.rect(X,Y,2,1,PINK[2]);b.set(X+1,Y+1,PINK[3])}}})});
function spin(b,g){var o=new Buf(),t=-g*Math.PI/180,s=Math.sin(t),k=Math.cos(t),cx=Math.round(vx(31)),cy=Math.round(vy(38));for(var y=0;y<H;y++)for(var x=0;x<W;x++){var u=x-cx,v=y-cy+3,X=Math.round(cx+u*k-v*s),Y=Math.round(cy+u*s+v*k);if(b.has(X,Y)){var n=(Y*W+X)*4;o.set(x,y,[b.d[n],b.d[n+1],b.d[n+2]])}}return o}
function frame(p){var o=render(p);if(p.spin)for(var n in o)o[n]=spin(o[n],p.spin);return o}
