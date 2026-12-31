// Combos fijos y golpes en el aire del Cerdo. Van después de los cuadros de pig_frames.js.
// Un puño o un pie fuera del lienzo no se dibuja: así va el puño que sale volando.
var AWAY=[-60,30];
// Gira una pose entera alrededor de "c" (en el dibujo de 64x64) y deja ese punto en "to". "a" son
// grados hacia adelante. Agranda el dibujo por píxeles antes de girarlo, para no romper sus líneas.
var ROLLS={};
function whole(p){var k=JSON.stringify(p);if(!ROLLS[k])ROLLS[k]={o:render(p),k:k};return ROLLS[k]}
function roll(p,a,c,to){to=to||c;var w=whole(p),o={},r=-a*Math.PI/180,s=Math.sin(r),k=Math.cos(r);
 for(var n in w.o){var b=o[n]=new Buf(),d=w.o[n].d,g=[],id=n+w.k,x,y;
  if(!BIG[id]){for(y=0;y<64;y++)for(x=0;x<64;x++){var X=x+DX-32+Math.round(c[0]),Y=y+DY-32+Math.round(c[1]),q=(Y*W+X)*4,ok=X>=0&&Y>=0&&X<W&&Y<H;g.push(ok&&d[q+3]?[d[q],d[q+1],d[q+2]]:null)}big(id,g)}
  var G=BIG[id];for(y=0;y<H;y++)for(x=0;x<W;x++){var u=x+.5-DX-to[0],v=y+.5-DY-to[1],U=(32+u*k-v*s)*8|0,V=(32+u*s+v*k)*8|0;if(U>=0&&V>=0&&U<512&&V<512&&G[V*512+U])b.set(x,y,G[V*512+U])}}
 return o}
var render0=render;render=function(p){return p.roll?roll(p.roll[0],p.roll[1],p.roll[2],p.roll[3]):render0(p)};
// Puño cohete: se tuerce, enciende el puño y lo suelta; espera a que regrese y lo atrapa.
add({x:-4,t:-8,h:6,sq:2,nh:[4,46],fh:[50,38],nf:[20,62],ff:[43,62],face:['focus','open'],c:1,fx:['fists',1,0,0,.7]});
add({x:-7,t:-17,h:12,sq:3,nh:[-3,41],fh:[45,34],nf:[17,62],ff:[43,62],face:['rage','half'],c:-2,fx:['fists',1,0,1,1]});
add({x:9,t:21,h:-14,sq:1,nh:AWAY,fh:[25,45],nf:[17,62],ff:[54,62],face:RAGE,c:2,flop:-2});
add({x:8,t:17,h:-11,sq:1,nh:AWAY,fh:[22,43],nf:[18,62],ff:[53,62],face:RAGE,c:1,flop:-1});
add({x:4,t:7,h:-3,nh:AWAY,fh:[40,42],nf:[21,62],ff:[47,62],face:['up','open'],c:-1});
add({x:-3,t:-9,h:7,sq:1,nh:[20,36],fh:[52,40],nf:[21,62],ff:[43,62],face:['focus','squint'],flop:2,c:2});
add({t:-2,nh:[17,45],fh:[54,40],face:['up','joy']});
// Llamarada: se agacha con los dos puños encendidos, sube girando y cae parado.
var FLIP={y:-6,sq:-1,t:14,h:4,nh:[24,16],fh:[52,12],nf:[25,55],ff:[41,54],face:RAGE,c:2},FC=[32,34];
add({x:-2,t:16,h:-8,sq:5,nh:[14,56],fh:[50,55],nf:[20,62],ff:[43,62],face:['rage','half'],flop:1,fx:['fists',1,1,0,.7]});
add({x:-1,t:20,h:-10,sq:7,nh:[22,57],fh:[52,56],nf:[19,62],ff:[45,62],face:RAGE,flop:2,c:2,fx:['fists',1,1,2,1]});
add({x:3,y:-5,t:-6,h:-6,sq:-3,nh:[14,36],fh:[60,4],nf:[25,62],ff:[43,58],face:RAGE,flop:-2,c:-2,fx:['fists',1,1,1,1]});
add({x:3,y:-8,t:-12,h:-10,sq:-4,nh:[13,14],fh:[57,-2],nf:[26,60],ff:[43,54],face:RAGE,flop:-2,c:-1,fx:['fists',1,1,3,1]});
[-80,-170,-260].forEach(function(a){add({roll:[FLIP,a,FC,[33,31]]})});
add({t:5,y:-3,nf:[23,60],ff:[42,60],nh:[9,28],fh:[60,26],face:['focus','open'],flop:-2,c:-2});
add({t:8,sq:5,nh:[10,50],fh:[57,50],nf:[20,62],ff:[44,62],face:['focus','shut'],flop:2,c:2});
// Meteoro: salta, se hace bola, gira cada vez más encendido y cae de panza con los dos puños.
var BALL={y:2,sq:4,t:26,h:22,hy:4,nh:[27,51],fh:[47,49],nf:[31,59],ff:[41,57],face:['rage','shut'],flop:1},BC=[35,40];
add({x:-1,t:10,h:-4,sq:6,nh:[9,50],fh:[48,53],nf:[21,62],ff:[42,62],face:['focus','open'],flop:1});
add({x:1,y:-6,t:6,h:-10,sq:-4,nh:[16,12],fh:[56,8],nf:[24,58],ff:[39,60],face:['up','wide'],flop:2,c:2});
[45,117,189,261,333].forEach(function(a){add({roll:[BALL,a,BC,[33,36]]})});
add({roll:[{y:8,sq:-1,t:4,h:-16,nh:[24,9],fh:[50,7],nf:[25,69],ff:[38,70],face:RAGE,flop:2,c:2},66,[33,44],[32,34]]});
add({x:4,t:26,h:-20,sq:8,hy:3,nh:[14,57],fh:[63,56],nf:[17,62],ff:[45,62],face:['rage','shut'],flop:-2,c:-2});
add({x:4,t:22,h:-16,sq:7,hy:2,nh:[15,57],fh:[62,56],nf:[17,62],ff:[45,62],face:RAGE,flop:1,c:2});
add({x:3,t:14,h:-9,sq:4,nh:[14,54],fh:[59,53],nf:[19,62],ff:[44,62],face:RAGE,flop:0,c:-1});
add({x:1,t:3,h:-2,sq:1,nh:[16,49],fh:[56,44],nf:[21,62],ff:[42,62],face:['up','open'],c:1});
// En el aire: patada con brasas, y los dos puños juntos que bajan como un mazo.
add({y:-4,t:-8,h:8,sq:3,nh:[12,44],fh:[52,34],nf:[33,56],ff:[46,53],face:['focus','half'],c:1});
add({x:-2,y:-6,t:-40,h:26,nh:[2,44],fh:[40,20],nf:[56,56,-40],ff:[66,46,-40],face:RAGE,c:3,flop:-2});
add({x:-2,y:-6,t:-37,h:24,nh:[3,46],fh:[41,22],nf:[54,57,-40],ff:[63,47,-40],face:RAGE,c:2,flop:-1});
add({x:1,y:-3,t:-5,h:4,nh:[12,40],fh:[56,34],nf:[27,59],ff:[46,58],face:['rage','half'],c:-1});
add({x:-3,y:-3,t:-14,h:10,sq:-1,nh:[13,9],fh:[27,5],nf:[27,60],ff:[43,56],face:['focus','half'],c:-1,fx:['fists',1,1,0,.7]});
add({x:-5,y:-4,t:-21,h:14,sq:-2,nh:[7,5],fh:[18,1],nf:[29,59],ff:[46,54],face:RAGE,c:-2,flop:1,fx:['fists',1,1,2,1]});
add({x:6,y:-3,t:20,h:-14,nh:[68,33],fh:[72,25],nf:[18,56],ff:[34,60],face:RAGE,c:2,flop:-2,fx:['fists',1,1,1,1]});
add({x:6,y:-2,t:27,h:-18,sq:1,nh:[62,53],fh:[69,48],nf:[17,55],ff:[34,60],face:RAGE,c:1,flop:-1,fx:['fists',1,1,3,1]});
add({x:2,y:-3,t:8,h:-4,nh:[36,52],fh:[58,46],nf:[23,60],ff:[41,60],face:['rage','half'],c:-1});
