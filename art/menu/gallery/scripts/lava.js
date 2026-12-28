// capas: cielo sol nubes-altas cumulos horizonte acueducto volcan mar rocas ladera santuario suelo musgo techo brasas brillo-volcan brillo-mar brillo-grietas brillo-musgo brillo-brasas 
// Fondo de menú: el escenario de lava visto desde dentro de la cueva, al atardecer. 640x360.
var SX=318,SY=214,HOR=224;
function ton(p,t){return p[clamp(Math.floor(clamp(t,0,.999)*p.length),0,p.length-1)]}
function mask(P){var m=new Uint8Array(W*H);poly({set:function(){}},P,function(x,y){if(x>=0&&y>=0&&x<W&&y<H)m[y*W+x]=1;return null});return m}
function join(a,b){for(var i=0;i<a.length;i++)if(b[i])a[i]=1;return a}
function at(m,x,y){x=Math.round(x);y=Math.round(y);return x<0||y<0||x>=W||y>=H||m[y*W+x]>0}
function prof(P,x){for(var i=0;i+1<P.length;i++)if(x>=P[i][0]&&x<P[i+1][0])return P[i][1]+(P[i+1][1]-P[i][1])*(x-P[i][0])/(P[i+1][0]-P[i][0]);return 999}
// Borde irregular: mueve los puntos de una línea con ruido.
function rough(P,s,a){var o=[];for(var i=0;i<P.length;i++){var p=P[i],q=P[(i+1)%P.length],n=Math.max(1,Math.round(Math.hypot(q[0]-p[0],q[1]-p[1])/5));for(var k=0;k<n;k++){var x=p[0]+(q[0]-p[0])*k/n,y=p[1]+(q[1]-p[1])*k/n;o.push([x+(noise(x/6,y/6,s)-.5)*a*2,y+(noise(x/6,y/6,s+3)-.5)*a*2])}}return o}
// Quita puntos sueltos: cada mancha de color queda como hecha a mano.
function clean(b,times){for(var k=0;k<(times||1);k++){var src=new Uint8Array(b.d);for(var y=0;y<H;y++)for(var x=0;x<W;x++){var i=(y*W+x)*4;if(!src[i+3])continue;var c=(src[i]<<16)|(src[i+1]<<8)|src[i+2],same=0,cnt={},best=-1,bn=0;
 for(var v=-1;v<2;v++)for(var u=-1;u<2;u++){if(!u&&!v)continue;var X=x+u,Y=y+v;if(X<0||Y<0||X>=W||Y>=H)continue;var j=(Y*W+X)*4;if(!src[j+3])continue;var q=(src[j]<<16)|(src[j+1]<<8)|src[j+2];if(q==c)same++;else{cnt[q]=(cnt[q]||0)+1;if(cnt[q]>bn){bn=cnt[q];best=q}}}
 if(same<2&&bn>2)b.set(x,y,[best>>16&255,best>>8&255,best&255])}}}

var SKY=pal('1c0c48 2a1054 3e1562 581b6c 762370 962c68 b63858 d24a48 e8623c f67e38 fd9c40 ffbc54 ffd97c fff0b4 fffce4');
function skyV(x,y){var dx=x-SX,dy=(y-SY)*1.45,r=Math.hypot(dx,dy),a=Math.atan2(-dy,dx);
 var wx=(fbm(x/70,y/46,3,3)-.5)*60,wy=(fbm(x/70,y/46,9,3)-.5)*44;
 // Jirones que salen del sol y nubes revueltas encima.
 var rays=fbm(a*3.1+wx*.012,r/120+wy*.012,21,4),n=fbm((x+wx-y*.7)/58,(y+wy+x*.12)/21,31,5);
 // Pinceladas cortas que siguen la dirección de la luz: bordes nítidos en cada mancha.
 var br=fbm(a*15+n*4,r/17+n*3,37,3),dab=noise((x+y*.8)/7,(y-x*.18)/3.2,39);
 return 1.06-Math.pow(r/440,.6)*1.1+(rays-.5)*.5*clamp(r/90,0,1)+(n-.5)*.72*clamp(r/70,.15,1)+((br-.5)*.34+(dab-.5)*.13)*clamp(r/60,.1,1)}
draw('cielo',function(b){for(var y=0;y<HOR+2;y++)for(var x=0;x<W;x++){
  var v=skyV(x,y);if(y>HOR-46){var k=(y-HOR+46)/46;v+=(noise(x/60,y/2.2,41)-.5)*.34*k+.1*k}
  b.set(x,y,ton(SKY,v))}
 clean(b,2)});
draw('sol',function(b){for(var y=SY-30;y<HOR;y++)for(var x=SX-80;x<SX+80;x++){var r=Math.hypot(x-SX,(y-SY)*1.1);if(r<15){b.set(x,y,SKY[14]);continue}
  var st=Math.abs(noise(x/26,y/1.6,43)-.5)*2;if(r<21&&st>.12)b.set(x,y,SKY[13]);else if(Math.abs(y-SY)<13&&r<72&&noise(x/22,y*1.0,44)>.6+r/260)b.set(x,y,SKY[r<44?13:12])}});

// Nubes con el borde encendido hacia el sol.
function cumulus(b,L,p,s,o){o=o||{};var z=new Float32Array(W*H),t=new Float32Array(W*H);
 L.forEach(function(c,k){var r=c[2],ax=SX-c[0],ay=SY-c[1]-24,al=Math.hypot(ax,ay)||1;ax/=al;ay/=al;for(var y=Math.max(0,Math.floor(c[1]-r));y<=Math.min(H-1,c[1]+r);y++)for(var x=Math.max(0,Math.floor(c[0]-r));x<=Math.min(W-1,c[0]+r);x++){
  var jx=x+(noise(x/3,y/3,s)-.5)*3,jy=y+(noise(x/3,y/3,s+1)-.5)*3,u=(jx-c[0])/r,v=(jy-c[1])/r,q=u*u+v*v;if(q>1)continue;var i=y*W+x,h=c[1]*2+Math.sqrt(1-q)*r*.8;if(h>z[i]||!z[i]){z[i]=h;t[i]=.4+(u*ax+v*ay)*.42-v*.2+(hash(k,s,3)-.5)*.1}}});
 for(var y=0;y<H;y++)for(var x=0;x<W;x++){var i=y*W+x;if(!z[i]||(o.base&&y>o.base))continue;var e=(!z[i-W]||!z[i-W+(x<SX?1:-1)])?.34:(!z[i-2*W]?.14:0),near=clamp(1-Math.abs(x-SX)/330,0,1);
  b.set(x,y,ton(p,t[i]*(.62+near*.38)+e*(.35+near*.75)+(fbm(x/9,y/7,s+5,3)-.5)*.3-clamp((y-(o.fade||999))/30,0,1)*.2))}
 clean(b,2)}
var CLOUD=pal('4a2058 642c64 82406c a45a74 c67c7c e2a288 f6c89c ffe6b4 fff6d8');
function bank(x0,x1,n,top,s,rmin,rmax){var L=[];for(var i=0;i<n;i++){var x=x0+(x1-x0)*hash(i,1,s),h=hash(i,2,s),r=rmin+(rmax-rmin)*hash(i,3,s);L.push([x,top(x)+h*h*34,r*(1-h*.35)])}return L}
draw('nubes-altas',function(b){ // Jirones grises que cruzan el cielo.
 [[452,118,74,13,-.36,51],[516,66,64,15,-.42,52],[236,150,58,8,-.1,53],[372,106,40,7,-.3,54],[92,112,60,9,.12,55]].forEach(function(c){for(var y=c[1]-60;y<c[1]+60;y++)for(var x=c[0]-c[2]*1.3|0;x<c[0]+c[2]*1.3;x++){
   var u=(x-c[0])/c[2],yy=(y-c[1]-u*c[2]*c[4]),v=yy/c[3],w=1-u*u-v*v+(fbm(x/13,y/7,c[5],4)-.5)*2.5;if(w<.35)continue;
   var above=1-u*u-Math.pow((yy+(SY>y?2:-2))/c[3],2)+(fbm((x+(x<SX?2:-2))/13,(y+2)/7,c[5],4)-.5)*2.5;
   b.set(x,y,above<.35?CLOUD[7]:ton(CLOUD,.24+(w<.65?.2:0)+(fbm(x/8,y/5,c[5]+7,3)-.5)*.5))}});clean(b,2)});
// Cada torre de nubes tiene su propia luz, además de la de cada copo.
function towers(b,D,s,p,rmin,rmax){var z=new Float32Array(W*H),t=new Float32Array(W*H),dir=function(x,y){var ax=SX-x,ay=SY-26-y,l=Math.hypot(ax,ay)||1;return [ax/l,ay/l]};
 D.forEach(function(d,k){var cx=d[0],top=d[1],w=d[2],h=HOR-top,n=Math.round(w*h/(rmax*4.2)),dd=dir(cx,HOR-h*.4);for(var i=0;i<n;i++){var a=(hash(i,1,s+k)*2-1),f=Math.sqrt(1-a*a),yy=hash(i,2,s+k),px=cx+a*w,py=HOR-yy*yy*h*f*.98,R=(rmin+(rmax-rmin)*hash(i,3,s+k))*(1.15-yy*.45);
  for(var y=Math.max(0,Math.floor(py-R));y<=Math.min(HOR-1,py+R);y++)for(var x=Math.max(0,Math.floor(px-R));x<=Math.min(W-1,px+R);x++){var jx=x+(noise(x/2.5,y/2.5,s)-.5)*3.4,jy=y+(noise(x/2.5,y/2.5,s+1)-.5)*3.4,u=(jx-px)/R,v=(jy-py)/R,q=u*u+v*v;if(q>1)continue;var j=y*W+x,hh=k*40+(yy<.5?py:HOR+top-py)*.4+Math.sqrt(1-q)*R;if(hh>z[j]){z[j]=hh;
   var mx=(x-cx)/w,my=(y-(HOR-h*.45))/(h*.6);t[j]=.36+(u*dd[0]+v*dd[1])*.17+(mx*dd[0]+my*-.75)*.34}}}});
 for(var y=0;y<HOR;y++)for(var x=0;x<W;x++){var i=y*W+x;if(!z[i])continue;var near=clamp(1-Math.abs(x-SX)/340,0,1),sd=x<SX?1:-1,e=!z[i-W]||!z[i+sd]?.42:!z[i-2*W]||!z[i+2*sd]?.2:0;
  b.set(x,y,ton(p,t[i]*(.7+near*.4)+e*(.3+near*.8)+(fbm(x/6,y/4,s+5,3)-.5)*.24-clamp((y-HOR+16)/16,0,1)*.12))}clean(b,2)}
draw('cumulos',function(b){
 towers(b,[[-6,140,56],[70,172,44],[652,122,64],[566,150,48],[508,174,46],[212,190,40],[440,186,44]],61,CLOUD,5,11);
 towers(b,[[236,203,34],[268,211,24],[392,200,36],[362,210,22],[470,204,34],[172,204,36],[20,196,40]],67,CLOUD.slice(1),4,8);
 // Bruma encendida sobre el horizonte.
 for(var y=HOR-7;y<HOR;y++)for(var x=150;x<520;x++){var k=Math.abs(x-SX);if(noise(x/18,y*1.1,69)>.42+k/420+(HOR-y)*.03)b.set(x,y,SKY[k<50?13:k<95?12:k<140?11:10])}});

// Roca en vetas; se enciende por el lado que mira a la luz.
function rock(b,m,p,s,o){o=o||{};var lx=o.lx||SX,ly=o.ly||SY,sx=o.sx||4,sy=o.sy||13,D=o.depth||9;for(var y=0;y<H;y++)for(var x=0;x<W;x++){if(!m[y*W+x])continue;
  var ax=lx-x,ay=ly-y,al=Math.hypot(ax,ay)||1;ax/=al;ay/=al;var d=D;for(var k=1;k<D;k++)if(!at(m,x+ax*k,y+ay*k)){d=k;break}
  var w=(noise(x/11,y/11,s+4)-.5)*9,n=fbm((x+w+y*(o.lean||0))/sx,(y+w*.6)/sy,s,3),t=(o.base===undefined?.16:o.base)+(n-.5)*(o.amp||.75);
  var g=(1-(d-1)/(D-1))*(.35+n*.95)*(o.rim===undefined?.75:o.rim)*(o.fall?o.fall(x,y):1);if(Math.abs(n-.5)<.018)t-=.16;
  b.set(x,y,ton(p,t+(d<D?g:0)))}
 clean(b,1)}
// Lava que corre: orilla oscura y centro claro.
function flow(b,P,s,cs){var C=cs||pal('6a0c1c a81a10 e03a0c ff6a14 ff9c22 ffd050 fff2a0');for(var i=0;i+1<P.length;i++){var a=P[i],c=P[i+1],n=Math.ceil(Math.hypot(c[0]-a[0],c[1]-a[1]))*2;for(var k=0;k<=n;k++){var x=a[0]+(c[0]-a[0])*k/n,y=a[1]+(c[1]-a[1])*k/n,r=(a[2]+(c[2]-a[2])*k/n)*(.7+.65*noise(y/7,x/9,s+20));x+=(noise(y/6,s,23)-.5)*3;for(var v=Math.floor(-r-1);v<=r+1;v++)for(var u=Math.floor(-r-1);u<=r+1;u++){var d=Math.hypot(u,v)/(r+.6);if(d>1)continue;var X=Math.round(x+u),Y=Math.round(y+v),t=1-d*.75+(noise(X/1.5,Y/6,s)-.5)*.5,j=(Y*W+X)*4,o=b.t||(b.t={});if(o[j]===undefined||t>o[j]){o[j]=t;b.set(X,Y,ton(C,t))}}}}}
var FAR=pal('38144e 4c1c58 66265c 86345c a84858 cc6454 ee8a58');
var VOL=pal('180a2a 281038 3a1846 522252 703058 94445a bc5e58 e48458 ffb468');
var STREAMS=[[[139,124,3],[143,138,2.4],[139,150,2.6],[148,166,2.2],[146,182,3],[158,200,2.6],[162,224,4]],[[131,124,2],[124,140,1.6],[120,158,1.8],[108,176,1.4],[102,200,1.8],[92,222,2]],[[147,150,1],[160,168,1.2],[176,184,1],[186,204,1.4]],[[139,150,1],[130,170,1.2],[132,196,1.2],[126,222,1.6]]];
draw('horizonte',function(b){var R=[[-1,214],[30,206],[60,212],[196,216],[215,208],[232,213],[250,219],[280,223],[356,223],[382,215],[398,206],[410,198],[424,206],[440,212],[462,202],[486,194],[520,200],[560,190],[641,196],[641,HOR],[-1,HOR]];
 rock(b,mask(rough(R,71,2)),FAR,72,{sx:5,sy:6,base:.24,rim:.55,depth:7,amp:.6})});
draw('acueducto',function(b){ // El mismo del escenario, a contraluz y con un arco caído.
 var D=pal('240f3a 341448 4a1c50 7a3258 c05c50 ff9a4c'),x0=366,y0=188,N=5,S=17;
 for(var y=y0;y<HOR+1;y++)for(var x=x0;x<x0+N*S+6;x++){var i=x-x0,j=y-y0,k=Math.floor((i-6)/S),c=6+k*S+5.5,u=(i-c)/5.6;
  if(i>=6&&Math.abs(u)<1&&j>6&&(j>13||u*u+Math.pow((j-13)/6.5,2)<1))continue;
  if(i>N*S-16&&j<20+(N*S-i)*-.6+hash(i>>1,1,5)*5&&j<26)continue;if(i<4&&j<3)continue;
  var edge=i>=6&&((i-c)<-5.4&&(i-c)>-7||false),t=j==0?5:j==1?4:j==4?0:edge&&j>9?4:hash(i>>1,j>>1,8)>.62?2:1;if(j>28)t=Math.min(t,2);b.set(x,y,D[t])}
 [[452,221,6,3],[461,222,4,2],[360,221,5,3]].forEach(function(q){b.rect(q[0],q[1],q[2],q[3],D[1]);b.rect(q[0],q[1],q[2],1,D[4])})});
draw('volcan',function(b){
 // Humo.
 var L=[];for(var i=0;i<46;i++){var t=i/46;L.push([136-t*70+(hash(i,1,81)-.5)*(12+t*44),122-t*96+(hash(i,2,81)-.5)*(8+t*22),6+t*19*(.6+hash(i,3,81)*.6)])}
 cumulus(b,L,pal('200c3a 321446 481c50 662a58 8e3e5a be5c54 f08a4a ffc060'),82);
 var P=[[22,HOR],[44,212],[62,200],[76,184],[90,172],[100,156],[110,146],[118,132],[125,124],[132,126],[140,123],[147,121],[154,132],[162,142],[172,156],[184,166],[194,182],[208,196],[226,210],[250,HOR]],m=mask(rough(P,83,1.8));
 rock(b,m,VOL,84,{sx:4,sy:10,base:.27,depth:12,rim:.6,amp:.72,lean:.35});
 // Dos laderas: la que mira al sol recibe más luz.
 STREAMS.forEach(function(s,k){flow(b,s,85+k)});b.t=null;
 for(i=0;i<30;i++){var a=hash(i,1,86)*Math.PI,r=5+hash(i,2,86)*24;var X=137+Math.cos(a)*r*.8|0,Y=122-Math.sin(a)*r|0;b.set(X,Y,hex(r<14?'ffe07a':'ff7a20'));if(i%3==0)b.set(X,Y+1,hex('ff9a30'))}});

var LAVA=pal('4a0a24 740e20 a01616 c82a0e e84a0c f86c12 ff9020 ffb438 ffd860 fff2a4 fffde0');
function runs(x,s){var i=Math.floor(x),f=sm(x-i);return hash(i,s,21)*(1-f)+hash(i+1,s,21)*f}
draw('mar',function(b){for(var y=HOR;y<H;y++)for(var x=0;x<W;x++){var d=(y-HOR)/(H-HOR),s=.5+d*3.2,r=Math.floor(Math.pow(d,.62)*64),
  n=runs(x/(11*s)+hash(r,0,4)*9,r)*.5+runs(x/(5*s)+hash(r,1,4)*9,r+500)*.3+noise(x/(9*s),y/(2+5*d),45)*.2,
  sun=Math.exp(-Math.pow((x-SX+(noise(1,r/1.5,46)-.5)*26)/(17+d*74),2)),t=.4-d*.16+(n-.5)*(.86-d*.1)+sun*(.5-d*.2);
  if(y==HOR)t=.6+sun*.4;b.set(x,y,ton(LAVA,t))}clean(b,1)});
var RK=pal('140820 221030 341842 4c2450 6a3458 924858 c4664e f49448');
function plate(b,cx,cy,rx,s){var ry=rx*(.17+(cy-HOR)/H*.35),h=Math.max(1.2,ry*.75);for(var y=Math.floor(cy-ry-h*1.6);y<=cy+ry+h;y++)for(var x=Math.floor(cx-rx-2);x<=cx+rx+2;x++){
  var e=1+(noise(x/(rx*.35+1),y/(ry*.8+1),s)-.5)*.7,u=(x-cx)/rx,v=(y-cy)/ry,q=Math.hypot(u,v)/e,qb=Math.hypot(u,(y-cy-h)/ry)/e;if(q>1&&qb>1)continue;
  if(q<=1){var qq=Math.hypot(u+(x<SX?.16:-.16),(y-1.2-cy)/ry)/e,n=fbm(x/5,y/2.6,s+2,3),k=.3+(n-.5)*.7+(q>.84&&v<0?.32:0)+(qq>1?.2:0);b.set(x,y,ton(RK,k))}
  else b.set(x,y,qb>.86&&(y>cy)?hex(hash(x>>1,s,2)>.35?'ffb038':'ff7a18'):RK[hash(x>>1,y,s)>.7?1:0])}}
draw('rocas',function(b){var L=[];for(var i=0;i<54;i++){var d=Math.pow(hash(i,2,91),1.5),y=HOR+4+d*112,x=hash(i,1,91)*660-10;if(Math.abs(x-SX)<14+d*34)continue;L.push([x,y,3+d*30*(.6+hash(i,3,91)*.7)])}L.sort(function(a,c){return a[1]-c[1]});var P=[];L.forEach(function(p,k){for(var j=0;j<P.length;j++)if(Math.abs(P[j][0]-p[0])<(P[j][2]+p[2])*.95&&Math.abs(P[j][1]-p[1])<(P[j][2]+p[2])*.36)return;P.push(p);plate(b,p[0],p[1],p[2],100+k)});clean(b,1)});

var CAVE=pal('0c0616 160a20 24102c 381838 542240 7a3040 a8443c d8643a f68e42 ffbe62');
var SLOPE=[[372,361],[392,346],[404,342],[416,330],[432,326],[440,314],[452,310],[458,296],[461,270],[466,262],[470,272],[474,290],[486,286],[494,276],[500,262],[506,240],[510,206],[515,194],[520,200],[522,214],[528,226],[538,222],[546,208],[549,186],[553,172],[566,166],[650,164],[650,370],[366,370]];
draw('ladera',function(b){var m=mask(rough(SLOPE,111,2));
 rock(b,m,CAVE,112,{sx:4.5,sy:11,lean:.5,base:.17,depth:17,rim:.62,amp:.42,fall:function(x,y){return clamp(1.25-(x-430)/330,.35,1)}});
 // Planos grandes de piedra: aristas que atrapan la luz y sombra debajo.
 var F=pal('2a1230 3e1a3a 5c2840 8a3a42');for(var k=0;k<46;k++){var x=440+hash(k,1,115)*200,y=176+hash(k,2,115)*180,l=8+hash(k,3,115)*22;for(var i=0;i<l;i++){var X=Math.round(x+i),Y=Math.round(y-i*.42+(noise(i/3,k,116)-.5)*5),f=1-Math.abs(i/l-.4)*1.5,lum=clamp(1.15-(X-440)/230,.2,1);if(!at(m,X-3,Y-5)||!at(m,X,Y+6)||f<.1)continue;b.set(X,Y,F[clamp(Math.floor(f*lum*4.4),0,3)]);if(f>.4)b.set(X,Y+1,F[clamp(Math.floor(f*lum*2.6),0,2)]);for(var v=2;v<5;v++)if(hash(X>>1,Y+v,117)>.25)b.set(X,Y+v,CAVE[v<4?0:1])}}
 // Grieta con lava que baja al mar.
 flow(b,[[484,300,.8],[478,308,1.4],[480,318,1.2],[468,328,1.8],[464,342,2.2],[450,352,2.6],[444,361,3]],113);b.t=null});
draw('santuario',function(b){var P=pal('24102e 3e1c3c 602c46 8a4650 b86c58 e29a68'),Q=pal('160a20 261030 3a1a3e 54284a 74405a');
 function block(x,y,w,h,s){for(var j=0;j<h;j++)for(var i=0;i<w;i++){var t=.7-i/w*.5+(hash((x+i)>>1,(y+j)>>1,s)-.5)*.26;if(j==0)t+=.2;if(j==h-1)t=.06;b.set(x+i,y+j,ton(i>w*.6?Q:P,t))}}
 for(var y=98;y<166;y++)for(var x=578;x<618;x++){var u=(x-598)/18,v=(y-116)/18;if(y>116?Math.abs(u)<1:u*u+v*v<1)b.set(x,y,y<166?CAVE[hash(x>>1,y>>2,5)>.75?2:1]:CAVE[0])}
 for(y=88;y<118;y++)for(x=571;x<626;x++){var dx=(x-598)/26,dy=(y-116)/27,r=Math.hypot(dx,dy);if(r>1||Math.hypot((x-598)/18,(y-116)/18)<1||y>116)continue;var a=Math.atan2(dy,dx)*4.2+20,f=a-Math.floor(a),t=.55-dx*.42+(r>.9?.2:0)+(hash(Math.floor(a),1,3)-.5)*.2;if(f<.13)t=.04;b.set(x,y,ton(x<598?P:Q,t))}
 [[570,1],[617,2]].forEach(function(c){block(c[0],114,12,4,c[1]);for(var y=118;y<156;y++)for(var i=0;i<9;i++){var t=.78-i*.075+(hash(i,y>>2,c[1])-.5)*.2-((i%3)==2?.2:0);b.set(c[0]+1+i,y,ton(i>5?Q:P,t))}block(c[0]-1,155,13,4,c[1]+3);block(c[0]-3,159,17,7,c[1]+4)});
 function oval(cx,cy,rx,ry,t){for(var y=Math.ceil(cy-ry);y<=cy+ry;y++)for(var x=Math.ceil(cx-rx);x<=cx+rx;x++){var u=(x-cx)/rx,v=(y-cy)/ry,q=u*u+v*v;if(q<=1)b.set(x,y,ton(P,q>.66?(u<0?t+.34:.05):t-u*.35-v*.1))}}
 oval(598,144,9,10,.45);oval(592,149,4.5,6,.5);oval(604,149,4.5,6,.3);oval(598,131.5,6,7,.5);b.rect(595,131,2,1,P[0]);b.rect(600,131,2,1,P[0]);b.rect(597,135,3,1,P[0]);
 block(586,155,24,4,8);block(583,159,30,3,9);block(580,162,36,4,10)});

// Repisa donde se pelea, con el borde verde del escenario.
var LEDGE=[[-1,286],[24,286],[40,287],[70,287],[74,300],[92,301],[128,301],[134,318],[150,319],[212,319],[219,334],[236,336],[262,336],[270,348],[290,361],[292,370],[-9,370],[-9,286]],TOPS=[[0,70,286],[74,130,300],[135,214,318],[220,264,335]];
draw('suelo',function(b){var m=mask(LEDGE);[[84,300,7,34],[97,300,5,20],[14,286,9,58],[31,286,6,36],[196,318,5,22],[206,318,3.5,13],[62,287,4,18]].forEach(function(s){join(m,mask(rough([[s[0]-s[2],s[1]+3],[s[0]-s[2]*.55,s[1]-s[3]*.5],[s[0]-1,s[1]-s[3]],[s[0]+1,s[1]-s[3]],[s[0]+s[2]*.6,s[1]-s[3]*.45],[s[0]+s[2],s[1]+3]],s[0],1.1)))});
 rock(b,m,CAVE,122,{sx:4,sy:9,base:.17,depth:9,rim:.66,amp:.46})});
var MOSS=pal('0e3e2c 1e8c46 54dc48 c4ff6e');
draw('musgo',function(b){TOPS.forEach(function(p,k){for(var x=p[0];x<p[1];x++){var y=p[2],h=1+Math.floor(hash(x>>1,k,6)*3.2);b.set(x,y,MOSS[3]);b.set(x,y+1,MOSS[2]);for(var v=2;v<2+h;v++)b.set(x,y+v,MOSS[1]);b.set(x,y+2+h,MOSS[0]);if(hash(x,k,7)>.72)b.set(x,y-1,MOSS[2])}})});

// Boca de la cueva.
var ROOF=[[-9,-9],[650,-9],[650,98],[641,98],[632,92],[622,84],[610,80],[600,74],[590,78],[584,96],[580,76],[568,62],[556,56],[548,60],[543,86],[539,104],[534,84],[530,56],[516,42],[500,34],[492,38],[487,58],[482,36],[470,26],[446,20],[424,24],[416,22],[404,28],[398,50],[393,74],[389,46],[384,28],[366,18],[340,14],[318,18],[304,16],[284,22],[262,20],[240,28],[214,30],[196,40],[176,42],[158,52],[140,54],[120,66],[104,68],[92,78],[80,80],[70,90],[64,108],[60,136],[57,170],[55,200],[57,224],[62,246],[68,264],[74,289],[22,289],[28,262],[33,236],[34,206],[31,176],[26,148],[20,128],[10,118],[-1,116],[-9,116]];
draw('techo',function(b){var m=mask(rough(ROOF,131,2.1));
 [[222,30,9,58],[238,28,6,28],[208,34,5,22],[300,17,7,38],[312,17,4,20],[112,66,7,36],[124,62,4,18],[352,16,5,24],[438,21,7,46],[450,21,4,22],[560,58,6,40],[616,82,5,30],[84,80,5,40],[8,116,5,34]].forEach(function(s){join(m,mask(rough([[s[0]-s[2],s[1]-6],[s[0]-s[2]*.6,s[1]+s[3]*.4],[s[0]-1,s[1]+s[3]],[s[0]+1,s[1]+s[3]],[s[0]+s[2]*.5,s[1]+s[3]*.45],[s[0]+s[2],s[1]-6]],s[0]+7,1.2)))});
 rock(b,m,CAVE,132,{sx:3.4,sy:12,base:.12,depth:15,rim:.8,amp:.42,fall:function(x,y){return clamp(1.2-Math.abs(x-SX)/520,.5,1)}})});
var EMB=[];for(var i=0;i<64;i++)EMB.push([hash(i,1,141)*W|0,(70+hash(i,2,141)*280)|0,hash(i,3,141)]);
draw('brasas',function(b){EMB.forEach(function(e){b.set(e[0],e[1],hex(e[2]>.6?'ffe07a':e[2]>.25?'ff9a30':'e8481c'));if(e[2]>.8){b.set(e[0]+1,e[1],hex('ffb040'))}})});

// Lo que se ve en lo oscuro: capas de brillo sueltas.
var tmp={};['mar','rocas','ladera','suelo','techo','volcan'].forEach(function(n){tmp[n]=1});
function alphaOf(name){for(var i=0;i<spr.layerCount;i++)if(spr.layer(i).name==name)return spr.layer(i).cel(0).image.getImageData?spr.layer(i).cel(0).image.getImageData():null}
var OVER=['rocas','ladera','suelo','techo','santuario'].map(alphaOf);
function covered(x,y){var i=(y*W+x)*4+3;return OVER.some(function(d){return d&&d[i]>0})}
draw('brillo-volcan',function(b){STREAMS.forEach(function(s,k){flow(b,s,85+k)});b.t=null;for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(b.has(x,y)&&(y>=HOR||covered(x,y)))b.erase(x,y)});
draw('brillo-mar',function(b){var V=pal('8a1810 c8300e f05c12 ff9428 ffc850');for(var y=HOR+1;y<H;y++)for(var x=0;x<W;x++){if(covered(x,y))continue;var d=(y-HOR)/(H-HOR),s=.6+d*3,wx=(fbm(x/(26*s),y/(6+16*d),151,2)-.5)*2.2,n=Math.abs(noise(x/(17*s)+wx,y/(2.2+8*d)+wx*.6,152)-.5)*2,h=noise(x/(30*s),y/(5+12*d),153);
 var t=1-n/(.17+.1*(1-d))-clamp(.5-h,0,.5)*1.5;if(t>0)b.set(x,y,ton(V,t*1.15))}clean(b,1)});
draw('brillo-grietas',function(b){flow(b,[[484,300,.8],[478,308,1.4],[480,318,1.2],[468,328,1.8],[464,342,2.2],[450,352,2.6],[444,361,3]],113);b.rect(595,131,2,1,hex('ffd050'));b.rect(600,131,2,1,hex('ffd050'))});
draw('brillo-musgo',function(b){TOPS.forEach(function(p){for(var x=p[0];x<p[1];x++){b.set(x,p[2],MOSS[2]);b.set(x,p[2]+1,MOSS[1])}})});
draw('brillo-brasas',function(b){EMB.forEach(function(e){b.set(e[0],e[1],hex(e[2]>.4?'ffb040':'ff6a20'))})});
spr.saveAs(OUT,true);
