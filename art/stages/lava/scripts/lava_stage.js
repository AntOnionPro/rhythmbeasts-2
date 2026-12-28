// Escenario de lava, dibujado entero con formas propias. Unidades: pixeles del arte (640x360).
var D4=[0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5];
function ton(p,t,x,y,d){var k=clamp(t,0,.999)*p.length+((D4[(y&3)*4+(x&3)]+.5)/16-.5)*d;return p[clamp(Math.floor(k),0,p.length-1)]}
function mask(P){var m=new Uint8Array(W*H);poly({set:function(){}},P,function(x,y){if(x>=0&&y>=0&&x<W&&y<H)m[y*W+x]=1;return null});return m}
function at(m,x,y){return y<0||(x>=0&&x<W&&y<H&&m[y*W+x])}
function each(m,f){for(var i=0;i<m.length;i++)if(m[i])f(i%W,i/W|0)}
// Altura de un perfil de puntos [x,y].
function prof(P,x){for(var i=0;i+1<P.length;i++)if(x>=P[i][0]&&x<P[i+1][0])return P[i][1]+(P[i+1][1]-P[i][1])*(x-P[i][0])/(P[i+1][0]-P[i][0]);return 999}
var STONE=pal('180c22 2b1632 422642 603e5a 805a72 a48090'),WALL=pal('140a1e 20102c 311a3a 45284c 5e3a5e 7a5072'),EDGE=pal('8c1830 d83426 ff8428 ffd25a');
var DARK=pal('1a0826 220c2e 301840 44244e 5a3560 74486e'),WARMS=pal('4c1838 6c2444 8a3048 a84450'),RED=pal('3a0a26 5e1030 8a1c38 b02838 d83a34 ff5a34');
// Roca hecha de peñascos: celdas con grietas oscuras y luz hacia un lado. warm: cuánto rojo recibe cada punto.
function boulders(b,m,cw,ch,s,lx,ly,warm){each(m,function(x,y){var gx=x/cw,gy=y/ch-x/cw*.6+(noise(x/5,y/5,s+8)-.5)*.35,i=Math.floor(gx),j=Math.floor(gy),a=9,c=9,U=0,V=0,id=0;
 for(var v=-1;v<2;v++)for(var u=-1;u<2;u++){var px=i+u+.15+.7*hash(i+u,j+v,s),py=j+v+.15+.7*hash(i+u,j+v,s+1),dx=gx-px,dy=gy-py,d=Math.sqrt(dx*dx+dy*dy);if(d<a){c=a;a=d;U=dx;V=dy;id=hash(i+u,j+v,s+2)}else if(d<c)c=d}
 var g=c-a,t=.5+(U*lx+V*ly)*.85+(id-.5)*.2+(noise(x/1.8,y/1.8,s+5)-.5)*.42;if(g<.07)t=.05;else if(g<.17)t-=.2;
 var w=warm?warm(x,y):0,p=t>.5&&(U*lx+V*ly)>.08&&hash(i,j,s+6)<w+.3?WARMS:DARK;b.set(x,y,ton(p,p==WARMS?(t-.4)*1.2:t,x,y,.4))})}
function stream(b,P,w,L){for(var i=0;i+1<P.length;i++){var a=P[i],c=P[i+1],n=Math.ceil(Math.max(Math.abs(c[0]-a[0]),Math.abs(c[1]-a[1])))*2+1;for(var k=0;k<=n;k++){var x=a[0]+(c[0]-a[0])*k/n,y=a[1]+(c[1]-a[1])*k/n,r=(a[2]||w)+((c[2]||w)-(a[2]||w))*k/n;L.push([x,y,r,Math.abs(c[0]-a[0])>Math.abs(c[1]-a[1])*.7?.24:-.1])}}}
// Lava que corre: halo rojo oscuro, orilla roja y centro amarillo con hilos.
function flow(b,L,m,s){var z={},q={};L.forEach(function(p){for(var y=Math.floor(p[1]-p[2]-4);y<=p[1]+p[2]+4;y++)for(var x=Math.floor(p[0]-p[2]-4);x<=p[0]+p[2]+4;x++){var d=Math.hypot(x-p[0],(y-p[1])*(p[2]>2?.8:1))-p[2],i=y*W+x;if(z[i]===undefined||d<z[i]){z[i]=d;q[i]=p[3]}}});
 var C=pal('4a0818 8a1010 c41c08 f03808 ff6a10 ff9a18 ffc428 ffee50');for(var i in z){i=+i;var x=i%W,y=i/W|0,d=z[i];if(m&&!m[i])continue;if(d>3.4){continue}var h=hash(x,y>>1,s);if(d>2.2){if(h>.45)b.set(x,y,C[0])}else if(d>1.1)b.set(x,y,C[h>.5?1:0]);else if(d>.3)b.set(x,y,C[h>.5?2:1]);else{var t=.6-Math.max(d,-2)*.06+q[i]+(noise(x/1.1,y/11,s)-.5)*.9;b.set(x,y,C[clamp(Math.floor(t*8),2,7)])}}}

var SKYC=pal('1e105c 261268 341678 461a84 5e1e8e 7a2090 98248a b82a82 d43276 e83e64 f64e54 fc604c ff764a ff9050');
function skyAt(x,y){var t=y/240*13.2,k=Math.floor(t),f=t-k;f=f<.25?0:f>.75?1:(f-.25)*2;return SKYC[Math.min(13,k+(f>(D4[(y&3)*4+(x&3)]+.5)/16?1:0))]}
draw('cielo',function(b){for(var y=0;y<246;y++)for(var x=0;x<W;x++)b.set(x,y,skyAt(x,y));
 for(var n=0;n<70;n++){var X=hash(n,1,31)*W|0,Y=Math.pow(hash(n,2,31),1.3)*150|0;b.set(X,Y,n%3?hex('b096e0'):hex('fff0d6'))}});

var RIDGE=[[229,234],[236,236],[242,233],[247,231],[250,227],[254,225],[258,220],[261,222],[264,226],[267,228],[270,231],[274,229],[277,225],[281,221],[284,223],[287,222],[290,225],[294,227],[298,230],[303,231],[306,227],[310,225],[314,222],[317,224],[321,223],[325,226],[329,227],[332,230],[336,233],[343,236],[350,237],[357,235],[363,233],[367,230],[372,229],[376,227],[379,221],[383,216],[386,212],[389,209],[392,204],[395,202],[398,201],[401,203],[404,205],[407,209],[410,213],[413,215],[417,219],[421,218],[425,221],[428,220]];
var LEFT=[[66,240],[71,235],[75,230],[79,226],[82,223],[85,221],[88,223],[91,224],[94,228],[98,230],[102,233],[105,231],[109,230],[112,228],[115,231],[118,235],[123,238],[128,238],[132,233],[135,230],[139,226],[142,228],[146,230],[150,228],[154,229],[158,225],[162,223],[166,225],[170,228],[176,232]];
draw('horizonte',function(b){
 var M=pal('3c1646 481a4e 5a2056 6c285e 7a3266 883c6c'),HZ=pal('6c2450 7e2a4e 92324c a83c4c bc4a50');
 function ridge(P,x0,x1,map,top,s){for(var x=x0;x<x1;x++){var q=map(x),h=Math.round(prof(P,q)+(noise(q/2.3,1,s)-.5)*2.6);if(top)h=Math.max(h,top);if(h>240)continue;
  // Lado con luz: la ladera que mira a la izquierda.
  var k=clamp((prof(P,q+3)-prof(P,q-3))/8,-1,1);if(Math.abs(k)>1||k!==k)k=0;
  for(var y=h;y<240;y++){var n=fbm((q+(y-h)*(k>0?-.6:.6))/3.2,(y+q*.2)/6.5,12+s,3),t=.42-k*.2+(n-.5)*1.15+(y-h<2.5?.2*(1-(y-h)/3):0);
   // La bruma sube despacio desde la lava y se mezcla con la piedra punto a punto.
   var z=clamp((y-222-(noise(q/9,4,s)-.5)*8)/19,0,1);z=z*z*(3-2*z);
   b.set(x,y,z>.06+bay(x,y)*.94?ton(HZ,.05+z*.7+(n-.5)*.7,x,y,.6):ton(M,t+z*.12,x,y,.45))}}}
 ridge(RIDGE,229,428,function(x){return x},0,6);ridge(RIDGE,428,612,function(x){return 854-x},212,6);ridge(RIDGE,612,640,function(x){return x-374},212,6);
 ridge(LEFT,66,176,function(x){return x},0,9);ridge([[165,227],[185,229],[205,231],[220,232],[226,230],[232,230],[240,234],[247,238]],165,246,function(x){return x},0,11)});
draw('acueducto',function(b){var P=pal('4a1c50 5a2858 6a3460 77486a 865c72');
 function hole(x,y){return [[181,216],[199,223],[217.5,231]].some(function(a){var dx=(x-a[0])/5.2;if(Math.abs(dx)>1||y>a[1])return false;return y>211||Math.pow(dx,2)+Math.pow((y-212)/5.4,2)<1})}
 // Orilla izquierda derrumbada: primera columna de piedra de cada fila, por bloques.
 var BREAK=[[201,175],[203,173],[205,170],[208,171],[210,168],[213,169],[215,167],[218,168],[220,165],[223,163],[226,160],[229,157],[232,153],[240,150]];
 function edge(y){var e=0;BREAK.forEach(function(p){if(y>=p[0])e=p[1]});return e+(hash(y,1,17)>.7?1:0)}
 for(var y=201;y<240;y++)for(var x=150;x<233;x++){var ed=edge(y);if(x<ed)continue;if(x>229&&y>205)continue;if(hole(x,y))continue;var mound=y>219+Math.max(x-165,(165-x)*.75)*.28+noise(x/4,1,7)*4;if(x<165&&!mound)continue;if(x>223&&y>233)continue;if(!mound&&y>232)continue;if(x>205&&x<223&&y>231&&!mound)continue;
  var t=.42+(hash(x>>1,y,8)-.5)*.35+(x%18<3?.2:0)+(hash(x,3,8)>.75?.18:0);if(y==201)t=.12;else if(y<205)t+=.12;else if(y==206)t-=.25;if(x==ed)t=.72;else if(x==ed+1)t+=.12;if(!mound&&x>ed&&edge(y-1)>x)t=.8;
  if(hole(x+1,y)||hole(x-1,y)||hole(x,y+1))t=.1;var hz=clamp((y-224-(noise(x/7,3,3)-.5)*8)/16,0,1);if(hz*hz*(3-2*hz)>.06+bay(x,y)*.94){b.set(x,y,ton(pal('6c2450 7e2a4e 92324c a83c4c'),.1+hz*.6+(noise(x/3,y/2,4)-.5)*.6,x,y,.6));continue}
  b.set(x,y,mound?P[noise(x/3,y/3,5)>.55?1:0]:ton(P,t,x,y,.3))}
 // Bloques caídos.
 [[161,221,4,3],[156,226,3,2],[166,217,2,2],[151,230,3,2]].forEach(function(k){b.rect(k[0],k[1],k[2],k[3],P[1]);b.rect(k[0],k[1],k[2],1,P[3])});
 b.rect(230,204,4,2,P[1]);b.rect(196,221,7,3,P[1]);b.rect(198,220,4,1,P[2])});

function runs(x,s){var i=Math.floor(x),f=sm(x-i);return hash(i,s,21)*(1-f)+hash(i+1,s,21)*f}
draw('lava',function(b){var C=pal('a80610 d00e06 ee1c06 fc3a08 ff560a ff7008 ff8410 ffa01a ffb82a');
 for(var y=240;y<332;y++)for(var x=66;x<W;x++){var d=(y-240)/92,s=1+d*.5,r=(y+(hash(x>>5,y,2)>.5?1:0))>>1,n=runs(x/(15*s)+hash(r,0,4)*9,r)*.42+runs(x/(8*s)+hash(y,1,4)*9,y+500)*.58,t=.6-d*.26+Math.max(0,.14-d*.5)+(n-.5)*(1.2-d*.25);
  var c=ton(C,t,x,y,.25);if(y>324){var e=runs(x/16+hash(y,2,4)*9,y+90);c=hex(e>.8&&y<328?'ffb060':e>.35?'c40a26':'a8061c')}else if(y>318&&n>.72)c=hex('ffb060');
  if(y==240)c=hex(runs(x/9,77)>.35?'fffbe0':'fff078');if(y==241)c=hex(runs(x/7,78)>.5?'fff050':'ffc030');b.set(x,y,c)}
 for(x=66;x<W;x++)b.set(x,239,hex('5c0614'));for(x=284;x<560;x++)b.set(x,331,hex('2c1230'))});
var RK=pal('200c36 32164a 4a2258 623268 7a4684 96609a');
function islet(b,cx,cy,rx,ry,s,line){for(var x=Math.ceil(cx-rx);x<=cx+rx;x++){var u=(x-cx)/rx,h=ry*Math.pow(1-u*u,.6)*(1+(noise(x/5,s,4)-.5)*.35),lo=ry*.55*Math.pow(1-u*u,.4);for(var y=Math.round(cy-h);y<=Math.round(cy+lo);y++){var v=(y-cy)/ry,t=.4-v*.42-u*.16+(noise(x/3.5,y/1.8,s)-.5)*.55;b.set(x,y,ton(RK,t,x,y,.35))}if(line&&Math.abs(u)<.85)b.set(x,Math.round(cy+lo)+1,hex(hash(x>>2,s,3)>.4?'ffb040':'ff9020'))}}
draw('rocas',function(b){
 for(var i=0,x=74;x<W;i++){var w=2+hash(i,1,61)*hash(i,7,61)*11;if(hash(i,2,61)>.3){var cy=241.6+hash(i,3,61)*1.2;for(var X=Math.floor(x-w);X<=x+w;X++){var u=(X-x)/w,h=(1.2+hash(i,4,61)*2.6)*Math.sqrt(Math.max(0,1-u*u))*(.7+.6*noise(X/2,i,8));for(var y=Math.round(cy-h);y<=Math.round(cy+h*.7);y++)b.set(X,y,hex(y<cy-h*.35?(hash(X,y,6)>.45?'9c5480':'744068'):y>cy+.6?'30103c':hash(X,y,7)>.5?'6a3462':'4c1e50'))}}x+=w*(1.1+hash(i,5,61)*1.3)}
 [[187,253,9,2.4],[207,253,9,2.4],[302,252,8.5,3],[408,253.5,9,3],[377,260.5,8.5,2.8],[325,265.5,6,1.4],[444,268.5,7.5,2.4],[470,257,3.5,1.3],[493,255,5,1.2],[500,262.5,5,1.4],[606,250,8,1.6],[596,270,13,4],[614,273,14,3.6],[478,276.5,14,5],[512,282,15,5.4],[596,291,15,5]].forEach(function(r,k){islet(b,r[0],r[1],r[2],r[3],30+k,r[2]>12)});
 islet(b,323,288,12,4,50,1);islet(b,340,286,17,6.5,51,1);islet(b,331,301,17.5,7,52,1);islet(b,548,296,16,6,53,1);islet(b,517,300,17,6.5,54,1);islet(b,548,306,15,5,55,1);
 // Fogata sobre su roca.
 for(x=335;x<380;x++){var u=(x-357)/22,h=12.5*Math.pow(1-Math.pow(Math.abs(u),2.2),.62)+(noise(x/4,3,5)-.5)*2-(Math.abs(x-359)<3?1.5:0);for(y=Math.round(323-h);y<324;y++){var f=(x-359)/Math.max(4,(y-302)),t=.45-u*.4-(y-316)/26+(noise(x/3,y/3,8)-.5)*.6,c=ton(RK,t,x,y,.4);[-1.3,-.35,.05,.75].forEach(function(q,k){if(Math.abs(f-q)<.05+.012*k)c=hex(y<316?'ff9a30':'ff5a18')});b.set(x,y,c)}}
 for(x=338;x<377;x++)b.set(x,324,hex(x%9<7?'ffc048':'ff8018'));
 for(y=299;y<314;y++)for(x=350;x<369;x++){var r=Math.hypot(x-359,(y-310)*(y<310?.62:1.3));if(r<2.4)b.set(x,y,hex('fff060'));else if(r<4)b.set(x,y,hex('ffc020'));else if(r<5.6&&hash(x,y,3)>.4)b.set(x,y,hex('ff8a10'))}b.line(359,300,358,305,1,hex('ffb040'))});

draw('roca-izquierda',function(b){var m=mask([[-1,172],[3,173],[7,176],[10,181],[12,186],[15,188],[18,188],[21,191],[23,194],[26,193],[30,191],[34,192],[37,195],[39,200],[42,203],[45,205],[47,210],[49,215],[52,217],[55,218],[58,222],[60,227],[63,228],[66,230],[68,235],[70,239],[74,240],[77,243],[79,247],[83,248],[87,251],[91,255],[96,256],[100,259],[105,262],[-1,262]]);
 boulders(b,m,14,16,71,.55,-.75,function(x,y){return clamp(1-Math.min(Math.hypot((x-30)/13,(y-212)/22),Math.hypot((x-46)/14,(y-242)/16)),0,1)+(at(m,x+4,y-2)?0:.3)});
 each(m,function(x,y){if(x<Math.min((y-176)*.35,3+noise(y/7,1,2)*9))b.set(x,y,DARK[0]);if(y>256&&x<100)b.set(x,y,hex(hash(x>>1,y,5)>.5?'6e4258':hash(x,y,6)>.5?'50304a':'2a1238'))});
 var L=[];stream(b,[[24.5,199.5,1.2],[29,202,2.2],[30,208,3.3],[30,220,3.4],[31,223,2.4],[37,226.5,1.8],[42,230,2.6],[42.5,236,3.8],[43,247,4],[47,250.5,2],[53,254.5,1.6],[62,255.5,1],[71,256,.5]],2,L);flow(b,L,m,9);
 L=[];stream(b,[[27,224,.4],[25,228,.4],[24.5,234,.4]],.4,L);stream(b,[[28.5,243],[28,248],[25,251],[24.5,258]],.4,L);stream(b,[[52,234],[54,241],[56,250]],.3,L);stream(b,[[40,212],[40.5,217]],.2,L);flow(b,L,m,10);
 b.set(71,249,hex('ff5040'));b.set(72,249,hex('fff0e0'))});

draw('roca-derecha',function(b){var m=mask([[581,332],[582,316],[588,309],[593,304],[597,301],[600,292],[606,284],[612,281],[623,281],[628,276],[633,273],[641,271],[641,332]]);
 boulders(b,m,12,14,83,-.55,-.7,function(x,y){return clamp(1-Math.hypot((x-610)/12,(y-308)/24),0,1)*.8});
 var L=[];stream(b,[[620,285,1.4],[616.5,288,2],[615.5,296,2.2],[612,306,2.6],[608,316,2.6],[602,324,2.2],[597,327.5,2],[605,328.5,1.4]],2,L);flow(b,L,m,12);L=[];stream(b,[[598,312],[599,321]],.3,L);stream(b,[[615,306],[614,318]],.7,L);flow(b,L,m,13)});

draw('columna',function(b){var m=mask([[545,212],[552,218],[556,226],[559,238],[560,250],[558,270],[558,290],[556,305],[552,316],[542,332],[603,332],[592,320],[584,312],[581,300],[579,282],[579,250],[581,236],[584,225],[589,217],[595,212]]);
 boulders(b,m,11,15,98,-.6,-.6,null);
 each(m,function(x,y){var l=!at(m,x-1,y)||!at(m,x-2,y)&&hash(y>>1,1,3)>.5,r=!at(m,x+1,y)||!at(m,x+2,y)&&hash(y>>1,2,3)>.4;if(y<322&&(l||r))b.set(x,y,EDGE[hash(x,y>>1,4)>.55?1:0])});
 [[[561,216],[566,224]],[[576,214],[573,222],[579,226]],[[560,246],[565,252]],[[579,284],[573,294],[570,304]],[[570,308],[575,320],[577,329]],[[575,300],[580,312]]].forEach(function(P){for(var i=0;i+1<P.length;i++){b.line(P[i][0],P[i][1],P[i+1][0],P[i+1][1],2,EDGE[0]);b.line(P[i][0],P[i][1],P[i+1][0],P[i+1][1],1,EDGE[2])}})});

var ROOF=[[[-1,83],[4,73],[12,66],[15,58],[19,50],[21,44],[27,42],[33,36],[36,34],[39,36],[42,47],[47,63],[50,60],[53,48],[56,34],[59,25],[62,22],[65,24],[69,34],[71,30],[74,20],[80,14],[86,12],[92,16],[95,12],[100,7],[107,6],[113,4],[121,7],[127,4],[135,-1],[-1,-1]],
 [[250,-1],[259,8],[261,11],[264,8],[266,4],[268,9],[272,23],[274,18],[276,9],[279,11],[282,18],[284,14],[286,9],[288,19],[291,31],[294,22],[297,8],[299,10],[301,18],[304,14],[306,6],[309,13],[314,26],[318,16],[320,8],[323,16],[326,25],[329,18],[332,8],[334,6],[340,11],[346,5],[352,4],[359,-1]],
 [[367,-1],[374,3],[381,6],[386,12],[390,14],[395,11],[400,15],[404,25],[408,39],[410,42],[412,39],[415,27],[418,15],[427,14],[430,17],[433,22],[436,18],[441,13],[448,15],[454,17],[462,20],[468,24],[471,33],[474,23],[482,18],[486,22],[490,25],[494,32],[497,22],[502,19],[508,25],[514,33],[517,27],[521,33],[527,36],[532,47],[535,40],[538,37],[541,46],[545,41],[548,48],[553,55],[556,53],[558,61],[561,67],[560,74],[563,81],[562,88],[564,95],[564,101],[567,109],[575,118],[575,129],[641,129],[641,-1]]];
var ROOFC=pal('1a0826 260c2c 3c1434 5c1c3a 802840 a03444');
var TIP=[[[0,60],[30,30],[40,34],[56,34],[66,22],[80,20],[135,6]],[[250,8],[300,14],[360,8]],[[367,10],[400,22],[420,24],[460,20],[500,26],[530,38],[575,54],[641,54]]];
draw('techo',function(b){ROOF.forEach(function(P,k){var m=mask(P);each(m,function(x,y){var R=9,L=9,B=9;for(var i=8;i>0;i--){if(!at(m,x+i,y)&&x+i<W)R=i;if(!at(m,x-i,y)&&x-i>=0)L=i;if(!at(m,x,y+i))B=i}
  var sg=k==0?1:-1,n=noise((x+sg*y*.55)/3.4,(y-sg*x*.3)/8,40+k)*.7+noise(x/2,y/2.5,47)*.3,near=1-clamp((prof(TIP[k],x)+8-y)/34,0,1),t=(n-.42)*(k==2?1.7:1.2)*(.45+near*.75),c=ton(ROOFC,t,x,y,.35),wr=k==1?.8:1,wl=k==1?.9:.35,e=Math.min(R/wr,L/wl,B/.8);
  if(k==2&&x>568&&y>40){b.set(x,y,c);return}
  if(e<1.1||Math.min(R,L,B)==1)c=DARK[0];else if(e<8){var hot=Math.max(0,(y-prof(TIP[k],x)+10)/16),g=.62-(e-1.5)/8+(noise(x/1.6+y/5,y/5,44)-.5)*.85+clamp(hot,0,1)*.3;if(R>5&&L>5)g-=.18;if(g>.16)c=RED[clamp(Math.floor(g*5.2),0,5)]}
  b.set(x,y,c)})});
 // Colmillos de roca encendidos por un lado, cerca del borde.
 [[0,14,1,-1],[1,0,0,0],[2,46,-1,1]].forEach(function(K){var k=K[0],m=mask(ROOF[k]);for(var i=0;i<K[1];i++){var cx=k==0?4+hash(i,1,91)*88:425+hash(i,1,91)*145,e=prof(ROOF[k].filter(function(p){return p[0]<573}),cx),ty=e-5-hash(i,2,91)*(k==0?34:30),h=9+hash(i,3,91)*9,w=2.5+hash(i,4,91)*2.5;if(e>200)continue;
  for(var v=0;v<h;v++){var hw=w*(1-Math.pow(v/h,1.4))+.5,mx=cx+K[3]*v*.35;for(var u=Math.ceil(-hw);u<=hw;u++){var x=Math.round(mx+u),y=Math.round(ty-h+v);if(!at(m,x,y)||y<0||!at(m,x+2,y+2)||!at(m,x-2,y+2))continue;var lit=u/hw*K[3]*-1,t=.2+v/h*.45-lit*.3+(hash(x,y>>1,6)-.5)*.35;b.set(x,y,t<.12?DARK[0]:RED[clamp(Math.floor(t*4.3),0,4)])}}}});
 // Vetas rojas largas junto al santuario.
 [[566,0,573,28],[591,2,601,42],[550,2,556,14],[512,2,515,13],[626,45,634,70]].forEach(function(l){for(var i=0;i<=40;i++){var t=i/40,x=l[0]+(l[2]-l[0])*t,y=l[1]+(l[3]-l[1])*t,w=1+Math.sin(Math.PI*t)*3;for(var u=0;u<w;u++)b.set(x-u+Math.round(noise(y/3,l[0],3)*1.5),y,RED[clamp(Math.round(4.2-u*1.3-Math.abs(t-.6)*3+(hash(x-u,y>>1,4)-.5)),0,5)])}})});

draw('santuario',function(b){var P=pal('2c1230 522a40 784a50 9a6060 b87c6c d69c84'),Q=pal('1e0e2a 30183a 44264a 5e3a5a 785068');
 function block(x,y,w,h,s){for(var j=0;j<h;j++)for(var i=0;i<w;i++){var t=.62-i/w*.3+(hash((x+i)>>1,y+j,s)-.5)*.3;if(j==0)t+=.22;if(j==h-1)t=.08;if(i==0)t+=.1;b.set(x+i,y+j,ton(i>w*.68?Q:P,i>w*.68?t+.1:t,x+i,y+j,.3))}}
 for(var y=40;y<129;y++)for(var x=580;x<620;x++){var u=(x-598)/19,v=(y-64)/20;if(y>64||u*u+v*v<1)b.set(x,y,DARK[0])}
 // Pared de cueva con una grieta al cielo: la roca se enciende junto a la grieta y se pierde en lo oscuro.
 for(y=44;y<129;y++)for(x=580;x<618;x++){var u=(x-598)/19,v=(y-64)/20;if(y<64&&u*u+v*v>=1)continue;
  var cx=583+Math.sin((y-70)/9)*1.2,hw=5.6*Math.sqrt(Math.max(0,1-Math.pow((y-88)/15,2)))+(noise(y/2.2,3,24)-.5)*2.4,d=Math.hypot(Math.max(0,x-cx-hw),Math.max(0,Math.abs(y-88)-15)*.8);
  if(Math.abs(y-88)<15&&x<cx+hw){b.set(x,y,skyAt(x,y));continue}
  var n=noise((x-y*.45)/2.6,(y+x*.3)/6,25)*.65+noise(x/1.7,y/2.2,26)*.35,g=1-d/(9+noise(y/6,5,27)*7);
  b.set(x,y,d<1.3&&n>.3&&Math.abs(y-88)<16?RED[n>.55?4:3]:ton(ROOFC,g<0?(n-.5)*.5:g*.62+(n-.5)*.9,x,y,.5))}
 // Arco de dovelas.
 for(y=33;y<66;y++)for(x=568;x<626;x++){var dx=(x-597)/26,dy=(y-64)/29,r=Math.hypot(dx,dy);if(r>1||y>62||Math.hypot((x-597)/18,(y-64)/20)<1)continue;var a=Math.atan2(dy,dx)*4.6+20,f=a-Math.floor(a),t=.5+(1-r)*-.6-dx*.18+(hash(x>>1,y>>1,Math.floor(a))-.5)*.3;if(f<.12)t=.02;else if(f<.26)t+=.16;if(r>.95)t+=.16;b.set(x,y,ton(x<580?P:Q,x<580?t:t+.14,x,y,.3))}
 function post(x,k,s){block(x+1,57,11,8,s);block(x-1,65,16,3,s+1);block(x,68,14,4,s+2);for(var y=72;y<105;y++)for(var i=0;i<14;i++){if(k&&(i<2+noise(y/3,1,s)*5))continue;if(!k&&i==0&&hash(y>>1,2,s)>.4)continue;var g=i>1&&i<8&&((y%7==0)||(i%3==0&&hash(i,y>>2,s)>.35)),t=.66-i*.03+(hash(x+i,y,s)-.5)*.3-(g?.42:0);b.set(x+i,y,ton(i>9||k?Q:P,t,x+i,y,.3))}block(x-2,105,18,4,s+3);block(x-1,109,16,13,s+4);block(x-3,122,20,3,s+5);block(x-5,125,24,4,s+6)}
 post(567,0,3);post(617,1,13);
 // Estatua sentada.
 function S(x,y,w,h,s){block(x,y,w,h,s)}
 var T=pal('1e0e2a 382040 5a3a4e 7e5458 a07066 c49480');
 function oval(cx,cy,rx,ry,t,s){for(var y=Math.ceil(cy-ry);y<=cy+ry;y++)for(var x=Math.ceil(cx-rx);x<=cx+rx;x++){var u=(x-cx)/rx,v=(y-cy)/ry,q=u*u+v*v;if(q>1||y>111)continue;b.set(x,y,ton(T,q>.72?(u<.25?t+.32:t-.12):q>.5?t-.28:t-u*.2-v*.1+(hash(x,y,s)-.5)*.2,x,y,.3))}}
 oval(601,103,8.6,10.5,.5,31);oval(596,107,4.4,6.5,.55,33);oval(606.5,107,4.2,6.5,.4,34);oval(601,91.5,5.8,7.4,.55,32);oval(601,92,3.2,4,.6,35);oval(601,104,3.6,5.5,.55,36);
 b.rect(599,90,1,1,T[0]);b.rect(602,90,1,1,T[0]);b.rect(600,94,2,1,T[1]);[[598,99,603,103],[597,102,603,106],[597,109,605,109]].forEach(function(l){b.line(l[0],l[1],l[2],l[3],1,T[1])});b.line(604,99,599,104,1,T[4]);b.rect(599,107,4,1,T[4]);
 S(589,112,23,3,21);S(591,115,19,3,22);S(586,118,28,3,23);S(583,121,32,3,24);S(581,124,36,5,25);});

function cave(b,x0,x1,y0,y1,A,s){var E=pal('1c1030 4a1238 86183a c42c30 f0561e ff8e2a');for(var y=y0;y<y1;y++)for(var x=x0;x<x1;x++){
 var n=fbm(x/12,y/8,s,4),f=.5+(n-.5)*.95-(y-y0)/(y1-y0)*.1,c=null;if(Math.abs(n-.5)<.02)f-=.22;
 for(var i=0;i<A.length&&!c;i++){var a=A[i],u=(x-a[0])/a[1],v=(y1-y)/a[2],d=Math.pow(Math.abs(u),2.4)+Math.pow(v,2.4)+(fbm(x/5,y/5,s+7,2)-.5)*.22;if(d<.84)c=ton(E,(1-Math.hypot(u*1.2,v*1.02))*1.05,x,y,.8);else if(d<1)c=WALL[0];else if(d<1.28)f+=.22}
 b.set(x,y,c||ton(WALL,f,x,y,.45))}}
function crack(b,x,y,s){for(var j=0;j<15;j++){b.set(x-1,y,EDGE[0]);b.set(x+1,y,EDGE[0]);b.set(x,y,j>3&&j<11?EDGE[3]:EDGE[1]);y++;x+=(Math.floor(j/4)%2?1:-1)*(hash(j,1,s)>.35?1:0)}}
function pillar(b,cx,y0,y1,w,s){for(var y=y0;y<y1;y++)for(var x=cx-w;x<cx+w;x++){var t=(y-y0)/(y1-y0),k=w/2*(.68+.5*Math.pow(2*t-1,2))+(fbm(y/5,s,s,3)-.5)*5,u=(x-cx)/k;if(Math.abs(u)>1)continue;var n=fbm(x/7,y/5,s+2,4),f=.6-u*u*.3-u*.2+(n-.5)*.9;if(Math.abs(n-.5)<.03)f-=.3;b.set(x,y,u>.8?EDGE[hash(x,y>>1,s)>.4?1:0]:u<-.84?STONE[0]:ton(STONE,f,x,y,.35))}}
function spikes(b,x0,x1,y,s,big){var x=x0,i=0,H=[];while(x<x1){var w=5+Math.floor(hash(i,1,s)*11),h=[2,4,7,11,8][Math.floor(hash(i,2,s)*5)],p=.35+hash(i,3,s)*.3;for(var k=0;k<w;k++){var t=k/w;H[x+k]=3+h*(big||1)*Math.pow(t<p?t/p:(1-t)/(1-p),1.25)}x+=w;i++}
 for(x=x0;x<x1;x++)for(var v=0;v<H[x];v++)b.set(x,y+v,v>=H[x]-1?EDGE[hash(x>>1,s,4)>.35?1:0]:ton(STONE,.42-v*.03+(fbm(x/6,(y+v)/4,s,3)-.5)*.7,x,y+v,.35))}
draw('cuevas',function(b){cave(b,0,282,266,332,[[52,38,50],[196,46,52]],301);cave(b,468,640,136,205,[[522,34,51],[606,36,51]],331);
 // Borde de roca por donde se desborda el mar de lava.
 for(var x=106;x<136;x++){var e=Math.min(x-106,135-x),lip=265+(e<2?-1:0)+Math.round(noise(x/3,1,64));for(var y=lip;y<272;y++)b.set(x,y,y==lip?STONE[4]:y==lip+1?STONE[3]:ton(STONE,.4-(y-lip)*.03+(fbm(x/5,y/3,65,3)-.5)*.6,x,y,.35))}
 crack(b,15,285,5);crack(b,144,287,6);crack(b,256,286,7);crack(b,565,160,8);
 pillar(b,277,266,332,24,53);pillar(b,470,136,205,26,51)});
var FLOORS=[[0,106,261,0,1],[136,290,261,1,1],[331,395,265,1,1],[427,640,205,1,0],[340,640,129,1,0],[0,640,332,0,0]];
draw('pisos',function(b){FLOORS.slice(0,5).forEach(function(p,k){for(var y=p[2];y<p[2]+8;y++)for(var x=p[0]+(p[3]?1:0);x<p[1]-(p[4]?1:0);x++)b.set(x,y,ton(STONE,.36+(fbm(x/6,y/3,60+k,3)-.5)*.6-((x+k*7)%27==0?.3:0),x,y,.35))});
 spikes(b,0,106,269,71);spikes(b,136,288,269,72);spikes(b,462,640,137,74);spikes(b,342,464,136,76,1.5);spikes(b,429,640,212,75,1.4);spikes(b,333,394,272,79,1.2);
 for(var y=332;y<360;y++)for(var x=0;x<640;x++){var row=y<346?0:1,q=(x+row*11+Math.floor(hash(row,1,9)*20))%24,n=fbm(x/8,y/5.5,78,4),f=.86-(y-332)/28*.42+(n-.5)*.75;if(Math.abs(n-.5)<.025)f-=.3;if(q==0||y==346)f-=.36;if(q==1||y==347)f+=.13;b.set(x,y,y<338?STONE[0]:ton(STONE,f,x,y,.35))}});
// Contorno verde de cada superficie que se pisa: [x0,x1,y,cierra a la izquierda,cierra a la derecha].
draw('contorno',function(b){var G=pal('c4ff6e 54dc48 1e8c46 0e3e2c');FLOORS.forEach(function(p,n){for(var x=p[0];x<p[1];x++){var a=p[3]&&x-p[0]<2,z=p[4]&&p[1]-1-x<2,h=1+Math.floor(hash(x>>2,n,6)*2.4);b.set(x,p[2],G[0]);b.set(x,p[2]+1,G[1]);for(var y=2;y<2+h;y++)b.set(x,p[2]+y,G[2]);b.set(x,p[2]+2+h,G[3]);
 if(a||z)for(y=1;y<7;y++)b.set(x,p[2]+y,(p[3]&&x==p[0])||(p[4]&&x==p[1]-1)?G[1]:G[2])}})});
spr.saveAs(OUT,true);
