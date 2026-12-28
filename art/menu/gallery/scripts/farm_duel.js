// capas: cielo nubes tormenta campo granero cerca lobo charcos cerdo puno fuego0 fuego1 fuego2 fuego3 fuego4 fuego5 hierba lluvia-lejos lluvia-cerca salpicaduras brillo-luz brillo-ojos brillo-farol brillo-rayo 
// Fondo de menú: duelo en la granja. Cámara a la altura de la cintura del cerdo. 640x360.
var SX=600,SY=40,HOR=226;
function curve(P){var o=[],n=P.length;for(var i=0;i<n;i++){var a=P[(i+n-1)%n],b=P[i],c=P[(i+1)%n],d=P[(i+2)%n];if(b[2])a=b;if(c[2])d=c;for(var k=0;k<8;k++){var t=k/8,q=t*t,r=q*t;o.push([0,1].map(function(j){return .5*(2*b[j]+(c[j]-a[j])*t+(2*a[j]-5*b[j]+4*c[j]-d[j])*q+(3*b[j]-a[j]-3*c[j]+d[j])*r)}))}}return o}
function shape(P){return mask(curve(P))}
function rim(b,m,c,w){for(var k=0;k<(w||1);k++){var L=[];for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(!m[y*W+x]&&((x&&m[y*W+x-1])||(x<W-1&&m[y*W+x+1])||(y&&m[y*W+x-W])||(y<H-1&&m[y*W+x+W])))L.push(y*W+x);L.forEach(function(i){m[i]=1;b.set(i%W,i/W|0,c)})}}
// Volumen: infla la silueta y la ilumina desde arriba a la derecha, por zonas planas.
function vol(b,m,p,R,o){o=o||{};var x,y,i,x0=W,x1=0,y0=H,y1=0;for(i=0;i<m.length;i++)if(m[i]){x=i%W;y=i/W|0;if(x<x0)x0=x;if(x>x1)x1=x;if(y<y0)y0=y;if(y>y1)y1=y}
 var w=x1-x0+3,h=y1-y0+3,d=new Float32Array(w*h),M=function(X,Y){X+=x0-1;Y+=y0-1;if(X<0||Y<0||X>=W||Y>=H)return at(m,clamp(X,0,W-1),clamp(Y,0,H-1))&&false||(m[clamp(Y,0,H-1)*W+clamp(X,0,W-1)]>0);return m[Y*W+X]>0};
 for(y=0;y<h;y++)for(x=0;x<w;x++){i=y*w+x;d[i]=M(x,y)?999:0;if(d[i]){var e=(x0==0&&x==0)||(y0==0&&y==0);if(e)continue;if(x)d[i]=Math.min(d[i],d[i-1]+1);if(y){d[i]=Math.min(d[i],d[i-w]+1);if(x)d[i]=Math.min(d[i],d[i-w-1]+1.4);if(x<w-1)d[i]=Math.min(d[i],d[i-w+1]+1.4)}}}
 for(y=h-1;y>=0;y--)for(x=w-1;x>=0;x--){i=y*w+x;if(!d[i])continue;if(x<w-1)d[i]=Math.min(d[i],d[i+1]+1);if(y<h-1){d[i]=Math.min(d[i],d[i+w]+1);if(x)d[i]=Math.min(d[i],d[i+w-1]+1.4);if(x<w-1)d[i]=Math.min(d[i],d[i+w+1]+1.4)}}
 for(i=0;i<d.length;i++){var q=1-Math.min(1,d[i]/R);d[i]=Math.sqrt(Math.max(0,1-q*q))*R}
 var r=Math.max(1,Math.round(R*.22));for(var pass=0;pass<4;pass++){var n=new Float32Array(w*h),st=pass%2?w:1;for(y=0;y<h;y++)for(x=0;x<w;x++){var s=0,c=0;for(var k=-r;k<=r;k++){var X=pass%2?x:x+k,Y=pass%2?y+k:y;if(X<0||Y<0||X>=w||Y>=h)continue;s+=d[Y*w+X];c++}n[y*w+x]=s/c}d=n}
 for(y=1;y<h-1;y++)for(x=1;x<w-1;x++){var gx=x+x0-1,gy=y+y0-1;if(gx<0||gy<0||gx>=W||gy>=H||!m[gy*W+gx])continue;i=y*w+x;var dx=d[i-1]-d[i+1],dy=d[i-w]-d[i+w],l=Math.sqrt(dx*dx+dy*dy+1.6),t=(o.base===undefined?.52:o.base)+(dx*.6-dy*-.78*1)/l*0+((dx/l)*.58+(dy/l)*-.8)*(o.k||.42);
  if(o.fur)t+=(noise((gx+gy*.5)/2.2,gy/6,o.fur)-.5)*.2;if(o.f)t+=o.f(gx,gy);b.set(gx,gy,ton(p,t))}}

var SKY=pal('4f86e0 5f96ea 74a8f0 8abaf4 a4caf6 c0dcf8 e0ecf8 fff4dc');
draw('cielo',function(b){for(var y=0;y<250;y++)for(var x=0;x<W;x++){var r=Math.hypot(x-SX,(y-SY)*1.1),n=fbm(x/50,y/9,3,4);b.set(x,y,ton(SKY,.1+y/250*.52+Math.exp(-r/70)*.6+(n-.5)*.22))}clean(b,2);
 for(y=0;y<170;y++)for(x=440;x<W;x++){var d=Math.hypot(x-SX,y-SY),a=Math.atan2(y-SY,x-SX),q=noise(a*5+20,1,6)*34+noise(a*13+50,2,6)*12;if(d<24+q*.35)b.set(x,y,SKY[7]);else if(d<36+q)b.set(x,y,SKY[6]);else if(d<58+q*1.5)b.set(x,y,SKY[5])}
 for(y=-19;y<=19;y++)for(x=-19;x<=19;x++){d=Math.hypot(x,y);if(d<18.5)b.set(SX+x,SY+y,hex(d<15.5?'fffdf2':'ffeeb0'))}});
var CUM=pal('8a8fd0 a49cd8 c4a4d0 e0aebe f2bdb4 fcd6c8 fff0e2');
draw('nubes',function(b){towers(b,[[236,118,58],[300,150,60],[392,64,50],[430,104,56],[350,140,50],[480,150,44],[200,168,50]],11,CUM,8,21)});
// Solo se ve en lo oscuro: el cielo de tormenta.
var STM=pal('0c0e1c 1c2034 30364e 4a5270 6c7694 98a2bc c8d0e0');
draw('tormenta',function(b){for(var y=0;y<HOR+8;y++)for(var x=0;x<W;x++){var wx=(fbm(x/40,y/26,21,3)-.5)*60,n=fbm((x+wx)/58,(y+wx*.3)/22,22,5),up=fbm((x+wx+3)/58,(y+wx*.3-4)/22,22,5);b.set(x,y,ton(STM,.34+(n-.5)*1.5+(n-up)*3.4-(1-y/HOR)*.14+clamp((y-170)/60,0,1)*.22))}clean(b,2)});

var WHEAT=pal('a4641e c0801f dca032 f0ba48 fcd068 ffe8a6'),GREEN=pal('1e4440 2e5e48 47804e 72a656 a4cc6c'),DIRT=pal('4a2c3a 6a4244 8a5a50 aa7a60 c89c78 e0bc94'),WOOD=pal('38202e 5e3a40 8a5848 b47c56 d8a66c f4d298'),INK=hex('2c1830');
draw('campo',function(b){var x,y;for(x=0;x<W;x++){var h=212+Math.sin(x/58)*4+Math.sin(x/21+2)*2;for(y=Math.round(h);y<236;y++)b.set(x,y,ton(pal('7c86b8 98a0c4 b4b4c8'),.3+(y-h)/26+(noise(x/7,y/3,31)-.5)*.5));var g=221-Math.pow(noise(x/9,1,32),2)*10-noise(x/2.5,1,33)*3;for(y=Math.round(g);y<236;y++)b.set(x,y,ton(pal('3e6458 5a8060 86a068'),.8-(y-g)/13+(noise(x/2,y/2,34)-.5)*.5))}
 // Trigo mojado, en hileras hacia el horizonte.
 for(y=HOR;y<272;y++)for(x=0;x<W;x++){var d=y-HOR+3,n=noise(x/(1.2+d*.05),y/(1.5+d*.08),35),row=noise(x/(8+d*1.6),d/2.4,36);b.set(x,y,ton(WHEAT,.74-(y-HOR)/130+(n-.5)*.42+(row-.5)*.44))}clean(b,1);
 for(y=258;y<H;y++)for(x=0;x<W;x++){var e=262+(noise(x/15,3,37)-.5)*7;if(y<e)continue;d=(y-HOR);var q=fbm(x/(4+d*.17),y/(1.4+d*.03),38,4),gr=fbm(x/(13+d*.3),y/(4+d*.05),39,3);b.set(x,y,gr>.55?ton(GREEN,.5+(q-.5)*1.1-(y-262)/420):ton(DIRT,.62+(q-.5)*.8-(y-262)/260))}
 for(x=0;x<W;x+=2){e=262+(noise(x/15,3,37)-.5)*7;h=4+hash(x,1,40)*8;b.line(x,e+1,x+(hash(x,2,40)-.5)*4,e-h,1,WHEAT[2+Math.floor(hash(x,3,40)*4)])}
});
var RED=pal('3c1830 5a2440 7c2e48 9c4052 bc5660 da7470'),CREAM=pal('a4808c c8a49c e8c8b4 fbead4'),ROOF=pal('2e2444 443660 5e4c7c 7e6c9c a694bc');
draw('granero',function(b){var F=[[466,268],[466,166],[490,112],[556,78],[622,112],[646,166],[646,268]],m=mask(F),x,y;
 // Costado en sombra y techo.
 for(y=80;y<268;y++)for(x=438;x<470;x++){var e=172-(x-438)*.1;if(y>e)b.set(x,y,ton(RED,(x%7==0?.02:.2)+(noise(x,y/12,51)-.5)*.2))}
 for(y=78;y<268;y++)for(x=460;x<W;x++)if(m[y*W+x])b.set(x,y,ton(RED,x%8==0?.12:.42+(hash(x>>3,1,52)-.5)*.16+(noise(x/1.4,y/14,53)-.5)*.3-(x%8==7?.1:0)-clamp((y-215)/60,0,1)*.2));
 // Tablas rotas o descoloridas.
 for(var i=0;i<18;i++){x=468+(hash(i,1,54)*20|0)*8;y=110+hash(i,2,54)*150|0;for(var j=0;j<6+hash(i,3,54)*14;j++)for(var k=1;k<7;k++)if(m[(y+j)*W+x+k]&&y+j<268)b.set(x+k,y+j,RED[k==6?3:4])}
 // Alero que baja hacia el fondo.
 poly(b,[[466,166],[490,112],[556,78],[548,74],[474,106],[434,170],[434,176],[466,172]],function(x,y){return ton(ROOF,.6-((y>>2)%2?.12:0)+(hash(x>>2,y>>2,55)-.5)*.4)});
 function trim(x0,y0,x1,y1,w){b.line(x0,y0+1,x1,y1+1,w+2,INK);b.line(x0,y0,x1,y1,w,CREAM[2]);b.line(x0+1,y0-w*.4,x1+1,y1-w*.4,1,CREAM[3])}
 [[556,78,490,112],[490,112,466,166],[556,78,622,112],[622,112,646,166]].forEach(function(l){trim(l[0],l[1],l[2],l[3],4)});b.rect(464,168,5,100,CREAM[1]);b.rect(467,168,2,100,CREAM[2]);b.rect(469,168,1,100,INK);b.rect(470,170,176,3,CREAM[1]);b.rect(470,173,176,1,INK);
 // Ventana del pajar.
 b.rect(538,116,36,36,INK);b.rect(539,117,34,34,CREAM[2]);b.rect(542,120,28,28,hex('2a1430'));for(x=542;x<570;x++){e=10+Math.sin((x-542)/28*3.14)*7+noise(x/3,1,56)*4;for(j=0;j<e;j++)b.set(x,147-j,ton(WHEAT,.2+j/e*.5+(noise(x/2,j,57)-.5)*.6))}
 // Portón.
 b.rect(504,196,104,72,INK);for(y=199;y<268;y++)for(x=507;x<605;x++)b.set(x,y,ton(RED,(x%8==0?.0:.22)+(noise(x,y/9,58)-.5)*.2));[[507,199,553,266],[553,199,507,266],[558,199,604,266],[604,199,558,266]].forEach(function(l){b.line(l[0],l[1],l[2],l[3],3,CREAM[0])});[504,553,604].forEach(function(x){b.rect(x,196,4,72,CREAM[0])});b.rect(504,196,104,3,CREAM[1]);
 // Veleta y farol.
 b.rect(555,64,2,12,INK);b.rect(549,66,14,1,INK);[[553,58,6,4],[557,55,4,4],[550,57,3,3]].forEach(function(p){b.rect(p[0],p[1],p[2],p[3],RED[4])});b.rect(561,57,2,1,WHEAT[4]);
 b.line(464,182,450,182,2,WOOD[1]);b.rect(449,183,2,4,INK);b.rect(445,187,9,13,INK);b.rect(446,188,7,11,hex('f8b850'));b.rect(448,190,3,7,hex('fff0b0'));b.rect(444,186,11,2,WOOD[2]);
 // Trigo al pie del granero.
 for(x=430;x<W;x++){var h=5+hash(x,4,59)*12;b.line(x,272+hash(x,1,59)*3,x+(hash(x,2,59)-.5)*5,268-h,1,WHEAT[(hash(x,3,59)*5)|0])}});
draw('cerca',function(b){[[238,8],[248,6]].forEach(function(r){for(var x=0;x<440;x++){var y=r[0]+Math.round(Math.sin(x/70)*1.5);for(var j=0;j<4;j++)b.set(x,y+j,WOOD[j==0?4:j==3?1:3-(noise(x/9,j,61)>.6?1:0)])}});for(var x=8;x<440;x+=44){for(var y=231;y<263;y++)for(var i=0;i<6;i++)b.set(x+i,y,WOOD[clamp(1+(i>>1)+(noise(x+i,y/6,62)>.62?1:0),0,5)]);b.rect(x,230,6,1,WOOD[5])}});

// Lobo: los puntos salen de su dibujo de 64x64, vuelto a trazar en grande y mirando hacia el cerdo.
var K=.178,WX=326,WY=137;function T(p){return [WX-(p[0]-390)*K,WY+(p[1]-28)*K,p[2]]}
var FUR=pal('4c4068 6f6a88 8c92a4 a4aabc c2c8d4'),FARF=pal('38304e 4c4068 66587c 7c7294'),WHT=pal('8f80b0 b4a6cc cfc6e0 eef1f7 ffffff'),WL=hex('2c2444'),DK=hex('1c162a');
draw('lobo',function(b){function S(P){return shape(P.map(T))}function part(P,p,R,o){R=Math.max(4,R*.78);var m=S(P);vol(b,m,p,R,o);rim(b,m,WL);return m}
 function inside(P,m,p,R,o){R=Math.max(3,R*.78);var q=S(P);for(var i=0;i<q.length;i++)if(!m[i])q[i]=0;vol(b,q,p,R,o)}
 function ln(P,w,c){for(var i=0;i+1<P.length;i++){var a=T(P[i]),d=T(P[i+1]);b.line(a[0],a[1],d[0],d[1],w,c)}}
 // Sombra en el suelo.
 for(var y=-7;y<=7;y++)for(var x=-84;x<=78;x++)if(x*x/3500+y*y/22+(noise(x/5,y/2,70)-.5)*.35<1)b.set(WX-6+x,271+y,hex('2a2038'));
 var t=part([[180,122,1],[194,200],[242,265,1],[224,300],[230,350],[264,400],[250,470],[225,530],[275,600,1],[225,588],[215,606,1],[160,578],[100,524],[48,462],[30,400],[32,310],[58,232],[110,172]],FUR,16,{fur:71,base:.5});
 inside([[180,122,1],[194,200],[242,265,1],[222,322,1],[206,290,1],[192,345,1],[176,288,1],[152,362,1],[138,308,1],[122,330,1],[98,384,1],[82,320,1],[60,362,1],[30,345],[32,310],[58,232],[110,172]],t,WHT,16,{fur:72,base:.66});
 part([[520,420],[590,412],[640,425],[690,415],[752,440],[738,486],[690,524],[600,540],[535,516]],FARF,9,{fur:73});
 var fl=part([[490,520],[560,520],[580,570],[582,620],[568,665],[572,690],[620,702],[652,742],[644,770],[482,770],[470,738],[500,695],[495,640],[478,590]],FARF,9,{fur:74});
 inside([[500,650,1],[520,636,1],[530,672,1],[548,625,1],[562,668,1],[590,670],[660,740],[650,775],[470,775],[465,735],[505,690]],fl,WHT,7,{base:.5});ln([[575,735],[578,768]],1,WL);ln([[606,738],[608,768]],1,WL);
 var to=part([[380,390],[575,385],[598,430],[556,490],[520,540],[505,606],[430,606],[395,570],[372,510]],FUR,14,{fur:75});
 inside([[395,385],[572,385],[580,440],[540,490],[512,540],[498,600],[440,604],[425,560],[400,520,1],[412,490,1],[378,480,1],[395,450,1]],to,WHT,17,{base:.62,k:.46});
 ln([[418,474],[450,484],[505,482],[545,462]],1,WHT[1]);ln([[512,415],[514,480]],1,WHT[1]);ln([[490,492],[478,590]],1,WHT[1]);ln([[445,520],[500,516]],1,WHT[1]);ln([[450,552],[494,548]],1,WHT[1]);
 var nl=part([[285,560],[330,505],[392,490],[432,522],[458,560],[410,612],[352,652],[326,690],[332,752],[290,776],[222,776],[180,758],[158,734],[210,690],[252,672],[268,630]],FUR,11,{fur:76});
 inside([[262,650,1],[280,676,1],[292,640,1],[304,680,1],[320,645,1],[340,690],[340,780],[150,780],[150,730],[210,688]],nl,WHT,8,{base:.56});ln([[214,730],[212,768]],1,WL);ln([[242,732],[242,772]],1,WL);
 // Puño levantado.
 var pf=part([[717,334],[752,320],[797,326],[818,369],[800,414],[762,434],[730,470],[690,464],[668,430],[702,399],[707,359]],WHT,11,{base:.56});ln([[814,356],[784,360]],1,WHT[0]);ln([[814,382],[786,384]],1,WHT[0]);ln([[804,406],[782,404]],1,WHT[0]);
 part([[262,392],[330,358],[404,366],[408,420],[362,474],[322,512],[262,528],[208,504],[238,450]],FUR,12,{fur:77,base:.55});
 var nf=part([[290,512],[345,508],[386,535],[388,585],[350,614],[295,612],[266,580],[262,545]],WHT,13,{base:.56});ln([[270,548],[298,552]],1,WHT[0]);ln([[268,568],[296,572]],1,WHT[0]);ln([[276,590],[300,590]],1,WHT[0]);
 // Cabeza.
 var fe=part([[515,125],[570,82],[628,38,1],[662,46,1],[660,130],[640,175],[600,190],[540,160]],FARF,9,{fur:78});inside([[635,80,1],[642,130],[620,170],[585,150]],fe,pal('8f80b0 a898c4'),5);
 var h=part([[410,24,1],[442,80],[492,118],[560,126],[612,160],[622,240],[664,262,1],[632,290],[626,322],[650,338],[644,362],[616,378],[606,402],[470,404],[432,398],[420,420,1],[398,372],[372,392,1],[360,352],[300,352,1],[312,326],[248,296,1],[322,272],[272,232,1],[350,218],[326,170,1],[366,160],[376,80]],FUR,20,{fur:79,base:.54});
 inside([[325,285,1],[385,292],[440,318],[520,318],[590,322],[640,365],[610,398],[470,398],[425,390],[400,368,1],[385,345,1],[360,342,1],[352,315,1]],h,WHT,15,{base:.64});
 inside([[404,62,1],[434,86],[484,142],[482,160],[446,188,1],[440,172,1],[412,218,1],[402,150]],h,WHT,9,{base:.45});inside([[404,140],[420,120],[428,160],[446,188,1],[440,172,1],[412,218,1]],h,pal('a898c4 c4b7d6'),6);
 [[[468,222],[500,226],[530,246],[500,248]],[[552,196],[562,196],[560,268],[545,262],[540,236]],[[588,240],[606,226],[610,244],[594,250]]].forEach(function(P){inside(P,h,WHT,4,{base:.66})});
 function flat(P,c){poly(b,P.map(T),function(){return c})}
 flat([[450,256],[480,262],[532,276],[548,296],[528,298],[470,284]],DK);flat([[476,284],[530,294],[528,316],[494,314]],hex('ffffff'));flat([[490,286],[528,293],[526,316],[496,314]],hex('e6206a'));flat([[502,298],[518,300],[516,316],[504,315]],hex('ff8a4a'));flat([[508,288],[516,290],[514,308],[509,306]],DK);ln([[478,300],[494,318],[528,320]],1,DK);
 flat([[624,248],[590,264],[574,284],[592,284],[622,270]],DK);flat([[618,272],[590,282],[592,300],[614,298]],hex('e6206a'));flat([[604,284],[596,288],[598,300],[606,299]],hex('ff8a4a'));
 var n=S([[596,330],[620,322],[648,332],[652,350],[628,364],[598,356]]);vol(b,n,pal('1c162a 2c2444 4c4068 8f80b0'),6,{base:.4});rim(b,n,DK);ln([[430,366],[444,384],[472,396],[540,396],[600,394],[616,376],[622,362]],2,DK);flat([[470,396],[488,398],[480,412]],WHT[4]);flat([[582,396],[596,396],[590,410]],WHT[4]);
 ln([[300,300],[330,304]],1,FUR[1]);ln([[330,325],[352,328]],1,FUR[1]);ln([[350,250],[378,256]],1,FUR[1])});

// Cerdo en primer plano, sin cara: panza, cadera, cola, patas y el puño encendido.
var LN=hex('4a1838'),SKIN=pal('8a3458 b05074 d06f8c ec97a4 f9b8b6 ffd8cd'),SKINF=pal('5e2448 8a3c60 a85874 c67a8c'),BEL=pal('d88c98 eeb0ac fbc8bc ffdcd0 fff0e4');
var PIG=55,FX=128,FY=252,FIST=shape([[80,232],[94,212],[124,205],[158,210],[177,232],[179,264],[166,290],[134,299],[100,294],[80,276],[75,254]]);
draw('cerdo',function(b){function part(P,p,R,o){var m=shape(P);vol(b,m,p,R,o);rim(b,m,LN,2);return m}
 part([[-60,240],[24,236],[34,300],[36,420],[-60,420]],SKINF,30,{base:.45});
 // Cola en espiral.
 for(var a=0;a<9.6;a+=.02){var r=19-a*1.75,x=173+Math.cos(a+2.2)*r,y=104+Math.sin(a+2.2)*r*.95;for(var u=-5;u<=5;u++)for(var v=-5;v<=5;v++)if(u*u+v*v<27)b.set(Math.round(x+u),Math.round(y+v),LN)}
 for(a=0;a<9.6;a+=.02){r=19-a*1.75;x=173+Math.cos(a+2.2)*r;y=104+Math.sin(a+2.2)*r*.95;for(u=-3;u<=3;u++)for(v=-3;v<=3;v++)if(u*u+v*v<10)b.set(Math.round(x+u),Math.round(y+v),SKIN[clamp(Math.round(3.2+u*.45-v*.6),1,5)])}
 var t=part([[-90,-60],[110,-60],[134,10],[150,70],[157,130],[155,190],[153,240],[156,310],[160,420],[42,420],[45,310],[38,264],[8,254],[-90,250]],SKIN,62,{base:.52,k:.5,f:function(x,y){var d=Math.hypot((x-PIG-FX+10)/64,(y-FY-10)/60);return -clamp((70-y)/90,0,1)*.3-(d<1.06?.2:0)}});
 var B=shape([[-70,30],[20,24],[74,58],[92,120],[80,186],[36,222],[-70,226]]);vol(b,B,BEL,50,{base:.56,k:.44,f:function(x,y){return -clamp((84-y)/80,0,1)*.4}});
 for(y=0;y<H;y++)for(x=0;x<W;x++)if(!B[y*W+x]&&(at(B,x-1,y)&&x>0||y<H-1&&y>0&&at(B,x,y-1)))b.set(x,y,SKIN[2]);
 b.line(28,142,34,152,2,BEL[0]);b.line(34,152,30,158,2,BEL[0]);
 // Cicatriz, pecas y brillo húmedo.
 [[96,112,110,136],[102,114,108,124]].forEach(function(l){b.line(l[0],l[1],l[2],l[3],2,SKIN[2])});b.line(91,128,112,119,2,SKIN[2]);
 [[132,60],[139,66],[134,71],[112,170],[118,176],[70,250],[77,255],[72,262]].forEach(function(p){b.rect(p[0],p[1],2,2,SKIN[2])});
 // Lodo seco en las patas.
 var MUD=pal('46242c 6a3a38 8c5444 b07a58');for(y=300;y<H;y++)for(x=0;x<162;x++)if(b.has(x,y)&&y>326+noise(x/7,1,81)*22+noise(x/2.6,2,81)*7&&!(b.d[(y*W+x)*4]==LN[0]))b.set(x,y,ton(MUD,.4+(y-335)*-.004+(noise(x/3,y/3,82)-.5)*.4))
 clean(b,1);var o=b.d;b.d=new Uint8Array(W*H*4);for(y=0;y<H;y++)for(x=PIG;x<W;x++){var i=(y*W+x)*4;if(o[i+3])b.set(x-PIG,y,[o[i],o[i+1],o[i+2]])}});
draw('puno',function(b){var m=FIST.slice?FIST.slice():new Uint8Array(FIST);vol(b,m,SKIN,30,{base:.5,k:.5});[[82,240,108,237],[79,257,106,257],[84,274,108,276]].forEach(function(l){b.line(l[0],l[1],l[2],l[3],3,SKIN[0]);b.line(l[0],l[1]+2,l[2],l[3]+2,1,SKIN[4])});
 // La luz de las llamas en los nudillos.
 for(var y=200;y<302;y++)for(var x=60;x<190;x++)if(m[y*W+x]){var d=0;while(d<12&&m[(y-d)*W+x])d++;if(d<4+noise(x/4,1,91)*5)b.set(x,y,hex(d<4?'ffe08c':'ffb070'))}rim(b,m,LN,2)});
// Fuego: 6 cuadros que se repiten sin salto.
var HOT=pal('7a1c38 b42c34 dc4a2c f47a2a fcac3c fedc6c fff8cc');
function pn(x,y,py,s){var b=Math.floor(y),a=Math.floor(x),u=sm(x-a),v=sm(y-b),h=function(i,j){return hash(i,((j%py)+py)%py,s)};var p=h(a,b),q=h(a+1,b),r=h(a,b+1),t=h(a+1,b+1);return p+(q-p)*u+(r-p)*v+(p-q-r+t)*u*v}
var TG=[[-46,62,14,.0],[-28,100,17,1.7],[16,204,27,3.1],[36,158,20,4.4],[52,92,14,5.6],[-10,136,21,2.4],[2,176,20,.9]];
function fire(k){return function(b){var p=k/6*Math.PI*2;for(var y=60;y<306;y++)for(var x=40;x<230;x++){var h=FY+30-y,v=0,ex=(x-FX)/60,ey=(y-FY)/53;v=Math.max(0,1.62-Math.hypot(ex,ey)-clamp((y-FY-16)/60,0,1)*.5);
  TG.forEach(function(t){var hh=(t[1]*.72+30)*(1+.1*Math.sin(p+t[3])),bs=30+Math.abs(t[0])*.75,q=(h-bs)/hh;if(q<-.25||q>1.1)return;var c=FX+t[0]*(1-q*.25)+Math.sin(p-q*4.2+t[3])*9*q+q*q*12,w=t[2]*(1-Math.pow(clamp(q,0,1),1.5))+1,d=Math.abs(x-c)/w+(q<0?-q*5:0);v=Math.max(v,1.42-q*.86-d*.62)});
  v+=(pn(x/8,(y+k*8)/12,4,92)*.6+pn(x/3.5,(y+k*4)/6,4,93)*.4-.5)*.62*clamp((h+10)/60,.25,1);if(v<.4)continue;
  if(FIST[y*W+x]){var d=0;while(d<40&&FIST[(y-d)*W+x])d++;if(d>3+9*pn(x/5,k*.667,4,94)+(Math.abs(x-FX)>44?5:0))continue}
  b.set(x,y,HOT[v>1.2?6:v>1.02?5:v>.84?4:v>.68?3:v>.54?2:v>.45?1:0])}clean(b,1);
  for(var i=0;i<16;i++){var t=(k/6+hash(i,1,95))%1,X=FX+(hash(i,2,95)-.5)*90+Math.sin(t*6+i)*7+t*16,Y=FY-60-t*115;if(Y>82)b.rect(X,Y,t<.5?2:1,t<.5?2:1,HOT[t<.4?5:t<.7?3:2])}}}
for(var k=0;k<6;k++)draw('fuego'+k,fire(k));

function px(name){for(var i=0;i<spr.layerCount;i++)if(spr.layer(i).name==name)return spr.layer(i).cel(0).image.getImageData()}
// Charcos: reflejan lo que tienen detrás.
var POOL=function(x,y){var n=(fbm(x/26,y/7,101,3)-.5)*.9;return Math.max(1-Math.pow((x-300)/112,2)-Math.pow((y-319)/19,2),1-Math.pow((x-520)/84,2)-Math.pow((y-303)/9,2),1-Math.pow((x-398)/40,2)-Math.pow((y-347)/7,2))+n};
function ispool(x,y){return y>288&&POOL(x,y)>.12}
draw('charcos',function(b){var L=['cielo','nubes','campo','granero','cerca','lobo'].map(px);for(var y=286;y<H;y++)for(var x=150;x<W;x++){if(!ispool(x,y)){if(ispool(x,y+1)||ispool(x,y+2))b.set(x,y,DIRT[0]);else if(ispool(x,y-1))b.set(x,y,DIRT[4]);continue}
   var ax=x+Math.round((noise(1,y/1.6,102)-.5)*7),ay=Math.round(286-(y-286)*2.3),c=[90,120,180];L.forEach(function(d){var i=(clamp(ay,0,H-1)*W+clamp(ax,0,W-1))*4;if(d[i+3])c=[d[i],d[i+1],d[i+2]]});c=[c[0]*.68+14,c[1]*.72+24,c[2]*.78+44];if(noise(x/16,y/1.1,103)>.84)c=[190,216,240];b.set(x,y,c.map(Math.round))}});
draw('hierba',function(b){for(var i=0;i<230;i++){var x=330+Math.pow(hash(i,1,111),.7)*320,h=(8+hash(i,2,111)*30)*(.4+(x-330)/420),a=(hash(i,3,111)-.5)*.8,y0=362,d=hash(i,4,111);for(var t=0;t<h;t++)b.rect(x+Math.sin(a)*t+t*t*a*.012,y0-t,t<h*.5?2:1,1,(d>.62?pal('6a3c2a 96601f c08a30'):GREEN)[t>h*.75?2:t>h*.35?1:0]);if(d>.62)for(t=0;t<7;t++)b.rect(x+Math.sin(a)*h+h*h*a*.012-(t%2),y0-h-t,3,1,WHEAT[2+(t%3)])}});

// Lo que solo se ve en lo oscuro.
function rain(n,len,sl,s,C){return function(b){for(var i=0;i<n;i++){var x=hash(i,1,s)*W,y=hash(i,2,s)*H,l=len*(.6+hash(i,3,s)*.8),c=C[hash(i,4,s)*C.length|0];for(var t=0;t<l;t++)b.set(((x-t*sl)%W+W)%W,(y+t)%H,c)}}}
draw('lluvia-lejos',rain(330,9,.25,121,pal('2c3448 3a4560')));
draw('lluvia-cerca',rain(120,24,.25,122,pal('54648a 7488b0 465474')));
draw('salpicaduras',function(b){for(var i=0;i<70;i++){var x=170+hash(i,1,123)*470,y=272+hash(i,2,123)*84,c=hex('7488b0');if(ispool(x,y)){for(var a=0;a<6.3;a+=.12)b.set(x+Math.cos(a)*(3+i%4),y+Math.sin(a)*1.4,c)}else{b.set(x-2,y-2,c);b.set(x+2,y-2,c);b.set(x,y-3,c)}}for(i=0;i<16;i++){x=124+i*6;for(y=200;y<300;y++)if(FIST[y*W+(x|0)])break}});
draw('brillo-ojos',function(b){function flat(P,c){poly(b,P.map(T),function(){return hex(c)})}flat([[476,284],[532,294],[528,318],[494,316]],'ff2c6c');flat([[500,296],[520,299],[516,317],[504,316]],'ffc070');flat([[620,270],[588,281],[590,302],[616,300]],'ff2c6c');flat([[606,283],[596,287],[597,301],[607,300]],'ffc070')});
draw('brillo-farol',function(b){b.rect(446,188,7,11,hex('f8b850'));b.rect(448,190,3,7,hex('fff0b0'))});
// Luz del fuego sobre el cerdo, el lobo y el charco.
draw('brillo-luz',function(b){var p=px('cerdo'),l=px('lobo'),f=px('puno'),g=px('charcos');for(var y=60;y<H;y++)for(var x=0;x<420;x++){var i=(y*W+x)*4,d=Math.hypot(x-FX,(y-200)*.8),c=null;
  if(f[i+3])c=[f[i]*.9,f[i+1]*.62,f[i+2]*.4];
  else if(p[i+3]&&d<128){var e=1-d/104+(fbm(x/16,y/16,133,3)-.5)*.75+(p[i]-190)/420;e=clamp(Math.floor(e*4)/4,0,.75);if(e>0)c=[p[i]*e*.85,p[i+1]*e*.5,p[i+2]*e*.34]}
  else if(l[i+3]&&x<330){for(var k=1;k<5;k++)if(!l[(y*W+x-k)*4+3])break;if(k<5&&l[i]>60)c=k<3?[214,104,52]:[128,54,44]}
  else if(ispool(x,y)&&noise(x/8,y/1.2,131)>.42+Math.abs(x-205)/90)c=noise(x/6,y/1.2,132)>.55?[240,140,50]:[170,64,40];
  if(c)b.set(x,y,c.map(Math.round))}});
draw('brillo-rayo',function(b){function bolt(x,y,a,n,w,s){for(var i=0;i<n;i++){var nx=x+Math.sin(a+(hash(i,1,s)-.5)*2)*9,ny=y+7+hash(i,2,s)*4;b.line(x,y,nx,ny,w,hex(w>1?'e8f0ff':'94a8dc'));if(hash(i,3,s)>.74&&w>1)bolt(nx,ny,a+(hash(i,4,s)>.5?.9:-.9),5,1,s+i+9);x=nx;y=ny;if(y>HOR-14)break}}bolt(424,84,-.15,17,2,142)});
spr.saveAs(OUT,true);
