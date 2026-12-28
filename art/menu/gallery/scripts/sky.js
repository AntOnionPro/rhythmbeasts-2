// capas: cielo nubes picos mar aguila0 aguila1 pradera columnas arco faroles pino columnas-cerca bruma caldero fuego0 fuego1 fuego2 fuego3 fuego4 fuego5 columnas-frente flores petalos brillo-cielo constelacion-lineas constelacion brillo-faroles brillo-luz luciernagas 
// Fondo de menú: jardín del templo sobre el mar de nubes, al amanecer. 640x360.
var SX=330,SY=186,HOR=248;
var INK=hex('262a54'),STONE=pal('2a3060 424a7e 626e9e 8a92b6 b6b8cc e4d8d6 fff0dc'),RED=pal('4a1c40 7a2c48 b0444c d86a58 f4a07c ffd8a8'),GREEN=pal('1c3c50 285a58 40805e 6ca664 a4ca74 e0ec9c');
function outline(b,c){var L=[];for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(!b.has(x,y)&&(b.has(x-1,y)||b.has(x+1,y)||b.has(x,y-1)||b.has(x,y+1)))L.push([x,y]);L.forEach(function(p){b.set(p[0],p[1],c)})}
// Bultos iluminados por el sol: nubes, copas y ramos. L: [x,y,r].
function lumps(b,L,p,o){o=o||{};var z=new Float32Array(W*H),t=new Float32Array(W*H),a=o.rough===undefined?3:o.rough;L.forEach(function(c,k){var R=c[2],q0=o.flat||1,dx=SX-c[0],dy=SY-30-c[1],l=Math.hypot(dx,dy)||1;dx/=l;dy/=l;for(var y=Math.max(0,Math.floor(c[1]-R));y<=Math.min(H-1,c[1]+R);y++)for(var x=Math.max(0,Math.floor(c[0]-R));x<=Math.min(W-1,c[0]+R);x++){var u=(x+(noise(x/2.3,y/2.3,o.s||1)-.5)*a-c[0])/R,v=(y+(noise(x/2.3,y/2.3,(o.s||1)+1)-.5)*a-c[1])/R*q0,q=u*u+v*v;if(q>1)continue;var h=Math.sqrt(1-q)*R+(c[3]||0)+10,i=y*W+x;if(h>z[i]){z[i]=h;t[i]=(o.base||.5)+(u*dx+v*dy)*(o.k||.34)+(hash(k,3,o.s||1)-.5)*.14}}});
 for(var y=0;y<H;y++)for(var x=0;x<W;x++){var i=y*W+x;if(z[i])b.set(x,y,ton(p,t[i]+(noise(x/2,y/2,9)-.5)*(o.n===undefined?.16:o.n)+(y&&!z[i-W]?.16:0)))}}

var SKY=pal('2c56a4 3a68b2 5480c0 7698cc 98aad4 b8b8d8 d6c2d0 f0ccc0 fcdab4 ffeac4');
draw('cielo',function(b){for(var y=0;y<270;y++)for(var x=0;x<W;x++){var q=y+(fbm(x/80,y/18,3,4)-.5)*70,r=Math.hypot(x-SX,(y-SY)*1.3);b.set(x,y,ton(SKY,q/300+Math.exp(-r/90)*.5))}clean(b,2);
 // Resplandor en anillos rotos y el sol.
 for(y=90;y<270;y++)for(x=200;x<460;x++){var d=Math.hypot(x-SX,y-SY),a=Math.atan2(y-SY,x-SX),n=noise(a*6+30,1,4)*16+noise(a*15+60,2,4)*8;if(d<34+n*.5)b.set(x,y,hex('fff0cc'));else if(d<52+n)b.set(x,y,hex('ffe4b0'))}
 for(y=-27;y<=27;y++)for(x=-27;x<=27;x++){d=Math.hypot(x,y);if(d<26.5)b.set(SX+x,SY+y,hex(d<23?'fffdf4':'ffd890'))}});
var CUM=pal('6c80bc 8c98c8 b0a8d0 d4b4c8 f0c8bc fde0cc fff8ea');
draw('nubes',function(b){towers(b,[[60,60,80],[190,150,60],[470,132,64],[590,84,80],[250,196,50],[410,190,50]],11,CUM,8,20)});
draw('picos',function(b){[[[[486,250],[494,180],[498,120],[506,92],[518,74],[530,66],[544,78],[552,104],[558,150],[566,200],[574,250]],31],[[[398,250],[406,206],[410,172],[420,150],[430,144],[440,158],[446,190],[456,250]],32],[[[132,250],[140,190],[144,150],[152,124],[164,112],[176,122],[184,156],[192,204],[204,250]],33]].forEach(function(P){var m=mask(rough(P[0],P[1],2)),c=new Buf();rock(c,m,pal('46548e 6070a4 828cbc a89cc0 d0acb4 f4ccac'),P[1]+5,{sx:5,sy:18,base:.36,amp:.9,rim:.5,depth:8});
  // La niebla se come la base.
  for(var y=0;y<250;y++)for(var x=0;x<W;x++){if(!m[y*W+x])continue;var z=(y-176)/60+(fbm(x/14,y/5,P[1]+9,3)-.5)*.9;if(z>.75)continue;var i=(y*W+x)*4,q=[c.d[i],c.d[i+1],c.d[i+2]];if(z>.3)q=[[178,170,206],[204,184,206]][q[0]>130?1:0];b.set(x,y,q)}
  // Matas.
  var L=[],p=P[0];for(i=2;i<p.length-2;i++)if(hash(i,1,P[1])>.3)for(var k=0;k<4;k++)L.push([p[i][0]+(hash(i,k,41)-.5)*9,p[i][1]+4+hash(i,k,42)*5,2.6+hash(i,k,43)*2]);lumps(b,L,pal('3a6078 4e7a7c 74987c a8bc8c'),{s:44,rough:2})})});
// Mar de nubes: olas de vapor, más cálidas hacia adelante.
draw('mar',function(b){[[214,'8496cc a4a8d4 c8b8d4 ecccc8'],[228,'98a0d0 bcb0d4 dcc0cc f8dac8'],[243,'b0a8d2 d2b8d0 f0ccc6 ffecd8']].forEach(function(R,k){var p=pal(R[1]),L=[];for(var i=-1;i<W/15+1;i++)L.push([i*15+hash(i,k,51)*13,R[0]+8+hash(i,k,52)*7,10+hash(i,k,53)*11,k*60]);var c=new Buf();lumps(c,L,p,{s:54+k,base:.42,k:.44});for(var y=0;y<272;y++)for(var x=0;x<W;x++){var j=(y*W+x)*4;if(c.d[j+3])b.set(x,y,[c.d[j],c.d[j+1],c.d[j+2]]);else if(y>R[0]+10)b.set(x,y,ton(p,.3+(fbm(x/18,y/4,57+k,3)-.5)*.7))}});clean(b,1)});

// Isla: pradera con lomas y un sendero de losas hacia el arco.
function top(x){var u=x-SX;return 256+Math.sin(x/37)*2.5+Math.pow(Math.abs(u)/320,2)*-10+(x<250?-Math.exp(-Math.pow((x-150)/60,2))*8:0)+(x>400?-Math.exp(-Math.pow((x-520)/90,2))*14:0)+(noise(x/3,1,61)-.5)*3}
var COLS=[[-8,56,-20,372,8],[88,130,92,306,7],[182,206,140,274,5],[252,266,176,262,4],[584,652,-20,372,8],[486,520,112,280,6]];
function shade(x,y){if(y<HOR+10)return false;for(var k=0;k<COLS.length;k++){var c=COLS[k];if(y<c[3]-2)continue;var f=(c[3]-HOR)/(y-HOR),X=SX+(x-SX)*f+(noise(y/5,k,62)-.5)*2;if(X>c[0]&&X<c[1])return true}return [[286,294],[366,374]].some(function(c){if(y<264)return false;var X=SX+(x-SX)*(263-HOR)/(y-HOR);return X>c[0]&&X<c[1]})}
function path(x,y){var w=7+(y-256)*.62,c=SX+Math.sin((y-256)/34)*(y-256)*.16;return (x-c)/w}
draw('pradera',function(b){for(var x=0;x<W;x++)for(var y=Math.round(top(x));y<H;y++){var d=y-HOR,sh=shade(x,y),lit=Math.exp(-Math.abs(x-SX)/(60+d*2.2)),n=noise(x/(1+d*.012),y/(1.2+d*.03),63),m=fbm(x/(14+d*.3),y/(4+d*.08),64,3),t=.34+(n-.5)*.36+(m-.5)*.8+lit*.3-(sh?.3:0)-(x>430?.12:0);if(y<top(x)+2)t+=.25;
   b.set(x,y,ton(GREEN,t));var q=path(x,y);
   if(Math.abs(q)<1&&y>258){var row=Math.floor(Math.log(d/8)*5.2),fr=Math.log(d/8)*5.2-row,ww=row%2?.5:.33,cc=(q+1)/2+(row%2?0:.17),ci=Math.floor(cc/ww),cf=cc/ww-ci,e=.05+noise(x/3,y/2,65)*.07;if(Math.abs(q)>.8+noise(x/4,y/3,66)*.25)continue;if(fr<e*1.6||cf<e||cf>1-e)continue;b.set(x,y,ton(STONE,.5+(hash(row,ci,67)-.5)*.2+(fr<.3?.16:0)+lit*.2-(sh?.26:0)+(noise(x/2,y/1.5,68)-.5)*.16))}}
 clean(b,1);
 for(var i=0;i<900;i++){x=hash(i,1,69)*W;y=258+Math.pow(hash(i,2,69),1.3)*102;if(y<top(x)+2||Math.abs(path(x,y))<.95)continue;var c=hash(i,3,69),s=shade(x,y)||x>430;b.set(x,y,hex(s?(c>.8?'d8a850':'8ea6c8'):(c>.82?'ffd450':c>.6?'ffb8c4':'fffaf0')));if(y>310&&c>.3)b.set(x+1,y,hex(s?'6c86b0':'f0d8dc'))}});

function column(b,c,s,broken){var x0=c[0],x1=c[1],y0=c[2],y1=c[3],w=x1-x0,n=c[4],side=(x0+x1)/2<SX?1:-1,cap=y0>0?Math.round(w*.42):0;
 for(var y=Math.max(0,y0+cap);y<Math.min(H,y1);y++)for(var x=x0;x<x1;x++){var u=(x-x0+.5)/w;if(broken&&y<y0+cap+Math.abs(noise(x/3.5,s,71)-.35)*w*.9+(side>0?u:1-u)*w*.5)continue;var f=u*n%1,uu=side>0?u:1-u,ff=side>0?f:1-f,t=.2+uu*.3+(ff>.72?.12:ff<.24?-.17:0)+(uu>.86?.34:uu>.74?.14:0);
  var g=fbm(x/9+y/40,y/13,s+72,4);if(Math.abs(g-.5)<.012)t-=.14;var v=Math.abs(fbm(x/14-y/60,y/22,s+75,4)-.52);
  var dr=(y-y0)%Math.round(w*1.35);if(dr==0)t-=.22;else if(dr==1)t+=.1;t+=(noise(x/2,y/7,s+78)-.5)*.1-clamp((y-y1+26)/60,0,.3);var k=ton(STONE,t);if(v<.012&&t>.2)k=[Math.min(255,k[0]+34),k[1]-8,k[2]-18];b.set(x,y,k)}
 function slab(X0,X1,Y,h,l){for(var y=Y;y<Y+h;y++)for(var x=X0;x<X1;x++){var u=(x-X0)/(X1-X0);if(side<0)u=1-u;b.set(x,y,ton(STONE,.3+u*.36+(y==Y?.24:y==Y+h-1?-.22:0)+(u>.9?.2:0)+(l||0)+(noise(x/3,y/2,s+79)-.5)*.12))}}
 if(cap&&!broken){var a=Math.round(cap*.36);slab(x0-Math.round(w*.2),x1+Math.round(w*.2),y0,a,.08);for(var i=0;i<cap-a;i++){var e=Math.round(w*.15*(1-i/(cap-a)));slab(x0-e,x1+e,y0+a+i,1,i==0?-.5:-.1-(i==cap-a-1?.2:0))}}
 if(y1<H){var h=Math.max(3,Math.round(w*.16));slab(x0-Math.round(w*.09),x1+Math.round(w*.09),y1-h*2,h);slab(x0-Math.round(w*.2),x1+Math.round(w*.2),y1-h,h+1,.04)}}
draw('columnas',function(b){column(b,COLS[3],4,true);column(b,COLS[2],3);column(b,COLS[5],6);outline(b,INK)});
draw('arco',function(b){function post(x,w,y0,y1,s){for(var y=y0;y<y1;y++)for(var i=0;i<w;i++){var u=s>0?i/w:1-i/w;b.set(x+i,y,ton(RED,.24+u*.42+(u>.8?.25:0)+(noise((x+i)/1.4,y/9,81)-.5)*.3))}for(y=y1-6;y<y1+2;y++)for(i=-2;i<w+2;i++)b.set(x+i,y,ton(STONE,.36+(y==y1-6?.25:0)+(s>0?i/w:1-i/w)*.3))}
 post(286,8,148,264,1);post(366,8,148,264,-1);
 function bar(x0,x1,y,h,lift){for(var x=x0;x<x1;x++){var u=(x-SX)/((x1-x0)/2),yy=y-Math.round(Math.pow(Math.abs(u),3)*lift);for(var j=0;j<h;j++)b.set(x,yy+j,ton(RED,.4-j/h*.3+(j>=h-2&&Math.abs(u)<.7?.55:0)+(noise(x/8,j,82)-.5)*.3))}}
 bar(276,384,166,6,0);bar(268,392,144,7,5);b.rect(325,151,10,15,RED[1]);b.rect(327,153,6,11,hex('f0c878'));b.rect(329,155,2,7,RED[0]);
 for(var x=262;x<398;x++){var u=(x-SX)/68,yy=139-Math.round(Math.pow(Math.abs(u),3)*7);for(var j=0;j<5;j++)b.set(x,yy+j,ton(pal('24305c 34507c 5480a4 94bcc8'),j==0?.9:.6-j*.13-(x%4==0?.2:0)))}
 // Cuerda sagrada con papeles.
 for(x=294;x<366;x++){u=(x-SX)/36;yy=179-Math.round(u*u*6);b.rect(x,yy,1,3,hex((x>>1)%2?'e8c888':'b08858'))}[306,322,338,354].forEach(function(x,i){for(var j=0;j<9;j++)b.rect(x+((j/3|0)%2?2:0),179+j-(i==0||i==3?2:0),3,1,hex(j%3==2?'c8b4c8':'fff6e6'))});
 outline(b,INK)});
function lamp(b,x,y){b.rect(x,y-14,1,14,INK);b.rect(x-4,y,9,2,RED[1]);for(var j=0;j<11;j++)for(var i=-4;i<=4;i++)if(Math.abs(i)<4||j>1&&j<9)b.set(x+i,y+2+j,ton(pal('c06838 f0a048 ffd070 fff4c0'),.95-Math.abs(i)/5*.6-(j%4==3?.2:0)));b.rect(x-3,y+13,7,2,RED[1])}
draw('faroles',function(b){lamp(b,276,158);lamp(b,384,158);outline(b,INK)});
draw('pino',function(b){var K=pal('241c44 46305a 74505e a8745e e0a878');function limb(P){for(var i=0;i+1<P.length;i++){var a=P[i],c=P[i+1],n=Math.ceil(Math.hypot(c[0]-a[0],c[1]-a[1]))*2;for(var k=0;k<=n;k++){var x=a[0]+(c[0]-a[0])*k/n,y=a[1]+(c[1]-a[1])*k/n,r=a[2]+(c[2]-a[2])*k/n;for(var v=-r;v<=r;v+=.6)b.set(Math.round(x+v),Math.round(y),ton(K,.5-v/r*.36+(noise((x+v)/1.5,y/4,91)-.5)*.5))}}}
 limb([[438,272,6],[434,258,5],[440,244,4.6],[449,230,4],[446,216,3.4],[434,204,2.6],[424,194,1.6]]);limb([[447,224,3],[458,210,2.2],[462,196,1.4]]);limb([[442,238,2.4],[428,230,1.6],[414,228,1]]);limb([[438,270,3],[428,275,1.5]]);limb([[438,270,3],[450,275,1.5]]);outline(b,INK);
 var L=[];[[420,192,17],[440,180,18],[462,190,15],[410,226,13],[456,168,11]].forEach(function(c,i){for(var k=0;k<15;k++){var a=hash(i,k,92)*6.28,r=Math.sqrt(hash(i,k,93));L.push([c[0]+Math.cos(a)*r*c[2],c[1]+Math.sin(a)*r*c[2]*.3,3.4+hash(i,k,94)*3.2])}});var c=new Buf();lumps(c,L,pal('1c3c50 285a5c 3e7e60 6aa464 b0cc78'),{s:95,rough:3.4,base:.42,k:.5});outline(c,hex('1a2c4c'));for(var i=0;i<W*H;i++)if(c.d[i*4+3])b.set(i%W,i/W|0,[c.d[i*4],c.d[i*4+1],c.d[i*4+2]])});
draw('columnas-cerca',function(b){column(b,COLS[1],2);
 // Tambores caídos en la hierba.
 [[196,300,24,11],[226,308,15,10]].forEach(function(p,k){for(var y=-p[3];y<=p[3];y++)for(var x=-p[2]/2;x<=p[2]/2;x++){var v=y/p[3],xx=x+Math.sqrt(1-v*v)*4;b.set(p[0]+xx,p[1]+y,ton(STONE,.5-v*.34+(((v+1)*3.5)%1<.25?-.16:0)+(noise((p[0]+x)/3,y/2,96)-.5)*.14))}for(y=-p[3];y<=p[3];y++)for(x=-4;x<=4;x++)if(x*x/16+y*y/p[3]/p[3]<=1)b.set(p[0]+p[2]/2+x+1,p[1]+y,ton(STONE,Math.hypot(x/4,y/p[3])<.4?.35:.8-Math.abs(y)/p[3]*.14))});outline(b,INK)});
var K=pal('3c1c38 6c3040 a05440 cc8048 f0b868 fce8b0');
draw('caldero',function(b){var X0=SX+4,Y0=290;[[-19,5],[0,8],[19,5]].forEach(function(l){for(var y=0;y<13+l[1];y++)for(var i=-3;i<=3;i++)b.set(X0+l[0]+i+Math.sign(l[0])*y*.2,Y0+18+y,ton(K,.45-i*.08-(y>10?.1:0)))});
 for(var y=0;y<26;y++){var v=y/26,hw=y<5?31:28*Math.sqrt(Math.max(0,1-v*v*.8));for(var x=-Math.round(hw);x<=hw;x++){var u=Math.abs(x/hw),t=.34+u*u*.3-v*.14+(noise((X0+x)/2,y/2,97)-.5)*.24+(y<2?.36:0);if(y==5)t=.03;if(y>9&&y<17)t=(x+y+80)%8<2||(x-y+80)%8<2?.86:.16;b.set(X0+x,Y0+y,ton(K,t))}}
 [-1,1].forEach(function(s){for(var a=0;a<6.3;a+=.1)b.rect(Math.round(X0+s*32+Math.cos(a)*5),Math.round(Y0+11+Math.sin(a)*6),2,2,K[Math.sin(a)<0?4:2])});outline(b,INK)});
var HOT=pal('8a2038 c23a30 e8602a f88c30 fcb848 fee484 fffbdc');
function pn(x,y,py,s){var b=Math.floor(y),a=Math.floor(x),u=sm(x-a),v=sm(y-b),h=function(i,j){return hash(i,((j%py)+py)%py,s)};var p=h(a,b),q=h(a+1,b),r=h(a,b+1),t=h(a+1,b+1);return p+(q-p)*u+(r-p)*v+(p-q-r+t)*u*v}
var TG=[[-20,24,9,.4],[-11,42,11,2.1],[1,62,13,3.6],[13,46,11,5],[21,26,8,1.2]];
for(var k=0;k<6;k++)draw('fuego'+k,function(b){var p=k/6*6.2832;for(var y=205;y<294;y++)for(var x=290;x<380;x++){var h=292-y,v=0;TG.forEach(function(t){var q=h/(t[1]*(1+.12*Math.sin(p+t[3])));if(q>1.1)return;var c=SX+4+t[0]*(1-q*.35)+Math.sin(p-q*4+t[3])*4*q,w=t[2]*(1-Math.pow(clamp(q,0,1),1.5))+.8;v=Math.max(v,1.36-q*.84-Math.abs(x-c)/w*.6)});v+=(pn(x/5,(y+k*4)/6,4,98)-.5)*.5*clamp(h/16,.2,1);if(v>.42)b.set(x,y,HOT[v>1.12?6:v>.98?5:v>.84?4:v>.7?3:v>.58?2:v>.49?1:0])}clean(b,1);for(var i=0;i<9;i++){var t=(k/6+hash(i,1,99))%1;b.set(SX+4+(hash(i,2,99)-.5)*36+Math.sin(t*6+i)*5,258-t*62,HOT[t<.5?5:3])}});

// Bancos de nube que cruzan la pradera.
var FOG=pal('9ea4d0 c0b4d4 e0c8d2 f8dcd2 fff4e8');
draw('bruma',function(b){var L=[];[[128,298,104,15,46],[226,328,70,9,26],[452,290,92,12,40],[548,316,70,11,28]].forEach(function(c,k){for(var i=0;i<c[4];i++){var u=hash(i,k,101)*2-1,w=1-Math.pow(Math.abs(u),1.6),R=(3+hash(i,k,103)*13)*(.3+w*.7);L.push([c[0]+u*c[2],c[1]+(noise(u*3+5,k,105)-.5)*8-w*hash(i,k,102)*c[3]+4,R])}});var c=new Buf();lumps(c,L,FOG,{s:104,flat:1.5,base:.56,k:.42});
 // La base se deshace en jirones sobre la hierba.
 for(var y=0;y<H;y++)for(var x=0;x<W;x++){var i=(y*W+x)*4;if(!c.d[i+3])continue;var n=fbm(x/13,y/2.6,106,3),d=0;while(d<9&&c.d[i+3+d*W*4])d++;if(d<9&&n<.62-d*.045)continue;b.set(x,y,[c.d[i],c.d[i+1],c.d[i+2]])}clean(b,2)});
draw('columnas-frente',function(b){column(b,COLS[0],1);column(b,COLS[4],7);outline(b,INK);
 // La de la derecha va en sombra, detrás de las opciones.
 for(var y=0;y<H;y++)for(var x=560;x<W;x++){var i=(y*W+x)*4;if(b.d[i+3]&&x>590){b.d[i]*=.62;b.d[i+1]*=.64;b.d[i+2]*=.78}}});
// Flores en primer plano.
function stem(b,x,y,x1,y1,s){for(var t=0;t<=1;t+=.012){var u=x+(x1-x)*t+Math.sin(t*3.1)*4*(x1>x?-1:1);b.rect(Math.round(u),Math.round(y+(y1-y)*t),2,1,GREEN[s?1:2])}for(var i=0;i<3;i++){t=.25+i*.2;var q=x+(x1-x)*t+Math.sin(t*3.1)*4*(x1>x?-1:1),yy=y+(y1-y)*t,d=i%2?1:-1;for(var j=0;j<8;j++)b.rect(Math.round(q+d*j),Math.round(yy-j*.7+j*j*.08),1,2,GREEN[(s?0:1)+(j>3?1:0)])}}
var F=[[74,352,66,300,0,9],[92,362,104,316,1,8],[62,362,80,328,2,0],[116,362,126,334,2,0],[44,362,34,318,1,9],[20,362,14,298,0,11],[28,362,48,340,2,0],[136,364,146,344,1,6],[4,362,6,332,1,8],[160,364,166,350,2,0],[104,364,92,342,2,0],
 [566,362,572,306,0,11],[604,362,612,318,1,10],[540,364,534,330,1,8],[586,364,590,338,2,0],[628,364,630,300,0,10],[620,364,618,342,1,8],[512,364,508,346,2,0],[552,364,556,344,2,0],[480,366,474,350,1,6],[640,364,634,334,2,0]];
draw('flores',function(b){var x,y,i;for(i=0;i<420;i++){x=hash(i,1,111)*W;var e=Math.pow(Math.abs(x-SX)/320,1.6),h=(4+hash(i,2,111)*24)*e,a=(hash(i,3,111)-.5)*.7,s=x>430;for(var t=0;t<h;t++)b.rect(Math.round(x+a*t),360-t,1,1,GREEN[clamp((t>h*.7?3:t>h*.35?2:1)-(s?1:0),0,5)])}
 F.forEach(function(f){stem(b,f[0],f[1],f[2],f[3],f[0]>430)});
 F.forEach(function(f,k){var s=f[0]>430,X=f[2],Y=f[3];
  if(f[4]==0){var L=[];for(i=0;i<26;i++){var a=hash(i,k,112)*6.28,r=Math.sqrt(hash(i,k,113))*f[5];L.push([X+Math.cos(a)*r,Y+Math.sin(a)*r*.86,2.6+hash(i,k,114)*1.6,(1-r/f[5])*6])}lumps(b,L,s?pal('5c5890 7e72a8 a48cb8 c8a8c4'):pal('b87ca0 dc9cb0 f4bcc0 ffdcd4 fff6ea'),{s:115,rough:2,k:.3,n:.4})}
  else if(f[4]==1){for(y=-f[5];y<=f[5];y++)for(x=-f[5];x<=f[5];x++){a=Math.atan2(y*1.25,x)+k;r=Math.hypot(x,y*1.25)/f[5];var pt=Math.abs(Math.sin(a*3.5));if(r<.55+pt*.42){var c=pt<.3&&r>.3?1:r>.8?3:2;b.set(X+x,Y+y,s?pal('5c5890 7c78ac a49cc4 c4b8d4')[c]:pal('c89cb8 dcc0d0 fbeee6 ffffff')[c])}}b.rect(X-2,Y-1,4,3,hex(s?'c08c4c':'f8c040'));b.rect(X-1,Y-1,2,1,hex(s?'dcb068':'ffe888'))}
  else{for(y=-4;y<=4;y++)for(x=-4;x<=4;x++){a=Math.atan2(y,x);r=Math.hypot(x,y*1.15);if(r<3.1+Math.cos(a*6+k)*.9){c=r<1.3?0:y<-.5?2:1;b.set(X+x,Y+y,hex((s?['8a5434','b07c3c','d8a850']:['d07c28','f8c038','ffe878'])[c]))}}}})});
var PET=[];for(var i=0;i<60;i++)PET.push([hash(i,1,121)*W|0,(84+hash(i,2,121)*262)|0,hash(i,3,121)]);
draw('petalos',function(b){PET.forEach(function(e){b.set(e[0],e[1],hex(e[2]>.5?'fff4ea':'ffc4cc'));if(e[2]>.4)b.set(e[0]+1,e[1]+(e[2]>.7?1:0),hex('f0b0c0'))})});
// Águila lejana que planea; dos cuadros.
function eagle(n){return function(b){var X=236,Y=112;for(var i=-15;i<=15;i++){var u=Math.abs(i)/15,y=Math.round(-(n?Math.sin(u*2.6)*5-u*3:Math.sin(u*2.2)*3+u*1.5));b.rect(X+i,Y+y,1,u<.3?4:u<.75?3:2,INK)}b.rect(X-2,Y-1,5,6,INK);b.rect(X-3,Y+4,7,2,INK);b.rect(X+1,Y-3,3,3,hex('e8e0e0'));b.set(X+4,Y-2,hex('f0b040'))}}
draw('aguila0',eagle(0));draw('aguila1',eagle(1));

// Lo que solo se ve en lo oscuro.
function px(name){for(var i=0;i<spr.layerCount;i++)if(spr.layer(i).name==name)return spr.layer(i).cel(0).image.getImageData()}
var OV=['picos','columnas','arco','faroles','pino','columnas-cerca','columnas-frente','pradera','mar'].map(px);function cov(x,y){var i=((y|0)*W+(x|0))*4+3;return OV.some(function(d){return d[i]>0})}
draw('brillo-cielo',function(b){for(var i=0;i<330;i++){var x=hash(i,1,131)*W|0,y=hash(i,2,131)*230|0,c=hash(i,3,131),band=Math.abs(y-(150-x*.18));if(c<.5&&band>34||cov(x,y))continue;b.set(x,y,hex(c>.92?'dce6ff':c>.7?'8c9cd0':'566496'))}});
// Constelación del águila con las alas abiertas.
var ST=[[328,85,3],[341,90,2],[330,98,2],[330,114,3],[314,133,2],[330,136,2],[346,133,2]],LK=[[0,1],[1,2],[0,2],[2,3],[3,4],[3,5],[3,6],[4,5],[5,6]];
[-1,1].forEach(function(s){var n=ST.length,P=[[34,89,2],[72,80,3],[118,87,3],[98,98,2],[104,108,2],[78,107,2],[78,119,2],[50,113,2],[24,119,2]];P.forEach(function(p){ST.push([330+s*p[0],p[1],p[2]])});LK.push([2,n]);for(var i=0;i<P.length-1;i++)LK.push([n+i,n+i+1]);LK.push([n+P.length-1,3])});
draw('constelacion-lineas',function(b){LK.forEach(function(l){var a=ST[l[0]],c=ST[l[1]],n=Math.hypot(a[0]-c[0],a[1]-c[1]);for(var t=5;t<n-4;t++)if(t%3<2){var x=a[0]+(c[0]-a[0])*t/n,y=a[1]+(c[1]-a[1])*t/n;if(!cov(x,y))b.set(Math.round(x),Math.round(y),hex('5c78c0'))}})});
draw('constelacion',function(b){ST.forEach(function(s){var x=s[0],y=s[1];b.rect(x-1,y,3,1,hex('a8c4ff'));b.rect(x,y-1,1,3,hex('a8c4ff'));if(s[2]>2){b.rect(x-3,y,7,1,hex('6484cc'));b.rect(x,y-3,1,7,hex('6484cc'));b.rect(x-1,y-1,3,3,hex('b8d0ff'))}b.set(x,y,hex('ffffff'))})});
draw('brillo-faroles',function(b){[276,384].forEach(function(x){lamp(b,x,158)})});
draw('brillo-luz',function(b){var a=px('arco'),p=px('pradera'),c=px('caldero'),q=px('columnas-cerca');for(var y=130;y<H;y++)for(var x=150;x<470;x++){var i=(y*W+x)*4,d=Math.hypot(x-SX-4,(y-278)*1.5);if(c[i+3]){if(y<298||c[i]>200)b.set(x,y,[c[i]*.85,c[i+1]*.6,c[i+2]*.4]);continue}
  if(a[i+3]&&d<190){var s=x<SX?1:-1,e=0;for(var k=1;k<4;k++)if(!a[(y*W+x+s*k)*4+3]){e=1;break}if(e&&y>150||y>170&&y<174)b.set(x,y,[a[i]*.75,a[i+1]*.6,a[i+2]*.4]);continue}
  if(p[i+3]&&d<110){e=1-d/110+(fbm(x/12,y/4,132,3)-.5)*.8;e=clamp(Math.floor(e*4)/4,0,.75);if(e>0)b.set(x,y,[Math.min(255,p[i]*e*1.2+40*e),p[i+1]*e*.62,p[i+2]*e*.3])}}});
draw('luciernagas',function(b){for(var i=0;i<46;i++){var x=60+hash(i,1,133)*520,y=236+hash(i,2,133)*112;b.set(x,y,hex('fff0a0'));if(i%3==0){b.set(x+1,y,hex('d8c050'));b.set(x-1,y,hex('d8c050'));b.set(x,y+1,hex('d8c050'));b.set(x,y-1,hex('d8c050'))}}});
spr.saveAs(OUT,true);
