// Escenario de cerezos, dibujado entero con formas propias. Unidades: pixeles del arte (640x360).
var D4=[0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5];
function ton(p,t,x,y,d){var k=clamp(t,0,.999)*p.length+((D4[(y&3)*4+(x&3)]+.5)/16-.5)*d;return p[clamp(Math.floor(k),0,p.length-1)]}
function mask(P){var m=new Uint8Array(W*H);poly({set:function(){}},P,function(x,y){if(x>=0&&y>=0&&x<W&&y<H)m[y*W+x]=1;return null});return m}
function at(m,x,y){return y<0||(x>=0&&x<W&&y<H&&m[y*W+x])}
function each(m,f){for(var i=0;i<m.length;i++)if(m[i])f(i%W,i/W|0)}
// Altura de un perfil de puntos [x,y].
function prof(P,x){for(var i=0;i+1<P.length;i++)if(x>=P[i][0]&&x<P[i+1][0])return P[i][1]+(P[i+1][1]-P[i][1])*(x-P[i][0])/(P[i+1][0]-P[i][0]);return 999}
var WOOD=pal('2e1a24 523032 7c4a3c a46a4a c88e60 e6b884'),TILE=pal('1e3654 2a4e72 3a6c94 5290b4 7ab4d0 aed8e4'),INK=hex('281830');
var PINK=pal('8c1e5c b43278 d84e94 ee7ab0 f8a4ca fccadf feeaf3'),LEAF=pal('1c4854 265e60 34746a 4a8c70 68a678 94c488'),STONE=pal('302a48 4c4a6a 6e6e90 949cb4 bcc4d2 e2e8ec');
// Contorno oscuro alrededor de lo ya dibujado en la capa.
function outline(b,c){var L=[];for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(!b.has(x,y)&&(b.has(x-1,y)||b.has(x+1,y)||b.has(x,y-1)||b.has(x,y+1)))L.push([x,y]);L.forEach(function(p){b.set(p[0],p[1],c)})}
// Madera: post en vertical, beam en horizontal.
function post(b,x,y,w,h,s,k){for(var j=0;j<h;j++)for(var i=0;i<w;i++){var u=i/(w-1||1),t=.68-u*.42+(noise((x+i)/1.2,(y+j)/11,s)-.5)*.42+(k||0);if(i==0)t+=.08;b.set(x+i,y+j,ton(WOOD,t,x+i,y+j,.25))}}
function beam(b,x,y,w,h,s,k){for(var j=0;j<h;j++)for(var i=0;i<w;i++){var t=.7-j/(h-1||1)*.42+(noise((x+i)/13,(y+j)/1.1,s)-.5)*.42+(k||0);if(j==0)t+=.12;b.set(x+i,y+j,ton(WOOD,t,x+i,y+j,.25))}}
function brace(b,x0,y0,x1,y1){b.line(x0,y0,x1,y1,5,WOOD[0]);b.line(x0,y0,x1,y1,3,WOOD[2]);b.line(x0,y0-1,x1,y1-1,1,WOOD[4])}
// Nube de flores: puffs con la orilla y la luz rotas en grupos de petalos.
function bloom(b,L,p,s,g,o,k){var B=new Buf(),C=new Buf(),A=g||7;puffs(B,L,p,{lx:-.4,dither:.5,shade:function(x,y){return (noise(x/1.5,y/1.5,s)-.5)*.5-(hash(x>>1,y>>1,s)>.86?.24:0)+(k?k(x,y):0)}});
 for(var y=0;y<H;y++)for(var x=0;x<W;x++){var u=Math.round(x+(noise(x/3.2,y/3.2,s+1)-.5)*A*1.7+(hash(x>>1,y>>1,s+3)-.5)*2.5),v=Math.round(y+(noise(x/3.2,y/3.2,s+2)-.5)*A*1.7+(hash(x>>1,y>>1,s+4)-.5)*2.5);if(!B.has(u,v))continue;var j=(v*W+u)*4;C.set(x,y,[B.d[j],B.d[j+1],B.d[j+2]])}
 if(o)outline(C,o);for(y=0;y<H;y++)for(x=0;x<W;x++)if(C.has(x,y)){j=(y*W+x)*4;b.set(x,y,[C.d[j],C.d[j+1],C.d[j+2]])}}
function runs(x,s){var i=Math.floor(x),f=sm(x-i);return hash(i,s,21)*(1-f)+hash(i+1,s,21)*f}
function leaf(b,x,y,a,l,c,w){for(var i=0;i<l;i+=.6){var k=Math.sin(Math.PI*Math.min(1,(i+1)/l))*(w||1.3);for(var q=-k/2;q<=k/2;q+=.5)b.set(Math.round(x+Math.cos(a)*i-Math.sin(a)*q),Math.round(y+Math.sin(a)*i+Math.cos(a)*q),c)}}
function spray(b,x,y,s,k){var n=3+Math.floor(hash(s,1,7)*3);for(var i=0;i<n;i++){var a=.2+(i+.5)/n*2.7+(hash(s,i,8)-.5)*.5;leaf(b,x,y,a,6+hash(s,i,9)*7,LEAF[clamp(Math.floor(k+hash(s,i,10)*1.8),0,5)],1.9)}}

var SKY=pal('6c9ed2 7aa9d8 8ab4dc 9abee2 aac6e6 baccea c8d0ec d6d2ec e4d4ec f0daec');
draw('cielo',function(b){for(var y=0;y<332;y++)for(var x=0;x<W;x++){var t=y/165*9.4,k=Math.floor(t),f=t-k;f=f<.25?0:f>.75?1:(f-.25)*2;b.set(x,y,SKY[Math.min(9,k+(f>(D4[(y&3)*4+(x&3)]+.5)/16?1:0))])}});

draw('montes',function(b){
 function ridge(P,C,s,end){for(var x=0;x<W;x++){var h=prof(P,x)+(noise(x/3,1,s)-.5)*3;for(var y=Math.round(h);y<end;y++){var k=clamp((prof(P,x+4)-prof(P,x-4))/8,-1,1);if(k!==k)k=0;var z=clamp((y-h-6)/38,0,1),n=fbm((x+(y-h)*.5)/6,y/9,s+3,3);b.set(x,y,z>.08+bay(x,y)*.92?C[4]:ton(C.slice(0,4),.5-k*.25+(n-.5)*1+z*.3,x,y,.45))}}}
 ridge([[0,112],[130,108],[165,96],[190,86],[206,90],[226,103],[250,112],[280,108],[310,98],[334,90],[352,95],[376,106],[404,98],[430,82],[448,72],[462,76],[480,90],[505,98],[640,104]],pal('8c9ccc 9aa8d4 a8b4da b8c0e0 ccd0ea'),11,150);
 ridge([[0,124],[150,122],[185,112],[215,118],[250,126],[290,121],[325,116],[360,122],[400,125],[440,111],[470,106],[500,116],[640,122]],pal('7480ba 838cc2 949aca a6a8d2 bcb8de'),14,160);
 // Pagoda lejana.
 var A=pal('6466a2 7476ae 8e8ec0 aaaad0'),X=490;for(var i=0;i<4;i++){var yy=78+i*11,w=8+i*2.6;for(var v=0;v<4;v++){var hw=w*(.35+.65*Math.pow(v/3,1.5));for(var x=Math.round(X-hw);x<=X+hw;x++)b.set(x,yy+v,A[v==3?0:x<X-hw*.2?2:1])}b.set(Math.round(X-w)-1,yy+2,A[1]);b.set(Math.round(X+w)+1,yy+2,A[1]);for(v=4;v<11;v++)for(x=Math.round(X-w*.55);x<=X+w*.55;x++)b.set(x,yy+v,A[(x-X+20)%4==0?0:x<X?3:2])}for(i=0;i<13;i++)b.set(X,65+i,A[i%3?1:0])});

// Bambú a los dos lados: masa oscura, cañas y hojas.
var GROVE=[[0,-5],[100,-5],[118,8],[132,22],[140,40],[143,62],[150,82],[158,100],[164,120],[166,332]];
draw('bambu',function(b){function edge(y){for(var i=0;i+1<GROVE.length;i++)if(y>=GROVE[i][1]&&y<GROVE[i+1][1]){var a=GROVE[i],c=GROVE[i+1];return a[0]+(c[0]-a[0])*(y-a[1])/(c[1]-a[1])}return 100}
 var edge0=edge;[0,1].forEach(function(R){function X(x){return R?W-1-x:x}
  edge=function(y){return edge0(y)-(R?24*clamp((190-y)/60,0,1):8)};
  for(var y=0;y<332;y++){var e=edge(y)-6+(noise(y/5,R,21)-.5)*12;for(var x=0;x<e;x++){var n=fbm(x/13,y/11,22+R,4),t=.2+(n-.5)*.9-Math.max(0,y-190)/420;b.set(X(x),y,ton(LEAF.slice(0,4),t,x,y,.5))}}
  for(var k=0;k<250;k++){var y=hash(k,1,23+R)*200,x=hash(k,2,23+R)*(edge(y)-4);spray(b,X(x),y-4,k+R*300,.4)}
  for(k=0;k<17;k++){var x0=4+k*9+hash(k,3,24+R)*6,w=k%3==0?5:k%3==1?4:3,ln=(hash(k,4,24+R)-.35)*26,g=20+hash(k,5,24+R)*8,of=hash(k,6,24+R)*20,dk=k%3==2?-.22:k%3==1?-.08:.04;
   for(y=0;y<332;y++){var cx=x0+ln*Math.pow(1-y/332,1.6);if(cx>edge(y)-5)continue;var q=(y+of)%g;for(var i=0;i<w;i++){var t=.72-i/(w-1)*.55+dk+(noise(k,y/9,25)-.5)*.2;if(q<1)t=.05;else if(q<2)t+=.2;b.set(X(Math.round(cx)+i),y,ton(LEAF,t,x0+i,y,.25))}}}
  for(k=0;k<150;k++){y=hash(k,1,26+R)*185-4;x=hash(k,2,26+R)*(edge(Math.max(y,0))-2);spray(b,X(x),y,k+R*200+900,1.3)}
  // Hojas sueltas en la orilla, para que no corte en seco.
  for(k=0;k<70;k++){y=k*2.7-6+hash(k,1,28)*3;spray(b,X(edge(Math.max(y,0))-5+hash(k,2,28+R)*7),y,k+R*90+1500,k%4==0?2.6:1.2)}})});

// Jardín que se ve por el centro.
draw('jardin',function(b){var G=pal('4a8440 66a044 88bc4c aad25c cce680'),A=pal('30606e 3e7884 52909a 6caab6 8ec2d2 b0d2e6'),x,y,i;
 function shore(x){return 243+Math.pow(Math.abs(x-325)/85,1.6)*20+(noise(x/7,2,31)-.5)*6}
 for(x=240;x<414;x++){var h=184+(noise(x/14,1,31)-.5)*7,o=Math.round(shore(x));for(y=Math.round(h);y<332;y++){var n=fbm(x/22,y/5,32,3);
  if(y<o){var t=.88-(y-h)/75*.55+(n-.5)*.6;if(hash(x,y>>1,35)>.9)t+=.15;if(hash(x>>1,y>>1,36)>.95)t-=.2;b.set(x,y,ton(G,t,x,y,.4));continue}
  // Agua: franjas quietas, mas clara lejos; los cerezos se reflejan en rosa.
  var d=(y-o)/(332-o),m=runs(x/13+hash(y>>1,1,37)*9,y>>1),c=ton(A,.9-d*.62+(m-.5)*.26,x,y,.35),q=runs(x/9+hash(y,1,38)*9,y+200);
  if(q>.8-Math.abs(x-325)/85*.12+Math.abs(d-.3)*.35)c=hex(q>.9?'ea98c8':'d67cb4');if(q<.07&&d<.8)c=A[5];if(y-o<2)c=hex(y==o?'34603c':'2c5460');b.set(x,y,c)}}
 // Piedras de la orilla y flores del prado.
 for(i=0;i<13;i++){var cx=247+i*13+hash(i,1,39)*7,rx=3+hash(i,2,39)*4,ry=2+hash(i,3,39)*1.6,cy=shore(cx)+1;if(Math.abs(cx-325)<16)continue;for(y=Math.round(cy-ry);y<=cy+ry*.6;y++)for(x=Math.round(cx-rx);x<=cx+rx;x++){var u=(x-cx)/rx,v=(y-cy)/ry;if(u*u+v*v<1.05)b.set(x,y,ton(STONE.slice(1),.55-v*.4-u*.15,x,y,.3))}}
 for(i=0;i<26;i++){x=248+hash(i,4,39)*156;y=206+hash(i,5,39)*28;b.set(x,y,hex(i%3?'fff2e0':'f8a050'))}
 var L=[];for(i=0;i<46;i++){var a=hash(i,1,33);x=250+a*154;y=176-Math.abs(a-.5)*-26-hash(i,2,33)*24;L.push([x,y,5+hash(i,3,33)*6,i%7])}
 bloom(b,L,pal('c04c90 da6ea8 ea90be f4b0d0 fad0e2'),34,6,null,null);
 // Arco rojo a lo lejos.
 var T=pal('7a3a48 a04c54 b8605e cc7c70');function red(x,y,w,h){for(var j=0;j<h;j++)for(var i=0;i<w;i++)b.set(x+i,y+j,T[j==0?3:i>w*.6||j==h-1?1:2])}
 red(310,171,3,31);red(339,171,3,31);red(306,176,40,3);red(303,167,46,4);b.rect(301,166,3,2,T[2]);b.rect(348,166,3,2,T[2]);b.rect(303,170,46,1,T[0]);red(324,171,4,5)});

function tree(b,R){function X(x){return R?W-1-x:x}
 var K=pal('2a1824 442c30 66443e 8a6250 ae8868');
 function limb(P,s){for(var i=0;i+1<P.length;i++){var a=P[i],c=P[i+1],n=Math.ceil(Math.hypot(c[0]-a[0],c[1]-a[1]))*2;for(var k=0;k<=n;k++){var x=a[0]+(c[0]-a[0])*k/n,y=a[1]+(c[1]-a[1])*k/n,r=a[2]+(c[2]-a[2])*k/n;for(var u=-r;u<=r;u+=.7){var q=u/r;b.set(X(Math.round(x+u)),Math.round(y),ton(K,.55+(R?q:-q)*.32+(noise((x+u)/1.8+y/16,y/7,s)-.5)*.8,Math.round(x+u),Math.round(y),.3))}}}}
 // El derecho se tuerce distinto y tiene una rama a media altura.
 if(R){limb([[44,332,20],[44,322,12.5],[46,306,9.5],[47,284,8.8],[43,262,9],[42,242,8],[46,222,8]],41);limb([[43,270,5],[33,258,4.4],[24,252,3.6],[14,243,2.8],[6,238,2]],46);limb([[24,252,2.4],[17,254,1.8],[9,256,1.2]],47)}
 else limb([[44,332,21],[43,322,13],[41,306,9.5],[39,284,8.5],[42,262,8.5],[47,240,8],[46,222,8]],41);
 limb([[46,226,7],[36,206,5.5],[22,188,4],[8,172,3]],42);limb([[47,226,7],[58,208,5],[72,190,3.6],[88,172,2.4]],43);limb([[46,224,5],[48,196,4],[52,168,3]],44);limb([[30,332,8],[24,330,5],[14,333,2]],45);
 outline(b,INK)}
function crown(b,R){function X(x){return R?W-1-x:x}
 // Copa por pisos: cada nube de flores tiene su sombra debajo.
 var G=[[14,166,26,15],[92,170,30,13],[50,176,24,11],[24,136,34,19],[80,140,36,18],[4,150,22,16],[50,112,38,19],[106,154,18,10],[20,104,24,14]];
 if(R)G=[[8,256,9,4],[8,236,17,8],[20,242,10,5],[16,170,28,13],[86,176,26,11],[52,180,22,9],[18,140,32,17],[78,148,34,17],[2,154,20,16],[40,116,34,18],[104,162,18,9],[66,126,26,14],[14,112,22,13]];
 G.forEach(function(g,k){var L=[],n=g[2]<20&&g[3]<9?12:26;for(var i=0;i<n;i++){var a=hash(i,k,51+R)*6.283,q=Math.sqrt(hash(i,k,52+R));L.push([X(g[0]+Math.cos(a)*q*g[2]),g[1]+Math.sin(a)*q*g[3],(n<20?3:4.5)+hash(i,k,53+R)*(n<20?3:5.5),i%5,[X(g[0]),g[1],Math.max(g[2],g[3])*1.05]])}
  bloom(b,L,PINK,54+k*7,7,hex('a02c6c'),function(x,y){return -clamp((y-g[1])/g[3],-.7,1)*.22-.03})});
 for(var i=0;i<60;i++){var a=hash(i,1,55+R)*6.283,x=54+Math.cos(a)*(64+hash(i,2,55)*10),y=140+Math.sin(a)*(48+hash(i,3,55)*9);b.rect(Math.round(X(x)),Math.round(y),1+(i&1),1,PINK[3+i%3])}}
draw('troncos',function(b){tree(b,0);tree(b,1)});
draw('copas',function(b){crown(b,0);crown(b,1)});

// Sombra bajo el puente, con reja de bambú al fondo.
draw('sombra',function(b){[[84,244],[408,566]].forEach(function(r,k){for(var y=226;y<332;y++)for(var x=r[0];x<r[1];x++){var n=fbm(x/9,y/8,61+k,4),t=.24+(n-.5)*.7+clamp((y-250)/82,0,1)*.12;b.set(x,y,ton(pal('1c2a48 243854 2c4860 38606c 487874'),t,x,y,.45))}
  for(x=r[0]+2;x<r[1];x+=7){var h=284+Math.floor(hash(x,1,62)*5);for(y=h;y<332;y++)for(var i=0;i<4;i++)b.set(x+i,y,hex(y==h?'9cc890':(y+x)%17==0?'264a58':['7aac80','62947a','4a7a70','345c64'][i]))}
  [294,316].forEach(function(y){b.rect(r[0],y,r[1]-r[0],2,hex('86b688'));b.rect(r[0],y+2,r[1]-r[0],1,hex('264a58'))})})});

draw('salas',function(b){var E=pal('6e3c44 9a5c4a c48858 deac70 f0cc90 fbe6b6');[[164,251],[401,487]].forEach(function(r,k){
  for(var y=156;y<215;y++)for(var x=r[0];x<r[1];x++){var q=(x-r[0])%21,v=(y-168)%15,cx=(r[0]+r[1])/2,d=Math.hypot((x-cx)/52,(y-186)/34),t=.98-d*.58+(fbm(x/9,y/9,71,3)-.5)*.16,c=ton(E,t,x,y,.55);
   if(q==0||y>168&&v==0)c=E[2];if(q==0&&hash(x,y>>2,3)>.6)c=E[1];if(y<167)c=ton(WOOD,.34-(y-156)/40+(noise(x/12,y,72)-.5)*.3,x,y,.3);if(y==167)c=WOOD[0];if(y>206)c=ton(WOOD,.42+(noise(x/12,y,73)-.5)*.4,x,y,.3);if(y==206)c=WOOD[4];b.set(x,y,c)}
  // Armero con lanzas.
  var X=k?r[0]+32:r[1]-46;b.rect(X-3,196,34,2,WOOD[1]);b.rect(X-3,184,34,2,WOOD[1]);b.rect(X-3,182,2,25,WOOD[1]);b.rect(X+29,182,2,25,WOOD[1]);
  [2,9,16,23].forEach(function(o,i){var h=172+(i%2)*3;b.rect(X+o,h,2,34-(i%2)*3,WOOD[2]);b.set(X+o,h-1,STONE[4]);b.rect(X+o,h-3,1,2,STONE[4]);b.rect(X+o-1,h+2,4,1,hex('7a3c40'))})})});

draw('estructura',function(b){
 // Piso alto: columnas del fondo y del frente.
 [[241,5],[287,4],[348,4],[393,5]].forEach(function(p,i){post(b,p[0],74,p[1],57,80+i,-.22)});
 [[222,9],[280,10],[350,10],[409,9]].forEach(function(p,i){post(b,p[0],64,p[1],67,84+i)});
 beam(b,216,64,208,7,88);beam(b,231,78,178,3,89,-.15);
 [222,280,350,409].forEach(function(x){beam(b,x-5,71,19,3,90);beam(b,x-2,74,13,2,91,-.1)});
 beam(b,303,72,34,12,92,-.12);b.rect(305,74,30,8,WOOD[1]);[[0,-2],[2,-1],[1,2],[-1,2],[-2,-1]].forEach(function(p){b.rect(320+p[0]-(p[0]<0?1:0),77+p[1],2,2,hex('ecb256'))});b.rect(320,77,1,1,hex('fcd880'));b.rect(309,78,5,1,hex('b0642e'));b.rect(327,78,5,1,hex('b0642e'));
 // Piso bajo.
 [[156,9],[486,9]].forEach(function(p,i){post(b,p[0],156,p[1],59,94+i)});[[250,22],[380,22]].forEach(function(p,i){post(b,p[0],144,p[1],71,96+i);b.rect(p[0]+10,146,1,69,WOOD[0]);b.rect(p[0]+11,146,1,69,WOOD[4])});
 beam(b,272,145,108,7,98,-.05);brace(b,272,168,289,152);brace(b,379,168,362,152);
 // Pilares del puente.
 [[84,9],[236,9],[408,9],[560,9]].forEach(function(p,i){post(b,p[0],228,p[1],104,100+i);b.rect(p[0]-2,327,p[1]+4,5,STONE[2]);b.rect(p[0]-2,327,p[1]+4,1,STONE[4])});
 brace(b,93,250,112,231);brace(b,235,250,216,231);brace(b,417,250,436,231);brace(b,559,250,540,231);brace(b,245,250,264,231);brace(b,407,250,388,231);
 outline(b,INK)});

// Tejado: hileras de tejas que bajan desde la cumbrera. f(x,v): columna; v va de 0 (arriba) a 1 (alero).
function roof(b,y0,y1,L,R,lift,step,s){for(var y=y0;y<=y1+1;y++)for(var x=0;x<W;x++){var c=(L[0]+R[0])/2;var up=lift*Math.pow(Math.abs(x-c)/Math.max(c-L[1],R[1]-c),5),yy=y+up*clamp((y-y0)/(y1-y0),0,1),v=(yy-y0)/(y1-y0);if(v<0||v>1)continue;var k=Math.pow(v,1.25),l=L[0]+(L[1]-L[0])*k,r=R[0]+(R[1]-R[0])*k;if(x<l||x>r)continue;
  var n=Math.round((R[0]-L[0])/step),u=(x-l)/(r-l)*n,f=u-Math.floor(u),row=(yy-y0)%6,t=.62-Math.abs(f-.35)*.95+(hash(Math.floor(u),Math.floor((yy-y0)/6),s)-.5)*.16-v*.1;if(f>.84)t=.04;if(row<1)t-=.22;if(v>.9)t=f>.8?.02:.72-Math.abs(f-.35)*.7;b.set(x,y,ton(TILE,t,x,y,.25))}}
draw('tejados',function(b){
 // Alero inferior del tejado grande, cuerpo y cumbrera.
 roof(b,45,66,[222,178],[424,468],9,7,111);
 roof(b,24,50,[243,224],[403,422],2,7,112);b.rect(222,46,203,3,TILE[1]);b.rect(222,46,203,1,TILE[4]);
 beam(b,240,19,166,6,113,-9);for(var x=240;x<406;x++)for(var y=19;y<25;y++)b.set(x,y,TILE[y==19?5:y<21?3:y==24?0:(x%8==0?1:2)]);
 [[236,1],[405,-1]].forEach(function(p){b.rect(p[0],15,5,10,TILE[2]);b.rect(p[0],15,5,1,TILE[5]);b.rect(p[1]>0?p[0]-2:p[0]+4,13,3,4,TILE[3])});
 // Limas a los lados.
 [[244,24,226,49],[402,24,420,49],[222,48,181,58],[424,48,465,58]].forEach(function(l){b.line(l[0],l[1],l[2],l[3],4,TILE[1]);b.line(l[0],l[1]-1,l[2],l[3]-1,2,TILE[4])});
 // Tejados bajos: la cumbrera es el piso.
 [[127,258,1],[394,523,-1]].forEach(function(r,k){for(var x=r[0];x<r[1];x++){var o=r[2]>0?x-r[0]:r[1]-1-x,h=15-Math.max(0,1-o/26)*8;for(var y=0;y<h;y++){var f=((o+y*(o<30?.5:.12))%7)/7,t=.6-Math.abs(f-.35)*.95-(y%6==5?.2:0)+(hash(Math.floor(o/7),y/6|0,114)-.5)*.16;if(f>.84)t=.04;if(y>h-3)t=f>.8?.02:.74-Math.abs(f-.35)*.7;b.set(x,145+y,ton(TILE,t,x,y,.25))}}});
 outline(b,INK)});

draw('barandas',function(b){beam(b,155,131,342,13,121);for(var x=162;x<490;x+=23.9){b.rect(x,138,7,6,WOOD[4]);b.rect(x+1,139,5,4,WOOD[2])}
 function rail(x0,x1,y,n){beam(b,x0,y,x1-x0,3,122);beam(b,x0,y+9,x1-x0,2,123,-.1);for(var i=0;i<=n;i++){var x=Math.round(x0+(x1-x0-4)*i/n);post(b,x,y-3,4,24,124+i);b.rect(x-1,y-4,6,2,WOOD[5]);b.rect(x,y-6,4,2,WOOD[3])}for(var q=x0+7;q<x1-4;q+=8)if(!b.has(q,y+5))b.rect(q,y+3,1,6,WOOD[2])}
 rail(157,284,110,3);rail(356,495,110,3);
 // Puente.
 beam(b,70,215,512,13,125,-.02);for(x=74;x<582;x+=11){b.rect(x,221,1,4,WOOD[1])}b.rect(70,225,512,3,WOOD[1]);
 rail(72,157,194,3);rail(496,581,194,3);
 outline(b,INK)});

// Postes de entrenamiento.
draw('postes',function(b){post(b,190,260,9,72,131);post(b,214,260,9,72,132);beam(b,185,254,43,8,133);post(b,434,254,16,78,134);
 beam(b,446,274,16,4,135);beam(b,424,284,14,4,136);[[190,9],[214,9],[434,16]].forEach(function(p){b.rect(p[0],292,p[1],1,WOOD[0]);b.rect(p[0],293,p[1],4,hex('b8a07c'));b.rect(p[0],295,p[1],1,hex('8a7060'));b.rect(p[0],297,p[1],1,WOOD[0])});
 outline(b,INK)});

draw('faroles',function(b){function paper(cx,cy,w,h,top){var C=pal('a8402c e07838 f8ac48 ffd878 fff4b8');b.line(cx,top||cy-h-5,cx,cy-h,1,INK);for(var y=-h;y<=h;y++){var hw=w*Math.pow(1-Math.pow(Math.abs(y)/(h+1),3),.5);for(var x=Math.round(-hw);x<=hw;x++){var t=.95-Math.pow(Math.abs(x)/w,2)*.45-Math.pow(Math.abs(y)/h,2)*.25;if((y+h)%4==3)t-=.22;b.set(cx+x,cy+y,ton(C,t,x+40,y+40,.3))}}b.rect(cx-w+2,cy-h-1,w*2-3,2,WOOD[1]);b.rect(cx-w+2,cy+h,w*2-3,2,WOOD[1]);b.rect(cx,cy+h+2,1,3,hex('98484c'))}
 [[145,166],[246,166],[404,166],[505,166]].forEach(function(p){paper(p[0],p[1]+3,5,7)});paper(457,84,5,8,60);paper(212,90,3,5,64);paper(434,90,3,5,64);paper(189,84,5,8,60);
 // Faroles de piedra.
 [64,576].forEach(function(cx,k){function s(y,h,w,w2){for(var j=0;j<h;j++){var hw=w+(w2-w)*j/(h-1||1);for(var x=Math.round(-hw);x<=hw;x++)b.set(cx+x,y+j,ton(STONE,.62-x/hw*.3+(j==0?.2:0)-(j==h-1?.3:0)+(hash((cx+x)>>1,y+j,141)-.5)*.3,x+20,y+j,.3))}}
  s(280,3,1,2);s(283,7,3,12);s(290,10,6,6);b.rect(cx-3,292,7,6,hex('ffc860'));b.rect(cx-1,292,1,6,STONE[1]);b.rect(cx-2,293,1,3,hex('fff0b0'));s(300,4,9,8);s(304,17,4,5);s(321,5,8,9);s(326,6,11,11)});
 outline(b,INK)});

draw('suelo',function(b){var D=pal('382c40 50404e 6a5660 867074 a68e88');for(var y=332;y<360;y++)for(var x=0;x<W;x++){var n=fbm(x/9,y/5,151,4),t=.6-(y-332)/28*.4+(n-.5)*.7;b.set(x,y,ton(D,t,x,y,.4))}
 // Piedras enterradas.
 for(var i=0;i<34;i++){var cx=i*19.5+hash(i,1,152)*10,cy=345+hash(i,2,152)*10,rx=5+hash(i,3,152)*7,ry=2.5+hash(i,4,152)*2.5;for(y=Math.floor(cy-ry-1);y<=cy+ry+1;y++)for(x=Math.floor(cx-rx-1);x<=cx+rx+1;x++){var u=(x-cx)/rx,v=(y-cy)/ry,e=u*u*Math.abs(u)+v*v*Math.abs(v);e=Math.pow(Math.abs(u),2.4)+Math.pow(Math.abs(v),2.4);if(e<1)b.set(x,y,ton(STONE.slice(0,5),.5-v*.32-u*.12+(noise(x/3,y/2,i)-.5)*.4,x,y,.35));else if(e<1.35)b.set(x,y,D[0])}}});

draw('rama',function(b){var K=pal('2a1824 4e3434 78524a a47c62');function limb(P){for(var i=0;i+1<P.length;i++){var a=P[i],c=P[i+1],n=Math.ceil(Math.hypot(c[0]-a[0],c[1]-a[1]))*2;for(var k=0;k<=n;k++){var x=a[0]+(c[0]-a[0])*k/n,y=a[1]+(c[1]-a[1])*k/n,r=a[2]+(c[2]-a[2])*k/n;for(var v=-r;v<=r;v+=.7)b.set(Math.round(x),Math.round(y+v),K[clamp(Math.floor(2.4-v/r*1.3+(noise(x/3,v,161)-.5)),0,3)])}}}
 limb([[524,-3,4],[496,4,3.2],[470,7,2.7],[446,14,2.2],[424,16,1.6],[402,25,1],[388,28,.6]]);limb([[446,14,1.8],[434,28,1.3],[418,36,.9],[412,46,.5]]);limb([[486,5,1.8],[478,18,1.2],[466,26,.7]]);limb([[424,16,1],[412,10,.6],[402,9,.5]]);
 outline(b,INK);
 var F=[];[[388,28],[402,25],[402,8],[412,11],[412,46],[419,36],[430,31],[434,19],[446,12],[458,15],[466,26],[474,22],[480,10],[494,8],[506,3],[424,17]].forEach(function(p,i){for(var j=0;j<4;j++)F.push([p[0]+(hash(i,j,162)-.5)*11,p[1]+(hash(i,j,163)-.5)*8,2.4+hash(i,j,164)*2.2,j])});
 bloom(b,F,PINK,165,3.4,hex('9a2868'),null)});

// Contorno verde de cada superficie que se pisa: [x0,x1,y].
draw('contorno',function(b){var G=pal('c4ff6e 54dc48 1e8c46 0e3e2c');[[70,582,215],[127,257,145],[394,523,145],[155,497,131],[185,228,254],[434,450,254],[0,640,332]].forEach(function(p,n){for(var x=p[0];x<p[1];x++){var h=1+Math.floor(hash(x>>2,n,6)*2.4),e=p[0]>0&&(x==p[0]||x==p[1]-1);if(n==4||n==5||n==1||n==2)h=1;b.set(x,p[2],G[0]);b.set(x,p[2]+1,G[1]);for(var y=2;y<2+h;y++)b.set(x,p[2]+y,G[2]);b.set(x,p[2]+2+h,G[3]);if(e)for(y=1;y<5;y++)b.set(x,p[2]+y,G[1])}})});
spr.saveAs(OUT,true);
