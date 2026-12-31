// Combos fijos, voltereta y golpes en el aire del Panda. Van después de los cuadros de panda_frames.js.
// "roll" gira una pose entera [pose, grados hacia adelante, centro, lugar del centro], "flip" la ve
// desde el otro lado y "away" es de espaldas: con las dos da vueltas como bailarín.
var LOOK=mix(STAND,BACK);
// Abanicos: [mano, ángulo, qué tan abierto].
function fans(n,f){return {nh:n[0],fh:f[0],nf2:[[n[0][0],n[0][1],n[3]||17,n[1],n[2]||1.15]],ff2:[[f[0][0],f[0][1],f[3]||17,f[1],f[2]||1.15]]}}
// Catapulta: mete la punta por debajo del rival, hace palanca y lo pasa por encima.
add(STAND,{t:4,x:-3,y:1,nf:[14,62],ff:[43,62],nh:[9,49],fh:[36,50],st:[28,51,7,70],face:RAGE,mouth:'firm'});
add(STAND,{t:20,x:4,y:4,h:-6,nf:[10,62],ff:[50,62],nh:[32,54],fh:[56,55],st:[57,57,3,70],face:RAGE,mouth:'firm'});
add(STAND,{t:0,x:3,y:0,h:-4,nf:[12,62],ff:[49,62],nh:[27,50],fh:[56,35],st:[60,33,-40,70],face:RAGE,mouth:'open'});
add(STAND,{t:-15,x:0,y:-2,h:4,nf:[16,62],ff:[45,61],nh:[16,16],fh:[44,14],fs:1,fo:0,sb:1,st:[31,1,-88,66],face:['rage','wide'],mouth:'open'});
add(STAND,{t:-27,x:-3,y:-1,h:8,nf:[22,62],ff:[53,53],nh:[-2,24],fh:[26,8],fs:1,fo:0,sb:1,st:[4,9,-146,62],face:RAGE,mouth:'open'});
add(STAND,{t:-20,x:-3,y:0,h:4,nf:[17,62],ff:[47,61],nh:[-3,40],fh:[52,34],fs:1,fo:0,sb:1,st:[-1,39,166,56],face:RAGE,mouth:'open'});
add(STAND,{t:-3,y:-1,nh:[7,40],fh:[54,46],fo:0,sb:1,st:[9,29,-126,62],face:JOY,mouth:'smile'});
// Pértiga: apoya el bastón, sube con una mano y patea con los dos pies. Mientras está clavado en el
// piso, el bastón va en la hoja de los pétalos, que es más alta.
var MID=[31,40];
// Dónde va en la pose una mano que, ya girada, debe quedar en "w".
function held(w,a,to){var p=rotp([w[0]-to[0],w[1]-to[1]],-a*Math.PI/180,[0,0]);return [MID[0]+p[0],MID[1]+p[1]]}
function vault(a,to,hand,o){return {roll:[mix({y:-2,nf:[25,61],ff:[39,60],nh:[4,39],fh:held(hand,a,to),fs:1,fo:0,face:RAGE,mouth:'firm'},o),a,MID,to]}}
var KICK={y:-3,h:10,nf:[25,69],ff:[38,70],nh:[3,36],fh:[53,28],fs:1,fo:0,sb:1,st:[3,31,-97,52],face:RAGE,mouth:'open'};
add(STAND,{t:13,x:1,y:-1,nf:[11,60],ff:[48,60],nh:[24,45],fh:[54,40],st:[50,44,23,68],face:RAGE,mouth:'firm'});
add(STAND,{t:2,x:2,y:4,h:-8,nf:[15,62],ff:[45,62],nh:[33,48],fh:[60,30],fs:1,fo:1,st:[62,31,-97,66],face:RAGE,mouth:'firm'});
add(vault(-22,[34,40],[57,22],{}));
add(vault(-56,[34,40],[48,19],{nf:[31,57],ff:[45,55]}));
add(vault(-96,[34,38],[38,14],{nf:[33,56],ff:[46,54],nh:[4,34],mouth:'open'}));
add({roll:[KICK,-78,MID,[31,36]]});
add({roll:[KICK,-70,MID,[31,37]]});
add(STAND,{t:15,x:4,y:6,h:-6,nf:[12,62],ff:[52,62],nh:[6,48],fh:[60,49],fo:0,sb:1,st:[4,36,-132,60],face:RAGE,mouth:'open'});
add(STAND,{t:4,x:1,y:-1,nf:[19,62],ff:[43,62],nh:[9,46],fh:[56,43],st:[57,31,-80,66],face:['calm','focus'],mouth:'smile'});
// Flor de cerezo: cruza los abanicos, da dos vueltas de puntas abriéndolos y termina con reverencia.
add(LOOK,fans([[33,44],-75,.42,15],[[43,47],-118,.42,15]),{t:11,x:-1,y:2,h:6,nf:[17,62],ff:[45,62],face:['calm','shut'],mouth:'smile'});
add(LOOK,fans([[4,49],158],[[58,49],24]),{flip:1,t:5,y:-2,nf:[26,62],ff:[41,55],face:JOY,mouth:'smile'});
add(LOOK,fans([[1,43],176],[[61,42],4]),{away:1,t:-3,y:-3,sb:0,st:[30,30,-118,54],nf:[27,62],ff:[43,52]});
add(LOOK,fans([[-1,37],-170],[[63,34],-10]),{t:-7,h:5,y:-4,nf:[28,62],ff:[49,50],face:JOY,mouth:'open'});
add(LOOK,fans([[1,31],-160],[[61,29],-22]),{flip:1,t:4,y:-4,nf:[28,62],ff:[45,49],face:JOY,mouth:'open'});
add(LOOK,fans([[3,23],-142],[[59,23],-38]),{away:1,y:-5,sb:0,st:[30,29,-118,54],nf:[28,62],ff:[43,50]});
add(LOOK,fans([[7,15],-120],[[56,13],-62]),{t:-4,h:4,y:-5,fs:1,nf:[28,62],ff:[46,50],face:JOY,mouth:'open'});
add(LOOK,fans([[10,11],-108],[[53,10],-74]),{flip:1,t:3,y:-5,fs:1,nf:[28,62],ff:[44,51],face:JOY,mouth:'open'});
add(LOOK,fans([[4,20],-128],[[63,39],2]),{t:-11,h:8,x:-1,y:-2,nf:[25,62],ff:[51,57],face:JOY,mouth:'open'});
add(LOOK,fans([[1,47],168],[[45,51],-70,.8,15]),{t:17,h:3,x:1,y:1,nf:[17,62],ff:[43,62],face:['calm','shut'],mouth:'smile'});
// Voltereta al correr: se hace bola con el bastón atravesado, como un molinillo.
var CURL={y:1,t:22,h:16,hx:2,hy:4,nh:[20,51],fh:[48,50],fo:1,nf:[29,60],ff:[42,58],st:[33,50,2,64],face:['calm','joy'],mouth:'open'};
[45,117,189,261,333].forEach(function(a){add({roll:[CURL,a,[33,44],[32,37]]})});
// En el aire, hélice: gira el bastón delante de él.
add(STAND,{t:-11,x:-2,y:-5,h:4,nf:[25,58],ff:[43,55],nh:[7,42],fh:[53,33],st:[55,28,-62,56],face:RAGE,mouth:'firm'});
[-18,74,166].forEach(function(a,i){add(STAND,{t:9-i*2,x:3,y:-5+i*.5,h:-5,nf:[17,57],ff:[37,60],nh:[7,34+i],fh:[62,37],st:[62,37,a,58],face:RAGE,mouth:'open'})});
add(STAND,{t:1,y:-3,nf:[22,60],ff:[41,60],nh:[9,42],fh:[56,41],st:[57,30,-78,64],face:['calm','focus'],mouth:'smile'});
// En el aire, bambuzazo: lo lleva hasta la espalda y lo baja con todo el cuerpo.
add(STAND,{t:-9,x:-2,y:-4,h:5,nf:[25,58],ff:[43,55],nh:[6,13],fh:[33,6],fs:1,fo:0,sb:1,st:[14,2,-133,60],face:RAGE,mouth:'firm'});
add(STAND,{t:-22,x:-3,y:-5,h:11,nf:[28,57],ff:[47,51],nh:[-3,17],fh:[21,5],fs:1,fo:0,sb:1,st:[-1,11,-163,58],face:['rage','wide'],mouth:'open'});
add(STAND,{t:21,x:4,y:-4,h:-9,nf:[15,55],ff:[33,60],nh:[46,45],fh:[62,41],st:[65,45,27,60],face:RAGE,mouth:'open'});
add(STAND,{t:27,x:4,y:-3,h:-13,nf:[14,54],ff:[33,60],nh:[43,52],fh:[58,51],st:[62,52,35,50],face:RAGE,mouth:'firm'});
add(STAND,{t:5,y:-3,nf:[21,60],ff:[40,60],nh:[16,49],fh:[56,44],st:[54,38,-34,64],face:['rage','focus'],mouth:'firm'});
// De espaldas no se le ve la cara, y sí la cola.
var head0=head;head=function(p,o,B,hc,ha){head0(p,o,B,hc,ha);if(p.away)B('cara')};
// ---- De aquí en adelante, solo pixel art.
var ROLLS={};
function rolled(p){var k=JSON.stringify(p);return ROLLS[k]||(ROLLS[k]={o:render(p),k:k})}
// Agranda el dibujo por píxeles antes de girarlo, para no romper sus líneas.
function roll(q){var w=rolled(q[0]),o={},r=-q[1]*Math.PI/180,s=Math.sin(r),k=Math.cos(r),cx=Math.round(vx(q[2][0])),cy=Math.round(vy(q[2][1])),tx=vx(q[3][0]),ty=vy(q[3][1]);
 for(var n in w.o){var b=o[n]=new Buf(),d=w.o[n].d,g=[],id=n+w.k,x,y;
  if(!BIG[id]){for(y=0;y<64;y++)for(x=0;x<64;x++){var X=x-32+cx,Y=y-32+cy,i=(Y*W+X)*4,ok=X>=0&&Y>=0&&X<W&&Y<H;g.push(ok&&d[i+3]?[d[i],d[i+1],d[i+2]]:null)}big(id,g)}
  var G=BIG[id];for(y=0;y<H;y++)for(x=0;x<W;x++){var u=x+.5-tx,v=y+.5-ty,U=(32+u*k-v*s)*8|0,V=(32+u*s+v*k)*8|0;if(U>=0&&V>=0&&U<512&&V<512&&G[V*512+U])b.set(x,y,G[V*512+U])}}
 return o}
function mirror(b){var o=new Buf(),c=Math.round(vx(31))*2;for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(b.has(x,y)){var i=(y*W+x)*4;o.set(c-x,y,[b.d[i],b.d[i+1],b.d[i+2]])}return o}
var frame0=frame;frame=function(p){if(p.roll)return roll(p.roll);var o=frame0(p);if(p.flip)for(var n in o)o[n]=mirror(o[n]);return o};
