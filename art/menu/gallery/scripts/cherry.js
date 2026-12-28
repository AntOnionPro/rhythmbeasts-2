// capas: cielo luna nubes bestia montes niebla-lejos templo risco cascadas puente flores arbol niebla-cerca agua suelo torii farol bambu petalos brillo-ojos brillo-zarpazos brillo-farol brillo-luna brillo-agua brillo-petalos 
// Fondo de menú: el escenario de cerezos después de que algo pasara por ahí. 640x360.
var SX=232,SY=166,MR=82,HOR=262;
function outline(b,c){var L=[];for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(!b.has(x,y)&&(b.has(x-1,y)||b.has(x+1,y)||b.has(x,y-1)||b.has(x,y+1)))L.push([x,y]);L.forEach(function(p){b.set(p[0],p[1],c)})}
var NIGHT=pal('0c0a1e 141230 1e1a40 2c2452 3e3066 543f78 6e5288 8c6a98 ae88a8 d0aab8');
var FOG=pal('241e46 342a5a 48396e 5f4c82 7c6496 9c80a8 c0a0ba e2c6d0');
draw('cielo',function(b){for(var y=0;y<332;y++)for(var x=0;x<W;x++){var r=Math.hypot(x-SX,(y-SY)*1.15),wx=(fbm(x/60,y/40,3,3)-.5)*70,n=fbm((x+wx)/64,(y+x*.16)/17,5,5),d=noise((x+y)/6,y/2.6,7);
  b.set(x,y,ton(NIGHT,.74-Math.pow(r/470,.55)*.86+(n-.5)*.78+(d-.5)*.07+clamp((y-190)/140,0,1)*.16))}clean(b,2);
 for(var i=0;i<46;i++){x=hash(i,1,8)*W|0;y=hash(i,2,8)*150|0;if(Math.hypot(x-SX,y-SY)>MR+26)b.set(x,y,NIGHT[i%4?7:9])}});
var MOON=pal('7a2a62 a23e78 c4588e de7aa6 f09ec0 fac2d6 ffe2ea fff4f4');
draw('luna',function(b){for(var y=SY-MR-9;y<=SY+MR+9;y++)for(var x=SX-MR-9;x<=SX+MR+9;x++){var dx=x-SX,dy=y-SY,r=Math.hypot(dx,dy);if(r>MR){var g=r-MR+(noise(x/4,y/4,9)-.5)*3;if(g<3)b.set(x,y,NIGHT[8]);else if(g<6.5)b.set(x,y,NIGHT[7]);continue}
  // Mares de la luna, y más clara hacia abajo a la izquierda.
  var q=r/MR,n=fbm((x+(noise(x/14,y/14,11)-.5)*16)/24,(y+(noise(x/14,y/14,12)-.5)*16)/17,13,5),t=.74-(dx*.5-dy*.5)/MR*.26-Math.pow(q,5)*.22+(n>.53?-.26:n>.47?-.1:.06)+(noise(x/3,y/3,14)-.5)*.1;b.set(x,y,ton(MOON,t))}
 [[-30,-24,9],[22,18,12],[-8,40,7],[38,-34,8],[-48,16,6],[6,-52,5]].forEach(function(c,k){for(var y=-c[2];y<=c[2];y++)for(var x=-c[2];x<=c[2];x++){var r=Math.hypot(x,y*1.15)/c[2];if(r<1&&r>.72)b.set(SX+c[0]+x,SY+c[1]+y,MOON[x+y<0?3:6]);else if(r<=.72)b.set(SX+c[0]+x,SY+c[1]+y,MOON[4])}});clean(b,1)});
// Nubes de tormenta alargadas que cruzan la luna.
draw('nubes',function(b){[[120,112,120,11,.03,21],[330,96,110,14,-.08,22],[300,196,100,9,-.03,23],[520,90,120,18,-.12,24],[60,176,110,13,.06,25],[600,150,90,14,.05,26],[190,222,130,10,0,27]].forEach(function(c){for(var y=c[1]-60;y<c[1]+60;y++)for(var x=Math.floor(c[0]-c[2]*1.3);x<c[0]+c[2]*1.3;x++){
   function f(X,Y){var u=(X-c[0])/c[2],v=(Y-c[1]-u*c[2]*c[4])/c[3];return 1-u*u-v*v+(fbm(X/22,Y/6,c[5],4)-.5)*2.7}var w=f(x,y);if(w<.45)continue;var lx=x<SX?2:-2,ly=y<SY?2:-2,near=clamp(1-Math.hypot(x-SX,y-SY)/190,0,1),e=f(x+lx,y+ly)<.45;
   b.set(x,y,e?(near>.3?FOG[7]:FOG[5]):ton(FOG,.1+near*.34+(w<.8?.12:0)+(fbm(x/9,y/4,c[5]+7,3)-.5)*.5))}});clean(b,2)});

var BEAST=pal('17143a 1f1b46 2a2454 362e62 463a70'),FARM=pal('1c1a40 28244e 38305e 4c4070 665484 8a709a');
// El monte del fondo: dos picos y un lomo. En lo oscuro se ve que no es un monte.
var BACK=[[392,262],[410,226],[424,196],[440,172],[454,158],[464,150],[470,136],[475,120],[479,110],[485,121],[492,134],[502,140],[518,141],[530,136],[538,122],[545,109],[549,119],[553,135],[560,150],[574,158],[592,164],[612,176],[650,186],[650,262]];
draw('bestia',function(b){rock(b,mask(rough(BACK,31,2)),BEAST,32,{sx:6,sy:9,base:.34,depth:7,rim:.5,amp:.6})});
draw('montes',function(b){
 rock(b,mask(rough([[-9,150],[14,142],[30,150],[46,166],[60,178],[82,190],[104,208],[126,216],[150,232],[300,240],[330,226],[352,206],[372,196],[392,200],[420,214],[452,206],[480,192],[510,186],[540,196],[580,190],[650,172],[650,345],[-9,345]],35,3)),FARM,36,{sx:7,sy:12,base:.3,depth:9,rim:.55,amp:.72,lean:.4});
 // La pagoda lejana, sin punta.
 var X=352,A=FARM;for(var i=0;i<4;i++){var yy=172+i*9,w=7+i*2.6;if(i>0||true){for(var v=0;v<3;v++)for(var x=Math.round(X-w*(.4+v*.3));x<=X+w*(.4+v*.3);x++)if(!(i==0&&x>X+1))b.set(x,yy+v,A[v==2?0:x<X?3:1]);for(v=3;v<9;v++)for(x=Math.round(X-w*.5);x<=X+w*.5;x++)if(!(i<2&&x>X+w*.1+v%3))b.set(x,yy+v,A[x<X-w*.2?2:1])}}});
function mist(b,y0,h,s,den,x0,x1,p){for(var y=y0-h*2;y<y0+h;y++)for(var x=x0||0;x<(x1||W);x++){var v=(y-y0)/h,n=fbm((x+(noise(x/20,y/9,s+2)-.5)*18)/40,y/8,s,5),t=n*1.5-.52+den-Math.abs(v)*.42;if(t<.12)continue;var near=clamp(1-Math.abs(x-SX)/300,0,1);var up=fbm((x+(noise(x/20,(y-2)/9,s+2)-.5)*18)/40,(y-2)/8,s,5)*1.5-.52+den-Math.abs((y-2-y0)/h)*.42;b.set(x,y,ton(p||FOG,.18+near*.3+t*.42+(up<.12?.2:0)))}clean(b,2)}
draw('niebla-lejos',function(b){mist(b,232,20,41,.34);mist(b,250,16,43,.46);mist(b,284,20,44,.36)});

// Piedra partida en caras planas, con grietas negras. La luna enciende las orillas.
var STONE=pal('05060e 0c0e1c 141830 1e2442 2c3458 40487a 6a639a a884b4 e0b4cc');
function facets(b,m,cw,ch,s,o){o=o||{};var D=o.depth||10,lean=o.lean===undefined?.75:o.lean;
 function cell(gx,gy,S){var i=Math.floor(gx),j=Math.floor(gy),a=9,c=9,R=[0,0,0,0];for(var v=-1;v<2;v++)for(var u=-1;u<2;u++){var px=i+u+hash(i+u,j+v,S),py=j+v+hash(i+u,j+v,S+1),dx=gx-px,dy=gy-py,d=Math.max(Math.abs(dx+dy*.35),Math.abs(dy-dx*.35)*.95);if(d<a){c=a;a=d;R=[dx,dy,hash(i+u,j+v,S+2),0]}else if(d<c)c=d}R[3]=c-a;return R}
 for(var y=0;y<H;y++)for(var x=0;x<W;x++){if(!m[y*W+x])continue;var w=(noise(x/12,y/12,s+7)-.5)*7,X=x+w,Y=y+w*.6,A=cell(X/cw,(Y-X*lean*.5)/ch,s),B=cell((X+Y*.5)/(cw*.42),(Y-X*lean*.7)/(ch*.34),s+20);
  var ax=SX-x,ay=SY-y,al=Math.hypot(ax,ay)||1;ax/=al;ay/=al;var k,dd=D;for(k=1;k<D;k++)if(!at(m,x+ax*k,y+ay*k)){dd=k;break}
  var far=clamp(1-Math.hypot(x-SX,y-SY)/330,0,1),t=(o.base||.17)+(A[0]*ax+A[1]*ay)*.3+(A[2]-.5)*.16+(B[2]-.5)*.15+(B[0]*ax+B[1]*ay)*.1+far*.09;
  if(A[3]<.05)t=.02;else if(A[3]<.1&&A[0]*ax+A[1]*ay>0)t+=.16;else if(B[3]<.05)t-=.09;
  if(dd<D)t+=(1-(dd-1)/(D-1))*(.22+noise(x/5,y/3,s+6)*.62)*(.35+far*.75);b.set(x,y,ton(STONE,t))}clean(b,1)}
// El mismo zarpazo cruza el templo y el risco.
var CLAWS=[[372,122,298],[389,116,312],[406,119,306],[422,128,290]],SLOPE=.36;
function claw(x,y){for(var k=0;k<4;k++){var c=CLAWS[k];if(y<c[1]||y>c[2])continue;var t=(y-c[1])/(c[2]-c[1]),w=4.6*Math.pow(Math.sin(Math.PI*Math.pow(t,.8)),.7)+(noise(y/4,k,51)-.5)*1.6,d=x-(c[0]-(y-c[1])*SLOPE+(noise(y/9,k,52)-.5)*3);if(Math.abs(d)<w)return [d/w,k,t]}return null}

var WOOD=pal('140c18 2a1824 44282e 623c3a 86584c b48268'),TILE=pal('0e1428 182442 24385e 34547e 5478a0 90a4c8'),INK=hex('0a0818');
draw('templo',function(b){
 function post(x,y,w,h,s,cut){for(var j=0;j<h;j++)for(var i=0;i<w;i++){if(cut&&j<cut*hash(i,s,4))continue;var t=.66-i/w*.55+(noise((x+i)/1.2,(y+j)/9,s)-.5)*.5;b.set(x+i,y+j,ton(WOOD,t))}}
 function beam(x,y,w,h,s){for(var j=0;j<h;j++)for(var i=0;i<w;i++)b.set(x+i,y+j,ton(WOOD,.6-j/h*.4+(noise((x+i)/10,y+j,s)-.5)*.5))}
 // Interior negro y pared de papel rota.
 for(var y=168;y<212;y++)for(var x=330;x<402;x++)b.set(x,y,y<172?WOOD[0]:hex(hash(x>>2,y>>2,61)>.8?'140e22':'0c0a18'));
 for(y=172;y<206;y++)for(x=334;x<368;x++){var q=(x-334)%11==0||(y-172)%11==0,h=fbm(x/8,y/8,62,3);if(h>.56-(x-334)*.003&&!q)continue;if(q&&h>.63)continue;b.set(x,y,q?WOOD[1]:hex(['8a6a72','6a4e62','a8848a'][Math.floor(h*4.4)%3]))}
 [[326,168,6,46,1,0],[350,170,4,43,2,0],[370,168,6,46,3,0],[396,186,6,28,4,12],[424,196,6,18,5,12]].forEach(function(p){post.apply(null,p)});
 beam(318,208,118,7,6);beam(322,164,60,5,7);
 // Tejado: f dibuja la mitad sana y la que se cayó, girada.
 function roof(cx,y0,y1,top,low,ang,ox,oy,from,to,s){var ca=Math.cos(ang),sa=Math.sin(ang);for(var y=60;y<230;y++)for(var x=290;x<480;x++){var dx=x-cx-ox,dy=y-y0-oy,X=dx*ca+dy*sa,Y=-dx*sa+dy*ca,v=Y/(y1-y0);if(X<from+(hash(y>>1,s,3)-.5)*9||X>to+(hash(y>>1,s,4)-.5)*11)continue;var lim=top+(low-top)*Math.pow(clamp(v,0,1),1.5);var lift=5*Math.pow(Math.abs(X)/low,4);v=(Y+lift)/(y1-y0);if(v<-.12||v>1||Math.abs(X)>lim)continue;
   if(v<0){b.set(x,y,TILE[v<-.07?5:2]);continue}var col=X/4.2,f=col-Math.floor(col),t=.6-Math.abs(f-.35)*.85-v*.12+(hash(Math.floor(col),Math.floor(v*5),s)-.5)*.3-(X>0?.1:0);if(f>.8)t=.03;if((v*5)%1<.16)t-=.2;if(hash(Math.floor(col),Math.floor(v*5),s+1)>.93)t=0;if(v>.9)t=f>.8?.02:.74;b.set(x,y,ton(TILE,t))}}
 roof(374,136,166,24,66,0,0,0,-70,14,71);          // mitad izquierda en pie
 roof(374,136,166,24,66,.52,22,22,8,70,72);         // mitad derecha caída
 // Vigas al aire.
 [[386,146,402,138],[388,156,408,152],[380,138,392,128]].forEach(function(l){b.line(l[0],l[1],l[2],l[3],3,WOOD[1]);b.line(l[0],l[1]-1,l[2],l[3]-1,1,WOOD[4])});
 outline(b,INK);
 for(y=100;y<216;y++)for(x=300;x<470;x++){var c=claw(x,y);if(c&&b.has(x,y)){if(Math.abs(c[0])>.72)b.set(x,y,hex(c[0]<0?'1a1020':'b48268'));else b.erase(x,y)}}});

var CRAG=[[84,370],[92,334],[104,306],[112,284],[126,268],[134,250],[150,240],[160,228],[176,224],[190,218],[214,217],[232,220],[246,230],[258,243],[298,243],[306,230],[314,218],[322,214],[440,214],[462,212],[484,220],[500,214],[528,206],[556,196],[590,186],[650,176],[650,370]];
var CRAGM=mask(rough(CRAG,81,2.4));
draw('risco',function(b){facets(b,CRAGM,30,34,82,{depth:12});
 // Peñascos sueltos del derrumbe.
 [[446,210,9,6],[462,208,5,4],[312,214,6,4],[330,212,4,3]].forEach(function(p,k){for(var y=-p[3];y<=p[3];y++)for(var x=-p[2];x<=p[2];x++)if(Math.pow(Math.abs(x/p[2]),1.7)+Math.pow(Math.abs(y/p[3]),1.7)<1)b.set(p[0]+x,p[1]+y,STONE[clamp(Math.round(3-y/p[3]*2-x/p[2]*1.4+hash(x>>1,y>>1,k)*1.4),0,7)])});
 // Tejas caídas.
 for(var i=0;i<34;i++){var x=402+hash(i,1,83)*66,y=208+hash(i,2,83)*10;b.rect(x,y,3,2,TILE[1+i%4])}
 for(y=210;y<330;y++)for(x=280;x<430;x++){var c=claw(x,y);if(!c||!b.has(x,y))continue;var a=Math.abs(c[0]);b.set(x,y,c[0]>.62?STONE[6]:c[0]<-.7?STONE[1]:a<.2&&hash(x,y>>1,53)>.25?hex('ff7ab8'):a<.42?hex('b02a74'):hex('3a0c34'))}
 // Musgo del escenario, ya casi seco.
 var G=pal('16302c 28584a 4a8a5c 8ab86a');for(x=150;x<470;x++){if(x>250&&x<304)continue;for(y=200;y<250;y++)if(b.has(x,y))break;if(noise(x/9,2,84)<.42)continue;var h=1+Math.floor(hash(x>>1,1,85)*3);for(var v=0;v<h;v++)b.set(x,y+v,G[clamp(3-v,0,3)])}});
draw('puente',function(b){function plank(x,y,a,l,w,k){for(var i=0;i<l;i++)for(var q=0;q<w;q++)b.set(Math.round(x+Math.cos(a)*i-Math.sin(a)*q),Math.round(y+Math.sin(a)*i+Math.cos(a)*q),WOOD[clamp((q==0?5:q<w-1?3:1)-(k||0)-(hash(i>>2,q,l)>.7?1:0),0,5)])}
 plank(236,222,.05,26,4);plank(258,223,.5,15,4);plank(266,231,1.25,12,3,1);plank(330,212,Math.PI-.08,24,4);plank(308,217,Math.PI-.75,11,4);
 [[240,14,0],[251,12,.12],[312,13,-.1],[323,14,.06]].forEach(function(p){plank(p[0],222,-1.57+p[2],p[1],3)});plank(238,212,.12,17,2);plank(326,206,Math.PI-.02,16,2);
 [[262,238,9],[304,228,12],[270,240,6]].forEach(function(p){b.line(p[0],p[1]-6,p[0]+1,p[1]+p[2]-6,1,WOOD[4])});outline(b,INK)});
var WATER=pal('2a3268 46529a 6c7cc0 9ea8de ccccf2 f4ecff');
draw('cascadas',function(b){function fall(x0,x1,y0,y1,spread,s){for(var y=y0;y<y1;y++){var d=(y-y0)/(y1-y0),l=x0-spread*Math.pow(d,1.6)+(noise(y/7,1,s)-.5)*3,r=x1+spread*Math.pow(d,1.6)+(noise(y/7,2,s)-.5)*3;for(var x=Math.floor(l);x<=r;x++){var u=(x-l)/(r-l),n=noise(u*(x1-x0)*.55,y/26,s+3)*.6+noise(u*(x1-x0)*1.1,y/12,s+4)*.4;if(n<.27)continue;b.set(x,y,ton(WATER,n*1.15-.12+(y-y0<4?.25:0)-d*.08))}}}
 fall(262,296,242,326,10,91);fall(150,158,262,322,2,93);clean(b,1)});

// Cerezo torcido: la mitad derecha quedó seca y partida.
var BARK=pal('06050c 120c18 22141f 3c222e 6a3a48'),TIPS=[];
function limb(b,x,y,a,len,r,dep,s,live){var n=Math.ceil(len),cx=x,cy=y,A=a;for(var i=0;i<n;i++){var R=r*(1-i/n*.42);A+=(noise(i/5,s,101)-.5)*.34;cx+=Math.cos(A);cy+=Math.sin(A);for(var u=-R;u<=R;u+=.6)for(var v=-R;v<=R;v+=.6)if(u*u+v*v<=R*R+.1)b.set(Math.round(cx+u),Math.round(cy+v),BARK[clamp(Math.round(1.2-(u+v)/Math.max(R,1)*.5*(R>1.6?2.4:.6)+(hash(Math.round(cx+u),Math.round(cy+v)>>1,s)-.5)*1.5),0,R>1.6?4:2)]);
  if(dep>0&&i>n*.25&&hash(i,s,102)>.86)limb(b,cx,cy,A+(hash(i,s,103)>.5?1:-1)*(.5+hash(i,s,104)*.6),len*(.32+hash(i,s,105)*.3),R*.55,dep-1,s*3+i,live);if(live&&R<2.2&&i%5==0)TIPS.push([cx,cy,R])}
 if(dep>0){limb(b,cx,cy,A-.42,len*.62,r*.55,dep-1,s*2+1,live);limb(b,cx,cy,A+.38,len*.58,r*.5,dep-1,s*2+2,live)}else if(live)TIPS.push([cx,cy,.4])}
draw('arbol',function(b){
 [[196,220,-1.62,16,9,7],[193,206,-1.95,14,8,8],[188,194,-1.35,12,7.4,9]].forEach(function(p){limb(b,p[0],p[1],p[2],p[3],p[4],0,p[5],false)});
 [[186,222,2.7,16,4],[206,222,.35,20,4.4],[200,222,.9,12,4]].forEach(function(p,i){limb(b,p[0],p[1],p[2],p[3],p[4],0,20+i,false)});
 limb(b,190,186,-2.7,50,5,3,31,true);limb(b,190,184,-1.95,42,4.6,3,33,true);limb(b,176,178,-3.35,40,3.2,2,35,true);limb(b,192,176,-1.2,26,2.8,1,37,false);
 // La rama derecha está arrancada: astillas claras y un resto que cuelga.
 limb(b,191,186,-.72,26,6,0,41,false);[[207,166,3],[210,165,6],[213,167,4],[205,168,2]].forEach(function(p){b.line(p[0],p[1],p[0]+2,p[1]-p[2],1,hex('b48268'))});
 limb(b,206,172,-.15,44,2.8,2,43,true);limb(b,232,176,1.3,22,1.6,1,45,false)});
var PINKS=pal('3c0e34 6a1a4c 98285f c43f7c e868a0 fa9cc0 ffd0e0');
draw('flores',function(b){var z=new Float32Array(W*H),t=new Float32Array(W*H);TIPS.forEach(function(p,k){var far=Math.hypot(p[0]-192,p[1]-190);if(p[2]>1.3||far<26||noise(p[0]/15,p[1]/11,111)<(p[0]>200?.62:.47)||hash(k,1,110)<.3)return;var n=1+Math.floor(hash(k,2,111)*2);for(var i=0;i<n;i++){var cx=p[0]+(hash(k,i,112)-.5)*13,cy=p[1]+(hash(k,i,113)-.5)*8+1,rx=2.4+hash(k,i,114)*4.4,ry=rx*.56;for(var y=Math.floor(cy-ry-2);y<=cy+ry+2;y++)for(var x=Math.floor(cx-rx-2);x<=cx+rx+2;x++){if(x<0||y<0||x>=W||y>=H)continue;var q=Math.pow((x-cx)/rx,2)+Math.pow((y-cy)/ry,2)+(noise(x/1.7,y/1.7,115)-.5)*1.5;if(q>1)continue;var j=y*W+x,h=1+hash(k,i,116);if(h>z[j]){z[j]=h;t[j]=.46-(y-cy)/ry*.2+(x-cx)/rx*.1+(hash(k,i,117)-.5)*.42}}}});
 for(var j=0;j<z.length;j++)if(z[j])b.set(j%W,j/W|0,ton(PINKS,t[j]+(hash(j%W>>1,(j/W|0)>>1,118)-.5)*.22))});
draw('niebla-cerca',function(b){mist(b,316,15,121,.2);mist(b,328,10,123,.3)});

// Poza negra con la luna rota en el agua.
draw('agua',function(b){var P=pal('080a1c 0e1230 182048 28326a 46488a 8a5a9c d07aac f8b0cc');for(var y=326;y<H;y++)for(var x=90;x<W;x++){var r=(y-326)/34,n=runs(x/(10+r*12)+hash(y,1,131)*9,y)*.6+runs(x/(5+r*6)+hash(y,2,131)*9,y+90)*.4,m=Math.exp(-Math.pow((x-SX+8)/(26+r*34),2));b.set(x,y,ton(P,.2+(n-.5)*.42+m*(n>.42?.62:.1)-r*.05))}
 for(var i=0;i<70;i++){x=100+hash(i,1,132)*340;y=329+Math.pow(hash(i,2,132),1.2)*30;b.rect(x,y,1+(i%3),1,PINKS[3+i%3])}clean(b,0)});

function red(b,x0,y0,x1,y1,w,s){var R=pal('2a0c1c 561626 8a2430 bc3c3c e0685a'),n=Math.ceil(Math.hypot(x1-x0,y1-y0))*2,dx=(x1-x0),dy=(y1-y0),l=Math.hypot(dx,dy),px=-dy/l,py=dx/l;for(var i=0;i<=n;i++)for(var q=-w/2;q<=w/2;q+=.5){var x=Math.round(x0+dx*i/n+px*q),y=Math.round(y0+dy*i/n+py*q),u=q/(w/2)*(px>0||py<0?1:-1);b.set(x,y,ton(R,.5+u*.36+(noise(x/1.6,y/8,s)-.5)*.55))}}
draw('suelo',function(b){facets(b,mask(rough([[-9,370],[-9,292],[20,290],[52,296],[84,300],[112,306],[130,318],[148,330],[168,344],[176,370]],141,2)),26,20,142,{depth:8,base:.14});
 facets(b,mask(rough([[380,370],[396,352],[424,346],[452,338],[500,332],[560,328],[650,322],[650,370]],143,2)),30,20,144,{depth:7,base:.1});
 var G=pal('16302c 28584a 4a8a5c 8ab86a');for(var x=0;x<150;x++){for(var y=280;y<H;y++)if(b.has(x,y))break;if(noise(x/8,2,145)<.36)continue;var h=1+Math.floor(hash(x>>1,1,146)*3.4);for(var v=0;v<h;v++)b.set(x,y+v,G[clamp(3-v,0,3)])}});
draw('torii',function(b){
 red(b,40,296,43,196,8,151);red(b,98,304,95,252,8,152);                      // el poste derecho está quebrado
 for(var i=0;i<8;i++)b.line(91+i,252+hash(i,1,153)*3,91+i,247-hash(i,2,153)*7,1,hex(i%2?'e0685a':'8a5a4a'));
 red(b,26,214,72,221,6,154);red(b,16,197,60,203,8,155);red(b,60,203,86,226,8,156);    // el dintel se dobla y cae
 b.line(13,192,60,198,3,TILE[2]);b.line(13,191,60,197,1,TILE[5]);b.line(60,198,90,224,3,TILE[2]);b.line(60,197,90,223,1,TILE[4]);
 red(b,104,310,134,318,7,157);                                                 // un trozo en el suelo
 [[34,293,14,6],[90,301,15,6]].forEach(function(p){b.rect(p[0],p[1],p[2],p[3],STONE[2]);b.rect(p[0],p[1],p[2],1,STONE[5])});outline(b,INK)});
function lantern(b,cx,cy){var C=pal('8a3024 d0602c f8a040 ffd070 fff4c0');b.line(cx,cy-20,cx,cy-8,1,INK);for(var y=-7;y<=7;y++){var hw=5*Math.pow(1-Math.pow(Math.abs(y)/8,3),.5);for(var x=Math.round(-hw);x<=hw;x++)b.set(cx+x,cy+y,ton(C,.95-x*x/25*.5-Math.abs(y)/7*.25-((y+7)%4==3?.2:0)))}b.rect(cx-3,cy-8,7,2,WOOD[1]);b.rect(cx-3,cy+7,7,2,WOOD[1])}
draw('farol',function(b){lantern(b,64,247);
 // Farol de piedra caído.
 for(var i=0;i<9;i++)b.rect(112+i,311-Math.round(i*.9),1,Math.round(i*1.8)+1,STONE[i<3?7:i<6?6:4]);b.rect(121,307,8,9,STONE[4]);b.rect(121,307,8,1,STONE[7]);b.rect(123,309,4,4,STONE[0]);b.rect(129,305,2,12,STONE[6]);b.rect(133,310,9,4,STONE[4]);b.rect(133,310,9,1,STONE[7]);b.rect(142,307,3,9,STONE[5]);b.rect(142,307,3,1,STONE[7]);outline(b,INK)});

// Bambú tronchado: todos los cortes siguen la misma línea, como si algo enorme hubiera pasado.
draw('bambu',function(b){var C=pal('081418 0e2424 183a36 28584a 4a8064 86ac84');function stalk(x0,ybase,ytop,w,lean,s){var g=17+hash(s,1,161)*7;for(var y=Math.round(ytop);y<ybase;y++){var cx=x0+lean*Math.pow((ybase-y)/200,1.5)*40;for(var i=0;i<w;i++){if(y<ytop+Math.abs(i-(s%2?0:w-1))*2.6)continue;var q=(y+s*7)%g,t=.56-i/w*.5+(noise(s,y/9,162)-.5)*.2;if(x0>320)t=.56-(w-1-i)/w*-.0-i/w*.42;if(q<1)t=.02;else if(q<2)t+=.2;b.set(Math.round(cx)+i,y,ton(C,t))}}
  if(hash(s,2,161)>.45){ // El resto cuelga doblado.
   var a=(x0>320?-1:1)*(.7+hash(s,3,161)*.5),X=x0+lean*Math.pow((ybase-ytop)/200,1.5)*40+w/2,l=16+hash(s,4,161)*28;for(i=0;i<l;i++)for(var k=0;k<w-1;k++)b.set(Math.round(X+Math.sin(a)*i+k*.7),Math.round(ytop+2+Math.cos(a)*i-k*.6),C[i%13==0?0:clamp(4-k,1,4)])}}
 for(var i=0;i<14;i++)stalk(556+i*6.6+hash(i,5,161)*3,prof(CRAG,556+i*6.6)+4+hash(i,4,160)*7,150-i*7.6+hash(i,6,161)*14,3+i%3,-.25,i);
 for(i=0;i<5;i++)stalk(-2+i*6,296,186+i*13+hash(i,7,161)*8,3+i%3,.12,i+30);
 outline(b,INK);for(i=0;i<26;i++){var x=560+hash(i,8,161)*80,y=120+hash(i,9,161)*70,a=.5+hash(i,10,161)*2;b.line(x,y,x+Math.cos(a)*9,y+Math.sin(a)*8,1,C[2+i%3])}});
var PET=[];for(var i=0;i<80;i++)PET.push([hash(i,1,171)*W|0,(84+hash(i,2,171)*262)|0,hash(i,3,171)]);
draw('petalos',function(b){PET.forEach(function(e){b.set(e[0],e[1],PINKS[e[2]>.7?6:e[2]>.3?5:4]);if(e[2]>.45)b.set(e[0]+1,e[1]+(e[2]>.75?1:0),PINKS[4])})});

// Lo que se ve en lo oscuro.
function px(name){for(var i=0;i<spr.layerCount;i++)if(spr.layer(i).name==name)return spr.layer(i).cel(0).image.getImageData()}
var OVER=['templo','risco','suelo','torii','bambu','montes','arbol','puente','flores'].map(px);function cov(x,y){var i=(y*W+x)*4+3;return OVER.some(function(d){return d[i]>0})}
draw('brillo-ojos',function(b){[[495,-1],[529,1]].forEach(function(e){for(var Y=-9;Y<=9;Y++)for(var Z=-13;Z<=13;Z++){var x=Z/1.35,y=Y/1.35,X=x*e[1],up=-4.2+(-X+10)*.34-1.5,lo=4-Math.pow(X/9.4,2)*4.2;if(y<up||y>lo||Math.abs(x)>9)continue;var c=Math.abs(X-.5)<1.2-Math.abs(y)*.12?'2a0620':Math.hypot(x,y*1.5)<4.5?'ffd6ea':Math.hypot(x,y*1.2)<7.2?'ff6ab0':'c02a78';b.set(e[0]+Z,152+Y,hex(c))}})});
draw('brillo-zarpazos',function(b){for(var y=214;y<330;y++)for(var x=280;x<430;x++){var c=claw(x,y);if(c&&CRAGM[y*W+x]&&Math.abs(c[0])<.5)b.set(x,y,hex(Math.abs(c[0])<.22?'ff9acc':'c8307e'))}});
draw('brillo-farol',function(b){lantern(b,64,247)});
draw('brillo-luna',function(b){for(var y=SY-MR-1;y<=SY+MR;y++)for(var x=SX-MR-1;x<=SX+MR;x++){var r=Math.hypot(x-SX,y-SY),q=Math.hypot(x-SX-7,y-SY+7);if(r<=MR&&q>MR-1.5&&!cov(x,y))b.set(x,y,MOON[q>MR+2?5:3])}});
draw('brillo-agua',function(b){var d=px('agua'),o=px('suelo');for(var y=326;y<H;y++)for(var x=90;x<470;x++){var i=(y*W+x)*4;if(!o[i+3]&&d[i]>190&&d[i+1]<200)b.set(x,y,[d[i]*.8,d[i+1]*.7,d[i+2]*.85])}});
draw('brillo-petalos',function(b){PET.forEach(function(e){b.set(e[0],e[1],PINKS[e[2]>.5?5:4])})});
spr.saveAs(OUT,true);
