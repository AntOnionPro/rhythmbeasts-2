// capas: cielo nubes-lejos pajaros nubes campo camino granero cerca molino aspas0 aspas1 aspas2 aspas3 focos paja charco cerdo0 cerdo1 espigas semillas brillo-estrellas fiesta0 fiesta1 fiesta2 baile0 baile1 brillo-focos0 brillo-focos1 brillo-ojos notas luciernagas 
// Fondo de menú: la granja de día; de noche hay fiesta en el granero. 640x360.
var SX=210,SY=66,HOR=236;
var INK=hex('2c1830'),WHEAT=pal('8a4a20 b06c20 cc8c28 e6ac3c f8c858 ffe08c fff2c0'),GREEN=pal('1e4440 2e5e48 47804e 72a656 a4cc6c'),DIRT=pal('5a3444 7c4c4c a06c58 c08c68 d8ac84 ecccA4'.toLowerCase()),WOOD=pal('38202e 5e3a40 8a5848 b47c56 d8a66c f4d298'),RED=pal('4a1c34 6e2a42 96384c bc4c54 da6c64 f09880'),CREAM=pal('b08c98 d8b4ac f4dcc8 fff4e4'),ROOF=pal('2e2444 443660 624e80 846ea0 a894c0 ccbcd8');
function outline(b,c){var L=[];for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(!b.has(x,y)&&(b.has(x-1,y)||b.has(x+1,y)||b.has(x,y-1)||b.has(x,y+1)))L.push([x,y]);L.forEach(function(p){b.set(p[0],p[1],c)})}
function put(b,c){for(var i=0;i<W*H;i++)if(c.d[i*4+3])b.set(i%W,i/W|0,[c.d[i*4],c.d[i*4+1],c.d[i*4+2]])}
var SKY=pal('5c90e8 6c9cec 80aaf0 98b4f0 b0b8ec c8bce4 e0c0d4 f4c8c4');
draw('cielo',function(b){for(var y=0;y<250;y++)for(var x=0;x<W;x++){var n=fbm((x+y*1.4)/70,(y-x*.12)/11,3,5);b.set(x,y,ton(SKY,y/270+(n-.5)*.62+Math.exp(-Math.hypot(x-SX,(y-SY)*1.4)/120)*.14))}clean(b,2)});
var CUM=pal('9c9cdc b4a0d4 cca0c4 e4a8b0 f4c0b4 ffd8c8 fff2e6');
draw('nubes-lejos',function(b){towers(b,[[40,176,70],[140,200,70],[250,190,60],[330,170,50],[620,150,60]],11,pal('a4b0ec b0a8e0 c4a8d0 dcb0c0 f0c0b8 fcd4c8'),6,14)});
draw('nubes',function(b){towers(b,[[560,120,80],[380,160,56],[494,92,62],[436,66,56],[410,120,54]],21,CUM.slice(1).concat([CUM[6]]),9,23)});
draw('campo',function(b){var x,y;for(x=0;x<W;x++){var h=226+Math.sin(x/64)*4+Math.sin(x/23+2)*2;for(y=Math.round(h);y<HOR+4;y++)b.set(x,y,ton(pal('8484bc a090bc bc9cb8'),.3+(y-h)/22+(noise(x/7,y/3,31)-.5)*.5));var g=232-Math.pow(noise(x/9,1,32),2)*11-noise(x/2.5,1,33)*3+(x>120&&x<420?3:0);for(y=Math.round(g);y<HOR+4;y++)b.set(x,y,ton(pal('4a5c68 6a7c68 98986c'),.8-(y-g)/12+(noise(x/2,y/2,34)-.5)*.5))}
 // Trigo: pinceladas largas que crecen hacia adelante y manchas de sombra de nube.
 for(y=HOR;y<H;y++)for(x=0;x<W;x++){var d=y-HOR+2,n=noise(x/(1.6+d*.05),y/(1.1+d*.028),35),row=fbm(x/(12+d*.9),y/(2+d*.07),36,3),cl=fbm(x/90,y/22,37,2),t=.8-d/240+(n-.5)*.34+(row-.5)*.6-(cl>.56?.16:0);t-=clamp((x-430)/210,0,1)*clamp((y-280)/80,0,1)*.3;b.set(x,y,ton(WHEAT,t))}clean(b,1)});
function road(y){var d=y-268;return [214+Math.sin(d/30)*d*.34+d*.5,9+d*.44]}
draw('camino',function(b){for(var y=266;y<H;y++){var r=road(y);for(var x=0;x<W;x++){var u=(x-r[0])/r[1],e=1+(noise(x/3,y/2,41)-.5)*.3;if(Math.abs(u)>e)continue;var q=fbm(x/(4+(y-266)*.12),y/2.2,42,3),t=.62+(q-.5)*.8-u*.1;if(Math.abs(Math.abs(u)-.48)<.11)t-=.22;if(Math.abs(u)>e-.16)t-=.2;b.set(x,y,ton(DIRT,t))}
  // Hierba en la orilla y al centro.
  [-1,1].forEach(function(s){var X=r[0]+s*r[1];for(var i=0;i<3;i++){var h=2+hash(y,i+s,43)*(y-250)*.09;b.line(X+s*i*2,y,X+s*i*2+(hash(y,i,44)-.5)*3,y-h,1,GREEN[1+(hash(y,i+s*3,45)*4|0)])}});if(hash(y,1,46)>.45){var h=1+hash(y,2,46)*4;x=r[0]+(hash(y,3,46)-.5)*r[1]*.4;b.line(x,y,x+1,y-h,1,GREEN[2+(y%3)])}}clean(b,1)});
// Granero de lejos y granero principal.
var F=[[166,270],[166,204],[180,164],[213,140],[246,164],[260,204],[260,270]];
draw('granero',function(b){var x,y,m=mask(F);
 // Granero pequeño, al fondo.
 b.rect(120,226,24,16,RED[2]);for(x=122;x<144;x+=4)b.rect(x,226,1,16,RED[1]);poly(b,[[118,227],[124,214],[132,208],[140,214],[146,227]],function(x,y){return RED[y<212?4:3]});poly(b,[[132,207],[152,209],[162,227],[146,227],[140,214]],function(x,y){return ROOF[(x+y)%5==0?1:2]});b.rect(146,227,14,14,RED[1]);b.rect(128,230,8,12,CREAM[2]);b.rect(130,232,4,10,INK);
 // Silo.
 for(y=166;y<264;y++)for(x=330;x<354;x++){var u=(x-341.5)/12;if(y<180&&Math.abs(u)>Math.sqrt(Math.max(0,1-Math.pow((180-y)/14,2))))continue;var t=.62-u*.42-Math.abs(u)*.12;if(y<180){b.set(x,y,ton(ROOF,t+.1));continue}if((y-180)%12==0)t-=.28;b.set(x,y,ton(pal('5c5480 7c749c 9c98b8 bcb8cc dcd4dc f4ece8'),t+(noise(x/2,y/9,51)-.5)*.14))}
 // Costado y techo.
 poly(b,[[260,204],[336,206],[336,262],[260,270]],function(x,y){return ton(RED,(x%6==0?.02:.24)+(noise(x,y/12,52)-.5)*.2)});
 [[276,222],[306,222]].forEach(function(w){b.rect(w[0],w[1],16,17,CREAM[1]);b.rect(w[0]+2,w[1]+2,12,13,hex('3a1c38'));b.rect(w[0]+7,w[1]+2,2,13,CREAM[0]);b.rect(w[0]+2,w[1]+8,12,1,CREAM[0])});
 function tiles(P,l){poly(b,P,function(x,y){var r=y>>2,q=(x+(r%2)*4)>>3;return ton(ROOF,l+(hash(q,r,53)-.5)*.24-(y%4==3?.2:0)-((x+(r%2)*4)%8==0?.12:0))})}
 tiles([[213,138],[246,162],[326,166],[296,143]],.68);tiles([[246,162],[263,206],[342,208],[326,166]],.44);b.line(246,163,326,167,1,ROOF[0]);b.line(262,207,342,209,2,ROOF[0]);b.line(214,138,296,143,1,ROOF[5]);
 // Frente.
 for(y=138;y<270;y++)for(x=164;x<262;x++)if(m[y*W+x])b.set(x,y,ton(RED,(x%7==0?.24:.62)+(hash(x/7|0,1,54)-.5)*.14+(noise(x/1.4,y/14,55)-.5)*.24-clamp((y-240)/70,0,1)*.2+(x%7==1?.12:0)));
 function trim(p,q,w){b.line(p[0],p[1]+1,q[0],q[1]+1,w+2,INK);b.line(p[0],p[1],q[0],q[1],w,CREAM[2]);b.line(p[0]-1,p[1]-1,q[0]-1,q[1]-1,1,CREAM[3])}
 trim(F[2],F[1],4);trim(F[3],F[2],4);trim(F[4],F[5],4);trim(F[3],F[4],4);b.rect(165,204,4,66,CREAM[3]);b.rect(258,204,4,66,CREAM[1]);b.rect(262,204,1,66,INK);b.rect(168,203,90,3,CREAM[2]);b.rect(168,206,90,1,RED[0]);
 b.rect(200,162,26,28,CREAM[2]);b.rect(199,162,1,29,INK);b.rect(226,162,1,29,INK);b.rect(199,161,28,1,INK);b.rect(199,190,28,1,INK);b.rect(203,165,20,22,hex('3a1c38'));for(x=203;x<223;x++){var e=7+Math.sin((x-203)/20*3.14)*6+noise(x/3,1,56)*3;for(var j=0;j<e;j++)b.set(x,186-j,ton(WHEAT,.25+j/e*.5+(noise(x/2,j,57)-.5)*.6))}
 // Portón cerrado, con aspas crema.
 b.rect(187,217,52,53,INK);[188,214].forEach(function(X){for(y=218;y<270;y++)for(x=X;x<X+24;x++)b.set(x,y,ton(RED,(x%6==0?.12:.4)+(noise(x,y/9,58)-.5)*.2));b.rect(X,218,24,3,CREAM[2]);b.rect(X,267,24,3,CREAM[1]);b.rect(X,218,3,52,CREAM[2]);b.rect(X+21,218,3,52,CREAM[1]);b.line(X+3,221,X+20,266,3,CREAM[1]);b.line(X+20,221,X+3,266,3,CREAM[2])});
 b.rect(212,128,2,11,INK);b.rect(206,131,14,1,INK);b.rect(210,122,6,4,RED[3]);b.rect(215,119,4,4,RED[4]);b.rect(207,120,3,4,RED[3]);b.set(219,121,WHEAT[4]);b.rect(216,118,2,1,RED[5]);
 for(x=150;x<360;x++){if(x>190&&x<238)continue;var h=5+hash(x,4,59)*9;b.line(x,274+hash(x,1,59)*3,x+(hash(x,2,59)-.5)*4,270-h*.8,1,WHEAT[1+(hash(x,3,59)*5|0)])}});
// Molino de viento: torre y cuatro giros de las aspas.
var MX=66,MY=128;
draw('molino',function(b){[[-1,1],[1,1]].forEach(function(s){b.line(MX+s[0]*3,MY+6,MX+s[0]*20,284,3,WOOD[s[0]<0?3:1]);b.line(MX+s[0]*3-1,MY+6,MX+s[0]*20-1,284,1,WOOD[s[0]<0?5:3])});for(var i=0;i<6;i++){var y0=MY+16+i*23,y1=y0+23,w0=3+(y0-MY-6)*.11,w1=3+(y1-MY-6)*.11;b.line(MX-w0,y0,MX+w1,y1,1,WOOD[2]);b.line(MX+w0,y0,MX-w1,y1,1,WOOD[3]);b.rect(MX-w0,y0,w0*2,2,WOOD[4])}b.rect(MX-7,MY+6,15,3,WOOD[3]);b.rect(MX-7,MY+6,15,1,WOOD[5]);
 b.line(MX+2,MY,MX+28,MY-3,2,WOOD[2]);poly(b,[[MX+24,MY-10],[MX+42,MY-14],[MX+42,MY+7],[MX+24,MY+2]],function(x,y){return RED[y<MY-6?4:y<MY?3:2]});outline(b,INK)});
for(var k=0;k<4;k++)draw('aspas'+k,function(b){for(var y=-27;y<=27;y++)for(var x=-27;x<=27;x++){var r=Math.hypot(x,y),a=(Math.atan2(y,x)/6.2832*12+k/4+24)%1;if(r<26.5&&r>7&&a<.62){b.set(MX+x,MY+y,ton(pal('8c84a8 b0a8c0 d4ccd4 f4ece4'),.86-a*.9+(r>24.5?-.3:0)-(x+y)/140))}else if(r>17&&r<18.4||r<4.4)b.set(MX+x,MY+y,r<4.4?WOOD[r<2?4:2]:hex('5c5480'))}outline(b,INK)});
draw('cerca',function(b){function rail(x0,y0,x1,y1,h){for(var i=0;i<=8;i++){}[.3,.68].forEach(function(f){b.line(x0,y0-h*f,x1,y1-h*f,3,WOOD[2]);b.line(x0,y0-h*f-1,x1,y1-h*f-1,1,WOOD[5])});for(i=0;i<=4;i++){var x=x0+(x1-x0)*i/4,y=y0+(y1-y0)*i/4;for(var j=0;j<h;j++)for(var u=0;u<5;u++)b.set(x+u-2,y-j,WOOD[clamp(4-u+(noise(x+u,j/6,61)>.6?1:0),1,5)]);b.rect(x-2,y-h,5,1,WOOD[5])}}
 rail(-6,306,150,286,24);rail(290,282,430,292,20);outline(b,INK)});
// Rollos de paja y espantapájaros.
draw('paja',function(b){[[112,316,21],[392,302,15]].forEach(function(p,k){var R=p[2];for(var y=-R;y<=R;y++)for(var x=-R;x<=R*1.7;x++){var cx=clamp(x,0,R*.7),r=Math.hypot((x-cx)*1.25,y)/R;if(r>1)continue;var f=Math.hypot(x*1.25,y)/R<1,q=Math.hypot(x*1.25,y),t=f?.62+((q+noise(x/3,y/3,62)*2)%5<1.6?-.26:0)-y/R*.12:.5-y/R*.4+(noise(x/5,y/1.3,63)-.5)*.5;b.set(p[0]+x,p[1]+y,ton(WHEAT,t))}});outline(b,INK);
 // Hierba al pie.
 for(var i=0;i<60;i++){var x=88+hash(i,1,64)*62,h=3+hash(i,2,64)*7;b.line(x,340,x,338-h,1,WHEAT[1+(i%4)])}for(i=0;i<40;i++){x=376+hash(i,1,65)*44;h=2+hash(i,2,65)*5;b.line(x,319,x,317-h,1,WHEAT[1+(i%3)])}});
// Postes con cable de focos: apagados de día.
var CORD=[[66,112,212,136,20],[213,136,372,196,26],[372,196,449,158,18]],BULB=[];CORD.forEach(function(c,k){var n=Math.round(Math.hypot(c[2]-c[0],c[3]-c[1])/15);for(var i=1;i<n;i++){var u=i/n;BULB.push([Math.round(c[0]+(c[2]-c[0])*u),Math.round(c[1]+(c[3]-c[1])*u+c[4]*4*u*(1-u))+2])}});
draw('focos',function(b){[[372,194,284],[449,156,272]].forEach(function(p){for(var y=p[1];y<p[2];y++)for(var i=0;i<4;i++)b.set(p[0]-2+i,y,WOOD[4-i]);b.rect(p[0]-4,p[1],8,2,WOOD[5])});CORD.forEach(function(c){for(var t=0;t<=1;t+=.003)b.set(Math.round(c[0]+(c[2]-c[0])*t),Math.round(c[1]+(c[3]-c[1])*t+c[4]*4*t*(1-t)),INK)});BULB.forEach(function(p){b.rect(p[0]-1,p[1]-1,3,1,INK);b.rect(p[0]-1,p[1],3,3,hex('f4ece4'));b.set(p[0],p[1]+3,hex('d4c4cc'));b.set(p[0]-1,p[1],hex('ffffff'))})});
// Charco de lodo con el cerdo asomado.
var PX=292,PY=330,MUD=pal('3a1e28 58303a 7c4a40 a06c50 c8986c e8c494');
function inmud(x,y){return Math.pow((x-PX)/66,2)+Math.pow((y-PY-6)/15,2)+(noise(x/9,y/4,71)-.5)*.5<1}
draw('charco',function(b){for(var y=PY-14;y<PY+28;y++)for(var x=PX-80;x<PX+80;x++){if(!inmud(x,y))continue;var e=!inmud(x,y-2),e2=!inmud(x,y+2),n=noise(x/10,y/1.7,72),r=Math.hypot((x-PX)/1.0,(y-PY-7)*3.4),t=.36+(n-.5)*.4+(e?-.3:0)+(e2?.3:0);if(Math.abs(r-34)<2||Math.abs(r-48)<1.6)t+=.24;if(n>.8)t=.95;b.set(x,y,ton(MUD,t))}clean(b,1)});
var SKIN=pal('8a3458 b05074 d06f8c ec97a4 f9b8b6 ffd8cd'),LN=hex('4a1838');
for(k=0;k<2;k++)draw('cerdo'+k,function(b){function ell(cx,cy,rx,ry,p,o,n){for(var y=Math.floor(cy-ry);y<=cy+ry;y++)for(var x=Math.floor(cx-rx);x<=cx+rx;x++){if(y>PY+7+Math.sin(x/4)*.8)continue;var u=(x-cx)/rx,v=(y-cy)/ry;if(Math.pow(Math.abs(u),n||2)+Math.pow(Math.abs(v),n||2)<=1)b.set(x,y,ton(p,(o||.6)-u*.24-v*.36))}}
 [-1,1].forEach(function(s){ell(PX+s*17,PY-22,8,8,[LN]);ell(PX+s*17,PY-22,7,7,SKIN,.62);ell(PX+s*17,PY-21,3.6,4,SKIN,.2)});ell(PX,PY-4,26,20,[LN],0,2.8);ell(PX,PY-4,25,19,SKIN,.62,2.8);
 // Cejas, ojos, hocico.
 [-1,1].forEach(function(s){var X=PX+s*10;b.rect(X-4,PY-15+(k?1:0),8,2,hex('24162c'));if(k){b.rect(X-3,PY-7,6,2,hex('24162c'));b.rect(X-4,PY-8,1,1,hex('24162c'));b.rect(X+3,PY-8,1,1,hex('24162c'))}else{b.rect(X-2,PY-11,5,9,hex('24162c'));b.rect(X-3,PY-10,7,7,hex('24162c'));b.rect(X-1,PY-10,2,3,hex('fff8ee'))}});
 ell(PX,PY+3,13,7,[LN],0,3);ell(PX,PY+3,12,6,pal('c98a90 eec0b0 fbe0cc fff1df'),.66,3);[-1,1].forEach(function(s){b.rect(PX+s*4-1,PY+1,3,4,hex('a03a5c'))});
 // Salpicaduras y onda alrededor.
 [[-19,-9,5,3],[-22,-6,3,3],[16,2,6,2],[8,-21,5,2]].forEach(function(p){b.rect(PX+p[0],PY+p[1],p[2],p[3],MUD[2]);b.rect(PX+p[0],PY+p[1],p[2]-1,1,MUD[4])});for(var x=-31;x<=31;x++){var y=PY+7+Math.round(Math.sqrt(Math.max(0,1-x*x/961))*3);if((x+40)%9<7)b.rect(PX+x,y,1,1,MUD[5]);b.set(PX+x,y+1,MUD[1])}});
// Trigo de primer plano: espigas altas en las esquinas.
draw('espigas',function(b){var L=[];for(var i=0;i<330;i++){var side=hash(i,1,81)<.42,x=side?Math.pow(hash(i,2,81),1.5)*190-6:646-Math.pow(hash(i,2,81),1.3)*250,e=side?1-x/190:1-(640-x)/250;L.push([x,(12+hash(i,3,81)*26)*(.35+e*.9)+4,(hash(i,4,81)-.3)*.4,hash(i,5,81),side])}L.sort(function(a,c){return c[1]-a[1]});
 L.forEach(function(l){var h=l[1],dk=l[4]?0:1;for(var t=0;t<h;t++)b.rect(Math.round(l[0]+l[2]*t*t/h*1.4),362-t,t<h*.5?2:1,1,WHEAT[clamp((t<h*.4?0:t<h*.8?1:2)-(dk&&t>h*.4?1:0),0,6)]);for(t=0;t<9;t++){var X=Math.round(l[0]+l[2]*Math.pow(h+t,2)/h*1.4),c=clamp(3+Math.floor(l[3]*2.4)-dk,1,6);b.rect(X-1,362-h-t,t>6?1:3,1,WHEAT[t%3==0?c-1:c]);if(t%3==1)b.set(X-2,361-h-t,WHEAT[c+1>6?6:c+1])}b.line(X,353-h,X+1,349-h,1,WHEAT[2-dk])})});
var PET=[];for(var i=0;i<46;i++)PET.push([hash(i,1,91)*W|0,(100+hash(i,2,91)*246)|0]);
draw('semillas',function(b){PET.forEach(function(p,i){b.set(p[0],p[1],hex(i%2?'fff2d0':'ffdc90'));if(i%3==0)b.set(p[0]+1,p[1],hex('ffe8b0'))})});
// Pájaros lejanos.
draw('pajaros',function(b){[[300,112],[312,106],[322,114],[336,108]].forEach(function(p){b.line(p[0]-3,p[1]-1,p[0],p[1]+1,1,hex('4c4470'));b.line(p[0],p[1]+1,p[0]+3,p[1]-1,1,hex('4c4470'))})});

// Lo que solo se ve en lo oscuro: la fiesta.
function px(name){for(var i=0;i<spr.layerCount;i++)if(spr.layer(i).name==name)return spr.layer(i).cel(0).image.getImageData()}
var OV=['granero','molino','cerca','paja','focos','aspas0'].map(px),FR=['cerca','paja','focos','charco'].map(px);var PG=px('cerdo0');function cov(L,x,y){var i=((y|0)*W+(x|0))*4+3;return L.some(function(d){return d[i]>0})}
draw('brillo-estrellas',function(b){for(var i=0;i<170;i++){var x=hash(i,1,101)*W|0,y=hash(i,2,101)*180|0;if(!cov(OV,x,y))b.set(x,y,hex(hash(i,3,101)>.85?'dce0ff':'6c78a8'))}});
var PARTY=[['ff4fa8','ffb0d8','8c1c60'],['3cc8ff','c0f0ff','14507c'],['ffc040','fff0b0','8c4c14']];
PARTY.forEach(function(P,k){draw('fiesta'+k,function(b){var A=hex(P[0]),L=hex(P[1]),D=hex(P[2]),x,y,g=px('camino'),f=px('campo');
 // Haces que salen por la ventana del pajar.
 for(y=78;y<186;y++)for(x=60;x<370;x++){if(cov(OV,x,y))continue;var a=Math.atan2(x-213,186-y),r=Math.hypot(x-213,186-y);[-.72,-.2,.42,.95].forEach(function(q,j){var c=q+(k-1)*.17;var e=Math.floor((1-r/(134-(j%2)*18))*6+.6)/6;if(Math.abs(a-c)<.055&&e>0)b.set(x,y,D.map(function(v){return Math.round(26+(v-26)*e)}))})}
 // Portón abierto, ventanas y rendijas.
 for(y=219;y<270;y++)for(x=189;x<237;x++){r=Math.hypot((x-213)/26,(y-262)/46);b.set(x,y,r<.5?L:r<.95?A:D.map(function(v,i){return (v+A[i])>>1}))}
 for(y=165;y<187;y++)for(x=203;x<223;x++)b.set(x,y,Math.hypot(x-213,y-184)<13?L:A);
 [[276,222],[306,222]].forEach(function(w,j){for(y=2;y<15;y++)for(x=2;x<14;x++)if(x!=7&&x!=8&&y!=8)b.set(w[0]+x,w[1]+y,y>9?L:A)});
 for(x=175;x<256;x+=7)for(y=172;y<216;y++)if(mask1(x,y)&&noise(x,y/7,111)>.45&&(x<200||x>226||y>191))b.set(x,y,D.map(function(v,i){return (v+A[i])>>1}));for(y=222;y<266;y++)[172,179,245,252].forEach(function(x){if(noise(x,y/7,112)>.42)b.set(x,y,D.map(function(v,i){return (v+A[i])>>1}))});
 // Luz sobre el camino y el trigo, y reflejo en el lodo.
 for(y=270;y<H;y++)for(x=90;x<470;x++){var R=road(y),u=Math.abs(x-R[0])/(R[1]*1.25+4),z=1-(y-270)/84-u*.62+(fbm(x/11,y/3,113,3)-.5)*.55,i=(y*W+x)*4,lum=(f[i]+f[i+1])/460;if(g[i+3])lum=(g[i]+g[i+1])/400;if(cov(FR.slice(0,3).concat([PG]),x,y))continue;if(inmud(x,y)){if(noise(x/9,y/1.3,114)>.6+Math.abs(x-PX)/220)b.set(x,y,A.map(function(v){return Math.round(v*.8)}));continue}z=Math.floor(z*4)/4;if(z>0)b.set(x,y,A.map(function(v){return Math.round(v*z*.75*lum)}))}})});
function mask1(x,y){return x>172&&x<254&&y>(x<213?164+(180-x)*1.4:164+(x-246)*1.4)&&y>140+Math.abs(x-213)*.75}
// Siluetas que bailan en el portón: panda, lobo y águila.
for(k=0;k<2;k++)draw('baile'+k,function(b){var C=hex('140818');function el(x,y,rx,ry){for(var v=-ry;v<=ry;v++)for(var u=-rx;u<=rx;u++)if(u*u/rx/rx+v*v/ry/ry<=1.05&&x+u>188&&x+u<237&&y+v<270)b.set(Math.round(x+u),Math.round(y+v),C)}
 function guy(x,s,h,up){var y=h-(up?3:0);el(x,y+3,5,6);el(x,y-6,5,4);b.rect(x-4,y+8,3,270-y-8,C);b.rect(x+2,y+8,3,270-y-8,C);var q=up?-1:1;b.line(x-4,y,x-9,y+q*(up?9:3),2,C);b.line(x+4,y,x+9,y-(up?2:9),2,C);if(s==0){el(x-4,y-10,2,2);el(x+4,y-10,2,2)}if(s==1){b.line(x-3,y-9,x-4,y-14,2,C);b.line(x+3,y-9,x+4,y-14,2,C);b.line(x+4,y+7,x+9,y+1,3,C)}if(s==2){b.rect(x+4,y-6,4,2,C);b.line(x-4,y,x-10,y+(up?-6:5),4,C)}}
 guy(199,1,254,k==0);guy(214,0,256,k==1);guy(228,2,255,k==0)});
[0,1].forEach(function(k){draw('brillo-focos'+k,function(b){BULB.forEach(function(p,i){if(i%2!=k)return;var c=[['ffd070','8c5420'],['ff70b0','7c2450'],['60d0ff','1c4c78'],['90f080','2c6c38']][(i>>1)%4];for(var y=-4;y<=5;y++)for(var x=-4;x<=4;x++)if(Math.hypot(x,y-1)<4.4)b.set(p[0]+x,p[1]+y,hex(c[1]).map(function(v){return Math.round(v*.6)}));b.rect(p[0]-1,p[1],3,4,hex(c[0]));b.rect(p[0],p[1]+1,1,2,hex('ffffff'))})})});
draw('brillo-ojos',function(b){[-1,1].forEach(function(s){b.rect(PX+s*10-1,PY-10,2,3,hex('fff8ee'));b.set(PX+s*10+1,PY-5,hex('b0a0b0'))})});
// Notas de música que salen del granero.
var NOTE=[['..###','..#.#','..#..','###..','###..'],['.#####','.#...#','.#...#','##..##','##..##']];
draw('notas',function(b){[[180,112,0],[246,96,1],[262,128,0],[204,88,1],[160,92,1],[290,104,0],[228,118,0]].forEach(function(p,i){NOTE[p[2]].forEach(function(r,j){for(var x=0;x<r.length;x++)if(r[x]=='#')b.set(p[0]+x,p[1]+j,hex(['ffc0e0','b0e8ff','ffe8a0'][i%3]))})})});
draw('luciernagas',function(b){for(var i=0;i<44;i++){var x=20+hash(i,1,121)*600,y=246+hash(i,2,121)*106;b.set(x,y,hex('f4ff9c'));if(i%3==0)[[1,0],[-1,0],[0,1],[0,-1]].forEach(function(d){b.set(x+d[0],y+d[1],hex('a8c040'))})}});
spr.saveAs(OUT,true);
