// Escenario de la granja, dibujado entero con formas propias. Unidades: pixeles del arte (640x360).
var D4=[0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5];
function ton(p,t,x,y,d){var k=clamp(t,0,.999)*p.length+((D4[(y&3)*4+(x&3)]+.5)/16-.5)*d;return p[clamp(Math.floor(k),0,p.length-1)]}
function mask(P){var m=new Uint8Array(W*H);poly({set:function(){}},P,function(x,y){if(x>=0&&y>=0&&x<W&&y<H)m[y*W+x]=1;return null});return m}
function at(m,x,y){return y<0||(x>=0&&x<W&&y<H&&m[y*W+x])}
function each(m,f){for(var i=0;i<m.length;i++)if(m[i])f(i%W,i/W|0)}
// Altura de un perfil de puntos [x,y].
function prof(P,x){for(var i=0;i+1<P.length;i++)if(x>=P[i][0]&&x<P[i+1][0])return P[i][1]+(P[i+1][1]-P[i][1])*(x-P[i][0])/(P[i+1][0]-P[i][0]);return 999}
var WOOD=pal('38202e 5e3a40 8a5848 b47c56 d8a66c f4d298'),INK=hex('2c1830'),RED=pal('5a2440 8a3450 b84c60 d86a70 ec8c88'),CREAM=pal('c89c94 e8c8b4 f8e6d2'),ROOF=pal('38284c 4c3864 644c80 806898 a08cb4');
var STONE=pal('3c3250 5c5072 7e7494 a298b2 c4bccc e2dce2'),WHEAT=pal('b87024 cc8a26 e2a434 f4be4c ffd068 ffe6a4'),GREEN=pal('2e5648 44744e 64945a 8cb468 b4d080');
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

var SKY=pal('6e9eea 7ea8ee 90b0f0 a2b6ee b2b8ea c2bae4 d2bcdc e2bed0 eec4c4 f6d0c0');
draw('cielo',function(b){for(var y=0;y<240;y++)for(var x=0;x<W;x++){var t=y/222*9.4,k=Math.floor(t),f=t-k;f=f<.25?0:f>.75?1:(f-.25)*2;var c=SKY[Math.min(9,k+(f>(D4[(y&3)*4+(x&3)]+.5)/16?1:0))];
  // Velos inclinados, tramados.
  var v=fbm((x+y*.9)/46,(y-x*.22)/9,201,3);if(v>.6&&(x+y)%2==0)c=hex(y<70?'b4bef0':'eeb8c0');b.set(x,y,c)}});

draw('nubes',function(b){
 // Cúmulos de tonos planos: sombra lila, cuerpo rosado y luz crema arriba a la izquierda.
 function cumulus(P,s){var L=[[],[],[]];P.forEach(function(p,k){for(var i=0;i<9;i++){var a=hash(i,k,s)*6.283,q=Math.sqrt(hash(i,k,s+1)),r=p[2]*(.38+hash(i,k,s+2)*.3),x=p[0]+Math.cos(a)*q*p[2]*.8,y=p[1]+Math.sin(a)*q*p[2]*.62;L[0].push([x+p[2]*.3,y+p[2]*.12,r*1.08]);L[1].push([x+p[2]*.08,y+p[2]*.06,r]);if(p[3]!==0)L[2].push([x-p[2]*.2,y-p[2]*.16,r*.66])}});
  [['a89cd8','b8a4dc'],['d8a8c0','eeb4b4'],['fce0d0','fff0e2']].forEach(function(C,k){var m=new Uint8Array(W*H);L[k].forEach(function(c){for(var y=Math.floor(c[1]-c[2]);y<=c[1]+c[2];y++)for(var x=Math.floor(c[0]-c[2]);x<=c[0]+c[2];x++){var u=x-c[0],v=y-c[1];if(x>=0&&y>=0&&x<W&&y<232&&u*u+v*v<c[2]*c[2])m[y*W+x]=1}});
   each(m,function(x,y){var u=Math.round(x+(noise(x/4,y/4,s+5)-.5)*7),v=Math.round(y+(noise(x/4,y/4,s+6)-.5)*7);if(u<0||v<0||u>=W||v>=H||!m[v*W+u])return;var n=fbm(x/11,y/9,s+7+k,3),low=clamp((y-170)/55,0,1);if(low>.1+bay(x,y)*.95)return;b.set(x,y,hex(C[n+(bay(x,y)-.5)*.14>.5?1:0]))})})}
 cumulus([[330,196,30],[362,176,28],[318,164,26],[344,140,26],[330,112,22],[352,92,20],[336,70,18],[350,52,13],[392,200,24,0],[300,206,20,0]],210);
 cumulus([[196,206,22],[222,190,20],[208,170,16],[176,212,18,0],[246,208,17,0]],230);
 cumulus([[596,196,26],[622,170,26],[600,146,20],[628,122,20],[616,100,13],[574,210,20,0]],250)});

draw('campo',function(b){var x,y,i;
 // Lomas y arboleda lejana.
 for(x=0;x<W;x++){var h=212+Math.sin(x/61)*4+Math.sin(x/23+2)*2;for(y=Math.round(h);y<240;y++)b.set(x,y,ton(pal('9088a8 a49ab0 bca8b4'),.3+(y-h)/28+(noise(x/6,y/3,260)-.5)*.6,x,y,.5));
  var g=221-Math.pow(noise(x/9,1,261),2)*9-noise(x/2.5,1,262)*3;for(y=Math.round(g);y<240;y++)b.set(x,y,ton(pal('5c6a68 74806c 949878'),.75-(y-g)/12+(noise(x/2,y/2,263)-.5)*.5,x,y,.4))}
 // Silo.
 for(y=160;y<228;y++)for(x=216;x<236;x++){var u=(x-226)/10,t=.66-u*.4-Math.abs(u)*.12;if(y<172){if(Math.abs(u)>Math.sqrt(Math.max(0,1-Math.pow((172-y)/12,2))))continue;b.set(x,y,ton(RED,t+.1,x,y,.3));continue}if((y-172)%9==0)t-=.3;b.set(x,y,ton(pal('6a5c84 8c80a4 b0a4bc d4c6cc'),t,x,y,.3))}b.rect(216,172,20,1,RED[0]);b.rect(225,156,2,4,RED[1]);
 // Trigal: lejos es liso, cerca se ven las espigas.
 for(y=226;y<332;y++)for(x=0;x<W;x++){var d=(y-226)/106,n=fbm(x/(18+d*14),y/(3+d*4),264,3),t=.86-d*.42+(n-.5)*.75;b.set(x,y,ton(WHEAT.slice(0,5),t,x,y,.45))}
 for(y=232;y<336;y+=2){d=(y-226)/106;for(i=0;i<150-d*60;i++){x=hash(i,y,265)*W;var l=1+d*7*(.5+hash(i,y,266)*.6),c=clamp(Math.floor(4.7-d*2.2+(hash(i,y,267)-.5)*3.4),0,5),a=(hash(i,y,268)-.3)*l*.5;for(var q=0;q<l;q++)b.set(Math.round(x+a*q/l),Math.round(y-q),WHEAT[q>l*.55?Math.min(5,c+1):c])}}
 // Cerca lejana.
 for(x=130;x<640;x+=17){b.rect(x,236,2,11,WOOD[1]);b.set(x,236,WOOD[3])}b.rect(130,239,510,1,WOOD[2]);b.rect(130,243,510,1,WOOD[1])});

// Roble detras del molino.
draw('arbol',function(b){var K=pal('38202e 5a3840 7c5448 a07858'),L=[];
 function limb(P){for(var i=0;i+1<P.length;i++){var a=P[i],c=P[i+1],n=Math.ceil(Math.hypot(c[0]-a[0],c[1]-a[1]))*2;for(var k=0;k<=n;k++){var x=a[0]+(c[0]-a[0])*k/n,y=a[1]+(c[1]-a[1])*k/n,r=a[2]+(c[2]-a[2])*k/n;for(var u=-r;u<=r;u+=.7)b.set(Math.round(x+u),Math.round(y),ton(K,.55-u/r*.32+(noise((x+u)/1.8,y/7,271)-.5)*.7,Math.round(x+u),Math.round(y),.3))}}}
 limb([[446,242,14],[447,226,9],[448,208,7.4],[447,199,7.6]]);
 // Las ramas nacen juntas y se abren en V, sin corte recto entre ellas.
 limb([[444,202,5],[440,191,4.8],[430,176,3.8],[414,160,2.4],[402,150,1.5]]);limb([[450.5,202,4.6],[455,190,4.4],[466,174,3.6],[482,159,2.2],[494,150,1.5]]);limb([[438,188,2.4],[443,174,1.9],[446,160,1.4]]);outline(b,INK);
 [[398,140,22,14],[500,138,24,15],[424,146,24,14],[474,146,26,14],[448,152,22,11],[410,116,26,17],[492,112,26,18],[450,116,30,18],[430,92,26,16],[474,88,26,16],[452,74,24,14]].forEach(function(g,k){L=[];for(var i=0;i<26;i++){var a=hash(i,k,272)*6.283,q=Math.sqrt(hash(i,k,273));L.push([g[0]+Math.cos(a)*q*g[2],g[1]+Math.sin(a)*q*g[3],4.5+hash(i,k,274)*5,i%5,[g[0],g[1],Math.max(g[2],g[3])*1.05]])}bloom(b,L,GREEN,275+k*7,6,hex('24463e'),function(x,y){return -clamp((y-g[1])/g[3],-.7,1)*.2})})});

// Tablas verticales del granero.
function boards(b,m,s){each(m,function(x,y){var q=x%8,i=x>>3,t=.56+(hash(i,1,s)-.5)*.28+(noise(x/1.4,y/16,s+1)-.5)*.35;if(q==0)t=.04;else if(q==1)t+=.14;b.set(x,y,ton(RED,t,x,y,.3))})}
function trim(b,P,w){for(var i=0;i+1<P.length;i++){b.line(P[i][0],P[i][1],P[i+1][0],P[i+1][1],w+2,INK);}for(i=0;i+1<P.length;i++){b.line(P[i][0],P[i][1],P[i+1][0],P[i+1][1],w,CREAM[1]);b.line(P[i][0],P[i][1]-1,P[i+1][0],P[i+1][1]-1,1,CREAM[2])}}
draw('granero',function(b){var x,y,G=[[-30,104],[-14,58],[56,26],[116,58],[134,104]];
 // Tejado visto de canto y fachada.
 var R=mask([[-40,112],[-20,52],[56,17],[122,52],[143,112],[134,112],[116,60],[56,30],[-14,60],[-30,112]]);each(R,function(x,y){b.set(x,y,ton(ROOF,.6+(noise(x/3,y/2,281)-.5)*.5-((x+y)%9==0?.35:0)+(at(R,x,y-2)?0:.3),x,y,.3))});outline(b,INK);
 boards(b,mask([[-1,54],[56,30],[116,60],[128,96],[128,332],[-1,332]]),282);
 trim(b,[[-14,63],[56,33],[115,62],[129,102]],3);
 // Pajar con paja.
 function hatch(X,Y,w,h){b.rect(X-4,Y-4,w+8,h+8,INK);b.rect(X-3,Y-3,w+6,h+6,CREAM[1]);b.rect(X-3,Y-3,w+6,1,CREAM[2]);b.rect(X,Y,w,h,hex('3a1c34'));for(var i=0;i<w;i++){var e=h*.45+Math.sin(i/w*3.14)*h*.2+noise(i/3,X,283)*3;for(var j=0;j<e;j++)b.set(X+i,Y+h-1-j,ton(pal('9c6c44 c49458 e4bc7c f8dca8'),.3+j/e*.5+(noise((X+i)/3,(Y+j),284)-.5)*.7,X+i,j,.3))}}
 hatch(44,60,24,32);
 b.rect(0,118,128,5,INK);b.rect(0,119,128,3,CREAM[1]);b.rect(0,119,128,1,CREAM[2]);
 // Ventana y puerta del piso medio.
 hatch(24,150,22,24);b.rect(34,150,2,12,CREAM[1]);
 b.rect(76,158,34,58,INK);b.rect(77,159,32,56,CREAM[1]);for(y=162;y<214;y++)for(x=80;x<106;x++)b.set(x,y,ton(pal('3a1c34 5a2c3c 8a4c44 c48054 f0b878'),.8-Math.hypot((x-93)/18,(y-180)/30)*.7,x,y,.6));
 // Portón de abajo.
 b.rect(24,244,80,88,INK);b.rect(25,245,78,87,CREAM[1]);b.rect(25,245,78,1,CREAM[2]);for(y=250;y<332;y++)for(x=30;x<98;x++)b.set(x,y,ton(pal('341a34 502840 80444a bc7852 ecb070'),.86-Math.hypot((x-64)/36,(y-276)/52)*.8,x,y,.6));
 for(x=36;x<92;x++){var e=14+Math.sin((x-36)/56*3.14)*9+noise(x/4,1,285)*5;for(y=0;y<e;y++)b.set(x,331-y,ton(pal('7c5040 a87a50 d0a468 ecca90'),.2+y/e*.6+(noise(x/3,y,286)-.5)*.7,x,y,.3))}
 [[6,-1],[98,1]].forEach(function(p){var X=p[0];b.rect(X-1,249,26,83,INK);for(var j=0;j<81;j++)for(var i=0;i<24;i++){var ed=i<3||i>20||j<3||j>77||Math.abs(j-40)<2||Math.abs((j<40?j/40*24:(80-j)/40*24)-(p[1]>0?i:23-i))<1.8;b.set(X+i,250+j,ed?CREAM[i==0||j==0?2:1]:ton(RED,.5+((i%6)?0:-.4)+(noise(i,j/9,287)-.5)*.3,X+i,j,.3))}});
 // Veleta.
 b.rect(56,10,1,10,INK);b.rect(48,13,17,1,INK);['..#.......#','.###.....##','####....###','.###...####','..########.','..#######..','...#####...'].forEach(function(l,y){for(var x=0;x<l.length;x++)if(l[x]=='#')b.set(51+x,4+y,y==0&&x<4||y==1&&x==1?RED[4]:RED[y<3?3:2])})});

function truss(b,x0,x1,y0,y1,n){var w=(x1-x0)/n;for(var i=0;i<n;i++){var a=x0+i*w,c=a+w;b.line(a,y0,c,y1,2,WOOD[1]);b.line(c,y0,a,y1,2,WOOD[2])}}
draw('torre',function(b){
 // Torre del molino: arriba se angosta hasta el eje.
 b.line(490,119,500,56,4,WOOD[2]);b.line(518,119,508,56,4,WOOD[1]);truss(b,494,514,70,92,1);truss(b,491,517,94,118,1);beam(b,494,91,21,3,301);
 // Cola del molino.
 b.rect(508,51,34,3,WOOD[1]);[[540,44],[544,42],[548,40]].forEach(function(p,i){b.rect(p[0],p[1],5,20-i*-2,ROOF[i+1])});
 // Patas entre el piso alto y el quiosco.
 post(b,494,124,8,46,302,-.1);post(b,548,124,8,46,303,-.1);truss(b,502,548,128,166,2);
 post(b,410,124,8,208,304);brace(b,418,146,436,127);
 // Quiosco sobre la base de piedra.
 post(b,496,178,7,57,305);post(b,547,178,7,57,306);[[503,220],[503,210]].forEach(function(p){b.rect(p[0],p[1],44,3,WOOD[3]);b.rect(p[0],p[1]+2,44,1,WOOD[1])});for(var x=510;x<546;x+=9)b.rect(x,212,3,22,WOOD[2]);
 brace(b,503,190,514,180);brace(b,546,190,535,180);
 outline(b,INK);
 // Base de piedra.
 for(var y=242;y<332;y++)for(x=470;x<572;x++){var j=Math.floor((y-242)/10),q=(x+j*9+Math.floor(hash(j,1,307)*8)),i=Math.floor(q/17),u=q%17,v=(y-242)%10,t=.56+(hash(i,j,308)-.5)*.42+(noise(x/2,y/2,309)-.5)*.3-v*.03;if(u==0||v==0)t=.02;else if(u==1||v==1)t+=.16;b.set(x,y,ton(STONE.slice(0,5),t,x,y,.3))}
 // Gallinero en la base.
 b.rect(520,290,34,42,INK);b.rect(521,291,32,41,WOOD[3]);b.rect(524,295,26,37,hex('3a1c34'));for(x=524;x<550;x+=5)b.rect(x,295,1,37,WOOD[2]);b.rect(516,284,42,7,INK);for(y=285;y<290;y++)for(x=517;x<557;x++)b.set(x,y,ton(RED,.7-(y-285)*.08-((x%7)==0?.4:0),x,y,.2));
 b.rect(469,242,1,90,INK);b.rect(572,242,1,90,INK)});

function plankRoof(b,x0,x1,y,h,fl,s){for(var j=0;j<h;j++){var e=j/h*fl;for(var x=Math.round(x0-e);x<x1+e;x++){var u=(x-x0+e)/(x1-x0+2*e)*(x1-x0)/8,f=u-Math.floor(u),t=.6+(hash(Math.floor(u),1,s)-.5)*.4+(noise(x/1.5,j/8,s)-.5)*.3-j/h*.12;if(f<.12)t=.05;if(j>h-3)t=.85-(f<.12?.6:0);b.set(x,y+j,ton(RED,t,x,y+j,.3))}}}
draw('estructura',function(b){
 // Puente alto con baranda en cruz.
 for(var i=0;i<=6;i++)post(b,239+i*26,84,5,28,320+i);beam(b,238,86,164,3,327);beam(b,238,104,164,3,328,-.1);for(i=0;i<6;i++){b.line(245+i*26,90,263+i*26,103,2,WOOD[2]);b.line(263+i*26,90,245+i*26,103,2,WOOD[3])}
 beam(b,236,110,170,10,329);for(i=242;i<404;i+=20)b.rect(i,116,5,6,WOOD[1]);
 beam(b,110,119,126,10,330);beam(b,406,119,154,10,331);
 brace(b,196,150,218,130);brace(b,186,150,168,130);
 // Postes del granero y piso medio.
 post(b,187,129,9,85,332);post(b,187,224,9,108,333);beam(b,62,214,138,10,334);brace(b,186,248,166,226);
 beam(b,134,190,54,3,335);beam(b,134,201,54,2,336,-.1);[134,152,170].forEach(function(x){post(b,x,188,4,26,337)});
 // Estructura central.
 [[262,8],[372,8]].forEach(function(p,i){post(b,p[0],174,p[1],158,340+i)});
 beam(b,229,222,183,11,342);for(i=236;i<410;i+=13)b.rect(i,226,1,5,WOOD[1]);brace(b,261,256,240,234);brace(b,381,256,402,234);brace(b,271,256,290,234);brace(b,371,256,352,234);
 brace(b,271,196,286,181);brace(b,371,196,356,181);
 plankRoof(b,258,382,156,22,8,343);
 // Tejado del quiosco y piso de la base.
 plankRoof(b,490,560,168,16,12,344);
 beam(b,441,234,139,10,345);brace(b,468,262,450,245);
 outline(b,INK);
 // Letrero con una espiga.
 b.rect(304,234,1,7,INK);b.rect(336,234,1,7,INK);b.rect(298,241,45,16,INK);beam(b,299,242,43,14,346);for(i=0;i<4;i++){b.rect(317,243+i*3,2,2,CREAM[1]);b.rect(322,243+i*3,2,2,CREAM[1]);b.rect(318,244+i*3,1,2,CREAM[2]);b.rect(322,244+i*3,1,2,CREAM[2])}b.rect(320,242,1,13,CREAM[2])});

draw('objetos',function(b){var x,y,i;
 // Carreta con heno.
 var HY=pal('9c6c44 c49458 e4bc7c f8dca8');for(x=157;x<207;x++)for(y=289;y<300;y++)b.set(x,y,ton(HY,.6-(y-289)*.03+(noise(x/3,y/1.2,350)-.5)*.8,x,y,.3));
 beam(b,155,298,54,13,351);b.rect(155,304,54,1,WOOD[0]);[160,180,200].forEach(function(x){post(b,x,296,4,16,352)});b.line(208,308,226,324,3,WOOD[2]);post(b,200,312,4,20,353);
 for(y=300;y<332;y++)for(x=156;x<190;x++){var d=Math.hypot(x-172.5,y-316);if(d<15.5&&d>11.5)b.set(x,y,ton(WOOD,.6-(x-172)/40-(y-316)/50,x,y,.3));else if(d<3.5)b.set(x,y,WOOD[4]);else if(d<=11.5){var a=Math.atan2(y-316,x-172.5)/Math.PI*4;if(Math.abs(a-Math.round(a))*d<1.1)b.set(x,y,WOOD[3])}}
 // Cajas apiladas.
 function crate(X,Y,w,h){for(var j=0;j<h;j++)for(var i=0;i<w;i++){var e=i<4||i>=w-4||j<4||j>=h-4||Math.abs(i/w-j/h)*w<2.6,t=(e?.72:.42)+(noise(i/9,j/1.3,X)-.5)*.35-i/w*.12;if(!e&&j%6==0)t=.1;if(i==4||j==4||i==w-5||j==h-5)t=.12;b.set(X+i,Y+j,ton(WOOD,t,X+i,Y+j,.25))}}
 crate(223,302,35,30);crate(225,273,31,29);
 // Pozo.
 post(b,430,274,5,40,360);post(b,459,274,5,40,361);beam(b,435,287,24,3,362);b.rect(446,290,1,14,WOOD[1]);b.rect(443,303,7,6,STONE[2]);b.rect(443,303,7,1,STONE[4]);
 plankRoof(b,424,470,260,14,4,363);for(y=310;y<332;y++)for(x=425;x<469;x++){var j=Math.floor((y-310)/7),q=x+j*6,t=.62+(hash(Math.floor(q/11),j,364)-.5)*.4-(x-425)/44*.25;if(q%11==0||(y-310)%7==0&&y>310)t=.03;if(y<313)t=.9;b.set(x,y,ton(STONE,t,x,y,.3))}
 // Valla de la derecha.
 for(i=0;i<5;i++){x=584+i*13;post(b,x,292,6,40,370+i);b.set(x+2,291,WOOD[5]);b.set(x+3,291,WOOD[4])}beam(b,580,300,60,4,376);beam(b,580,316,60,4,377);
 outline(b,INK);
 // Faroles.
 [[152,243,18],[119,170,8],[395,248,15]].forEach(function(p){b.rect(p[0],p[1]-p[2],1,p[2]-5,INK);b.rect(p[0]-3,p[1]-6,7,2,INK);b.rect(p[0]-4,p[1]-4,9,10,INK);b.rect(p[0]-3,p[1]-3,7,8,hex('fcd48c'));b.rect(p[0]-1,p[1]-2,3,6,hex('fff4d0'));b.rect(p[0]-3,p[1]+6,7,1,INK)})});

draw('suelo',function(b){var D=pal('46283a 643c46 865650 a87660 c49878');for(var y=332;y<360;y++)for(var x=0;x<W;x++){var n=fbm(x/9,y/5,381,4),t=.66-(y-332)/28*.42+(n-.5)*.7;b.set(x,y,ton(D,t,x,y,.4))}
 for(var i=0;i<46;i++){var cx=hash(i,1,382)*W,cy=344+hash(i,2,382)*13,r=1.5+hash(i,3,382)*2.2;for(y=Math.floor(cy-r);y<=cy+r;y++)for(x=Math.floor(cx-r*1.5);x<=cx+r*1.5;x++)if(Math.pow((x-cx)/r/1.5,2)+Math.pow((y-cy)/r,2)<1)b.set(x,y,y<cy-r*.2?STONE[3]:STONE[1])}
 // Zanahorias y nabos enterrados.
 [[124,0],[212,1],[262,0],[300,0],[352,1],[392,0],[486,1],[520,0]].forEach(function(p){var X=p[0],C=p[1]?pal('9a4a78 d888a8 f4dce4'):pal('a84c30 d87c50 f0a870'),h=p[1]?9:14;for(var j=0;j<h;j++){var w=p[1]?4.6*Math.sqrt(Math.max(0,1-Math.pow((j-3.5)/5.5,2))):3.4*(1-j/h)+.4;for(var u=-Math.round(w);u<=w;u++)b.set(X+u,339+j,p[1]?C[j<3?1:u<1?2:1]:C[u<0?2:u>w-1.5?0:j%4==3?0:1])}if(p[1])b.rect(X,348,1,4,C[1]);b.rect(X,335,1,4,GREEN[2]);b.rect(X-2,336,1,2,GREEN[3]);b.rect(X+2,336,1,2,GREEN[1])})});

// Contorno verde de cada superficie que se pisa: [x0,x1,y,delgado].
draw('contorno',function(b){var G=pal('c4ff6e 54dc48 1e8c46 0e3e2c');[[155,208,289,1],[224,257,273,1],[424,470,260,1],[62,200,214],[229,412,222],[441,580,234],[258,382,156,1],[490,560,168,1],[110,236,119],[236,406,110],[406,560,119],[0,640,332]].forEach(function(p,n){for(var x=p[0];x<p[1];x++){var h=p[3]?1:1+Math.floor(hash(x>>2,n,6)*2.4),e=p[0]>0&&(x==p[0]||x==p[1]-1);b.set(x,p[2],G[0]);b.set(x,p[2]+1,G[1]);for(var y=2;y<2+h;y++)b.set(x,p[2]+y,G[2]);b.set(x,p[2]+2+h,G[3]);if(e)for(y=1;y<5;y++)b.set(x,p[2]+y,G[1])}})});
spr.saveAs(OUT,true);
