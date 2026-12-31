// Combos fijos y golpes en el aire del Lobo. Van después de los cuadros de wolf_frames.js.
// Gira una pose entera alrededor de "c" (en el dibujo de 64x64). "a" son grados hacia adelante.
var ROLLS={};
function whole(p){var k=JSON.stringify(p);if(!ROLLS[k])ROLLS[k]={o:render(p),k:k};return ROLLS[k]}
function roll(p,a,c,to){to=to||c;var w=whole(p),o={},r=-a*Math.PI/180,s=Math.sin(r),k=Math.cos(r);
 for(var n in w.o){var b=o[n]=new Buf(),d=w.o[n].d,g=[],id='r'+n+w.k,x,y;
  if(!BIG[id]){for(y=0;y<64;y++)for(x=0;x<64;x++){var q=((y+DY-32+Math.round(c[1]))*W+x+DX-32+Math.round(c[0]))*4;g.push(d[q+3]?[d[q],d[q+1],d[q+2]]:null)}big(id,g)}
  var G=BIG[id];for(y=0;y<H;y++)for(x=0;x<W;x++){var u=x+.5-DX-to[0],v=y+.5-DY-to[1],U=(32+u*k-v*s)*8|0,V=(32+u*s+v*k)*8|0;if(U>=0&&V>=0&&U<512&&V<512&&G[V*512+U])b.set(x,y,G[V*512+U])}}
 return o}
var render0=render;render=function(p){return p.roll?roll(p.roll[0],p.roll[1],p.roll[2],p.roll[3]):render0(p)};
// Colmillo: se agazapa, salta al frente y cierra las dos garras como una mandíbula.
anim('colmillo',[
 {x:-4,y:4,t:-4,h:4,c:-14,nh:[8,34],ns:1,fh:[46,46],nf:[20,57],nl:1,ff:[43,57]},
 {x:-6,y:5,t:2,h:0,c:-26,nh:[2,28],ns:1,fh:[38,51],nf:[17,57],nl:1,ff:[43,57],face:'shout'},
 {x:9,y:-3,t:17,h:-14,c:-30,nh:[62,12],ns:1,fh:[64,56],fs:-1,nf:[21,49,46],ff:[56,51,-14],face:'shout'},
 {x:16,y:2,t:22,h:-17,c:-34,nh:[78,27],ns:1,fh:[78,40],fs:-1,nf:[27,54,38],ff:[64,57],face:'shout'},
 {x:16,y:3,t:23,h:-17,c:-28,nh:[76,38],ns:1,fh:[77,30],fs:-1,nf:[27,55,34],ff:[64,57],face:'shout'},
 {x:14,y:4,t:20,h:-13,c:-16,nh:[66,49],ns:1,fh:[72,24],fs:-1,nf:[27,56,24],ff:[62,57]},
 {x:6,y:2,t:9,h:-6,c:-6,nh:[43,50],fh:[60,34],nf:[25,57,8],ff:[52,57]}]);
// Acecho: voltereta por encima del rival y zarpazo al caer del otro lado.
var TUCK={y:-4,t:26,h:14,c:34,nh:[47,48],ns:1,fh:[54,46],nf:[41,52,20],ff:[47,48,10],ks:-1},TC=[38,38];
anim('acecho',[
 {x:-1,y:5,t:12,h:-6,c:-10,nh:[14,44],ns:1,fh:[50,52],nf:[24,57],nl:1,ff:[45,57]},
 {x:3,y:-5,t:10,h:-6,c:-34,nh:[44,8],ns:1,fh:[56,8],nf:[25,60,40],ff:[37,60,30]},
 {roll:[TUCK,40,TC]},{roll:[TUCK,110,TC]},{roll:[TUCK,180,TC]},{roll:[TUCK,250,TC]},{roll:[TUCK,320,TC]},
 {x:-2,y:5,t:14,h:-2,c:22,nh:[6,44],ns:1,fh:[52,54],nf:[20,57],nl:1,ff:[48,57],face:'shout'},
 {x:9,y:1,t:8,h:-10,c:-18,nh:[66,20],ns:1,fh:[36,50],nf:[25,55,24],ff:[57,57],face:'shout'},
 {x:9,y:0,t:2,h:-6,c:-10,nh:[56,6],ns:1,fh:[36,51],nf:[25,56,18],ff:[57,57],face:'shout'},
 {x:4,y:1,t:3,h:-2,c:-4,nh:[36,30],ns:1,fh:[53,42],nf:[25,57,8],ff:[50,57]}]);
// Luna llena: patada hacia atrás en redondo; el pie dibuja la luna.
var KICK={y:0,t:-16,h:10,c:16,nh:[16,22],ns:1,fh:[52,44],nf:[25,64,34],ff:[62,44,-52],ks:-1},KC=[38,42];
anim('luna',[
 {x:-2,y:5,t:16,h:-10,c:12,nh:[12,40],ns:1,fh:[46,54],nf:[23,57],nl:1,ff:[45,57]},
 {x:1,y:2,t:-8,h:6,c:-22,nh:[16,14],ns:1,fh:[48,12],nf:[27,60,30],ff:[53,52,-30],face:'shout'},
 {roll:[mix(KICK,{face:'shout'}),-22,KC,[38,38]]},{roll:[mix(KICK,{face:'shout'}),-62,KC,[38,35]]},
 {roll:[KICK,-112,KC,[37,33]]},{roll:[KICK,-168,KC,[35,33]]},{roll:[mix(KICK,{ff:[50,56,-10]}),-232,KC,[33,35]]},
 {roll:[TUCK,-300,TC,[33,40]]},
 {x:-3,y:5,t:12,h:-6,c:24,nh:[14,50],ns:1,fh:[50,53],nf:[21,57],nl:1,ff:[45,57]}]);
// En el aire: patada voladora y garra que gira y baja.
anim('aire_1',[
 {y:-3,t:-4,h:4,c:10,nh:[22,44],fh:[54,34],nf:[34,52,10],ff:[46,48,-14]},
 {x:5,y:-3,t:-24,h:16,c:-18,nh:[14,30],ns:1,fh:[52,26],nf:[37,55,30],ff:[66,50,-34],face:'shout'},
 {x:5,y:-3,t:-22,h:14,c:-10,nh:[13,33],ns:1,fh:[52,28],nf:[37,55,30],ff:[65,51,-32],face:'shout'},
 {x:1,y:-3,t:-8,h:6,c:4,nh:[18,42],fh:[55,32],nf:[31,56,14],ff:[50,54,-14]}]);
var AXE={x:0,y:-3,t:12,h:-8,c:-18,nh:[42,4],ns:1,fh:[56,40],nf:[24,58,36],ff:[42,56,20],face:'shout'};
anim('aire_2',[
 {y:-4,t:-16,h:12,c:18,nh:[14,8],ns:1,fh:[52,20],nf:[33,54,-6],ff:[48,51,-20]},
 {roll:[mix(TUCK,{nh:[20,16]}),120,TC,[36,36]]},{roll:[mix(TUCK,{nh:[20,16]}),240,TC,[37,36]]},
 {x:4,y:-3,t:20,h:-14,c:-34,nh:[68,30],ns:1,fh:[44,50],nf:[20,54,48],ff:[38,58,28],face:'shout'},
 {x:4,y:-3,t:24,h:-14,c:-36,nh:[60,54],ns:1,fh:[42,50],nf:[20,53,52],ff:[38,58,30],face:'shout'},
 {x:1,y:-3,t:8,h:-4,c:-14,nh:[40,54],fh:[54,42],nf:[25,57,26],ff:[44,57,12]}]);
