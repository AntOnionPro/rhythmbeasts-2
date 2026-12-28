// Escenario del cielo, dibujado entero con formas propias. Unidades: pixeles del arte (640x360).
var D4=[0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5];
function ton(p,t,x,y,d){var k=clamp(t,0,.999)*p.length+((D4[(y&3)*4+(x&3)]+.5)/16-.5)*d;return p[clamp(Math.floor(k),0,p.length-1)]}
function mask(P){var m=new Uint8Array(W*H);poly({set:function(){}},P,function(x,y){if(x>=0&&y>=0&&x<W&&y<H)m[y*W+x]=1;return null});return m}
function at(m,x,y){return y<0||(x>=0&&x<W&&y<H&&m[y*W+x])}
function each(m,f){for(var i=0;i<m.length;i++)if(m[i])f(i%W,i/W|0)}
// Altura de un perfil de puntos [x,y].
function prof(P,x){for(var i=0;i+1<P.length;i++)if(x>=P[i][0]&&x<P[i+1][0])return P[i][1]+(P[i+1][1]-P[i][1])*(x-P[i][0])/(P[i+1][0]-P[i][0]);return 999}
var INK=hex('262a54'),STONE=pal('343c66 525c86 7882a4 a0a6bc c8c6cc ece4dc'),TORII=pal('5c2444 8c3448 bc4c50 dc7460 f4a684'),GREEN=pal('1e4a50 306454 4c8458 78a864 a8c878');
var CLOUD=pal('6478b4 8c96c6 b8aaca dcb8c0 f4ceba fce6d2 fffaf0');
// Contorno oscuro alrededor de lo ya dibujado en la capa.
function outline(b,c){var L=[];for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(!b.has(x,y)&&(b.has(x-1,y)||b.has(x+1,y)||b.has(x,y-1)||b.has(x,y+1)))L.push([x,y]);L.forEach(function(p){b.set(p[0],p[1],c)})}
// Nube de flores: puffs con la orilla y la luz rotas en grupos de petalos.
function bloom(b,L,p,s,g,o,k){var B=new Buf(),C=new Buf(),A=g||7;puffs(B,L,p,{lx:-.4,dither:.5,shade:function(x,y){return (noise(x/1.5,y/1.5,s)-.5)*.5-(hash(x>>1,y>>1,s)>.86?.24:0)+(k?k(x,y):0)}});
 for(var y=0;y<H;y++)for(var x=0;x<W;x++){var u=Math.round(x+(noise(x/3.2,y/3.2,s+1)-.5)*A*1.7+(hash(x>>1,y>>1,s+3)-.5)*2.5),v=Math.round(y+(noise(x/3.2,y/3.2,s+2)-.5)*A*1.7+(hash(x>>1,y>>1,s+4)-.5)*2.5);if(!B.has(u,v))continue;var j=(v*W+u)*4;C.set(x,y,[B.d[j],B.d[j+1],B.d[j+2]])}
 if(o)outline(C,o);for(y=0;y<H;y++)for(x=0;x<W;x++)if(C.has(x,y)){j=(y*W+x)*4;b.set(x,y,[C.d[j],C.d[j+1],C.d[j+2]])}}
function runs(x,s){var i=Math.floor(x),f=sm(x-i);return hash(i,s,21)*(1-f)+hash(i+1,s,21)*f}
function leaf(b,x,y,a,l,c,w){for(var i=0;i<l;i+=.6){var k=Math.sin(Math.PI*Math.min(1,(i+1)/l))*(w||1.3);for(var q=-k/2;q<=k/2;q+=.5)b.set(Math.round(x+Math.cos(a)*i-Math.sin(a)*q),Math.round(y+Math.sin(a)*i+Math.cos(a)*q),c)}}


var SKY=pal('3c68b0 4c78ba 6088c2 7898c8 92a4cc aaaed0 c2b4cc d8bcc4 ecc6b8 f8d2b4 fcdcbc');
draw('cielo',function(b){for(var y=0;y<332;y++)for(var x=0;x<W;x++){var q=y+(fbm(x/70,y/26,401,3)-.5)*34,t=clamp(q/236*10.4,0,10.4),k=Math.floor(t),f=t-k;f=f<.25?0:f>.75?1:(f-.25)*2;var c=SKY[Math.min(10,k+(f>(D4[(y&3)*4+(x&3)]+.5)/16?1:0))];
  // Sol con halo tramado.
  var d=Math.hypot(x-246,(y-62)*1.02);if(d<15)c=hex('fffaf0');else if(d<17)c=hex('fff0d4');else{var g=1-(d-17)/46;if(g>0&&g*.8>bay(x,y))c=hex(g>.6?'ffe8c4':'f6d4c0')}b.set(x,y,c)}});

// Nubes lejanas de tonos planos, con la orilla crema.
function cumulus(b,P,s,C,end){var L=C.map(function(){return[]}),N=C.length;P.forEach(function(p,k){for(var i=0;i<9;i++){var a=hash(i,k,s)*6.283,q=Math.sqrt(hash(i,k,s+1)),r=p[2]*(.38+hash(i,k,s+2)*.3),x=p[0]+Math.cos(a)*q*p[2]*.9,y=p[1]+Math.sin(a)*q*p[2]*.55;for(var j=0;j<N;j++){var o=j/(N-1);L[j].push([x+p[2]*(.1-.2*(1-o)),y-p[2]*(.12-.3*o),r*(1-o*.12)])}}});
 C.forEach(function(D,k){var m=new Uint8Array(W*H);L[k].forEach(function(c){for(var y=Math.floor(c[1]-c[2]);y<=c[1]+c[2];y++)for(var x=Math.floor(c[0]-c[2]);x<=c[0]+c[2];x++){var u=x-c[0],v=y-c[1];if(x>=0&&y>=0&&x<W&&y<H&&u*u+v*v<c[2]*c[2])m[y*W+x]=1}});
  each(m,function(x,y){if(y>=end)return;var u=Math.round(x+(noise(x/4,y/4,s+5)-.5)*6),v=Math.round(y+(noise(x/4,y/4,s+6)-.5)*6);if(u<0||v<0||u>=W||v>=H||!m[v*W+u])return;b.set(x,y,hex(D[fbm(x/12,y/8,s+7+k,3)+(bay(x,y)-.5)*.16>.5?1:0]))})})}
var FAR=[['fff2e0','fff8ee'],['e8bcae','f0c8b4'],['b0a4c6','c0accc'],['8a96c4','98a0ca']];
draw('nubes',function(b){
 cumulus(b,[[40,70,26],[70,56,20],[14,54,20],[96,78,16]],410,FAR,332);
 cumulus(b,[[600,64,28],[626,42,24],[574,82,20],[548,90,14]],420,FAR,332);
 cumulus(b,[[330,150,26],[300,164,24],[356,164,24],[318,138,16],[384,176,20],[268,176,20]],430,FAR,332)});

// Picos de piedra, con la cara del sol encendida.
function peak(b,P,s,C,fog){var m=mask(P);each(m,function(x,y){var n=fbm(x/4.5+noise(y/9,1,s)*1.5,y/19,s+1,3),r=at(m,x-5,y)?0:.2,l=at(m,x+6,y)?0:-.18,t=.46+(n-.5)*1.25+r+l+(at(m,x,y-3)?0:.2);if(Math.abs(n-.5)<.025)t-=.25;var z=clamp((y-fog+30-(noise(x/9,2,s)-.5)*14)/34,0,1);var g=clamp(z*1.7,0,1);if(z>.6&&(z-.6)/.4>.05+bay(x,y)*.95)return;b.set(x,y,g>.05+bay(x,y)*.95?ton(pal('a4a4cc b2accc c2b4cc d0bccc'),t,x,y,.4):ton(C,t,x,y,.4))})}
draw('picos',function(b){var F=pal('7484ba 8c94c2 a8a2c6 c6b0c4'),N=pal('46568e 6070a2 8488b0 b09cb4 dcb4ac f4d0b4');
 [[[262,190],[276,150],[284,136],[290,133],[298,142],[306,160],[318,190]],[[352,190],[362,158],[371,142],[380,136],[388,146],[396,160],[408,190]],[[-1,190],[-1,112],[8,98],[18,88],[26,86],[34,94],[44,112],[58,132],[70,190]],[[570,190],[586,136],[602,112],[614,98],[624,94],[634,102],[641,110],[641,190]]].forEach(function(P,k){peak(b,P,441+k*4,F,178)});
 peak(b,[[118,170],[128,120],[134,84],[136,60],[143,50],[152,46],[156,34],[164,24],[174,19],[184,20],[192,28],[196,44],[204,62],[208,70],[218,66],[228,76],[236,100],[246,130],[256,170]],461,N,150);
 peak(b,[[452,170],[460,120],[464,72],[470,56],[480,50],[484,34],[492,22],[502,17],[514,20],[522,32],[528,52],[538,56],[544,70],[550,110],[562,170]],465,N,150);
 // Matas en las cornisas.
 [[150,47,7],[207,68,7],[474,54,6],[533,55,7],[136,82,5],[467,86,5]].forEach(function(g,k){var L=[];for(var i=0;i<8;i++)L.push([g[0]+(hash(i,k,470)-.5)*g[2]*2,g[1]+(hash(i,k,471)-.5)*4,2.4+hash(i,k,472)*1.8]);bloom(b,L,pal('3c6078 507c78 74987c a0b48c'),473,3,null,null)});
 // Isletas que flotan.
 [[48,62,15,24],[588,56,13,26]].forEach(function(p,k){for(var y=0;y<p[3];y++){var h=p[2]*Math.pow(1-y/p[3],.7)*(.85+noise(y/2,k,480)*.3);for(var x=Math.round(-h);x<=h;x++)b.set(p[0]+x,p[1]+y,ton(N,.5-x/h*.28-y/p[3]*.2+(noise((p[0]+x)/2,y/4,481)-.5)*.6,x+99,y,.3))}for(x=-p[2];x<=p[2];x++){var g=Math.round(noise(x/3,k,482)*4);for(var q=-g;q<1;q++)b.set(p[0]+x,p[1]+q,hex(q==-g?'8ca48c':'5c8080'))}})});

// Acantilados con cascadas.
draw('acantilados',function(b){var N=pal('323c6c 4a5686 6a72a0 9088ac bca0ac e0bca8');
 function cliff(P,s,x0,x1,y0,y1){var m=mask(P);each(m,function(x,y){var n=fbm(x/5+noise(y/8,1,s)*1.5,y/17,s+1,3),t=.42+(n-.5)*1.2+(at(m,x,y-3)?0:.25);if(Math.abs(n-.5)<.025)t-=.25;var z=clamp((y-250-(noise(x/9,2,s)-.5)*16)/46,0,1);if(z>.03+bay(x,y)*.96)return;b.set(x,y,ton(N,t,x,y,.35))});
  for(var y=y0;y<y1;y++)for(var x=x0;x<x1;x++){var z=clamp((y-y1+24)/24,0,1);if(z>.1+bay(x,y)*.9)continue;var q=noise(x/1.3,y/14,s+3);b.set(x,y,hex(x==x0||x==x1-1?'9cb4dc':q>.6?'fffaf4':q>.35?'dce6f6':'b8cced'))}}
 cliff([[-1,332],[-1,150],[10,146],[24,150],[34,160],[38,174],[44,181],[60,181],[66,186],[74,204],[78,226],[86,250],[92,300],[92,332]],501,43,61,181,276);
 cliff([[641,332],[641,152],[628,150],[618,156],[612,170],[606,179],[592,179],[586,188],[580,210],[572,240],[566,300],[566,332]],505,593,604,179,246);
 outline(b,hex('46558e'));
 [[12,148,20],[30,160,11],[70,196,9],[630,152,16],[614,166,10],[584,196,8]].forEach(function(g,k){var L=[];for(var i=0;i<16;i++)L.push([g[0]+(hash(i,k,510)-.5)*g[2]*1.7,g[1]-3+(hash(i,k,511)-.5)*g[2]*.6,3+hash(i,k,512)*3,i%3]);bloom(b,L,GREEN,513+k*7,4,INK,null)})});

// Mar de nubes, por capas: las de atras mas azules.
draw('mar',function(b){[[236,['8c98c8','98a2cc'],'b4b0d2'],[258,['a6a4cc','b2aace'],'d4bccc'],[282,['c4b0ca','d2b8c8'],'f2d0c4'],[306,['e0bec2','ecc8be'],'fff0e0']].forEach(function(R,k){for(var x=0;x<W;x++){var h=0;for(var i=-2;i<W/26+2;i++){var c=i*26+hash(i,k,520)*18,r=15+hash(i,k,521)*13,d=Math.abs(x-c)/r;if(d<1)h=Math.max(h,r*.72*Math.sqrt(1-d*d)+hash(i,k,522)*5)}h=R[0]+13-h+Math.round((noise(x/2.4,k,523)-.5)*2.4);for(var y=Math.round(h);y<332;y++){var e=y-h,n=fbm(x/13,y/7,524+k,3);b.set(x,y,hex(e<2.6+n*4?R[2]:R[1][n+(bay(x,y)-.5)*.2>.5?1:0]))}}})});

// Piso de nube: arriba plano, abajo con bultos que cuelgan.
// Rompe la redondez de los bultos, para que sean vapor y no piedras.
function fluff(B,s){var C=new Buf();for(var y=0;y<H;y++)for(var x=0;x<W;x++){var u=Math.round(x+(noise(x/4.5,y/4.5,s)-.5)*7+(noise(x/1.7,y/1.7,s+2)-.5)*2.4),v=Math.round(y+(noise(x/4.5,y/4.5,s+1)-.5)*6+(noise(x/1.7,y/1.7,s+3)-.5)*2.4);if(B.has(u,v)){var j=(v*W+u)*4;C.set(x,y,[B.d[j],B.d[j+1],B.d[j+2]])}}return C}
function deck(b,x0,x1,y,dp,s,back){var B=new Buf(),L=[],w=x1-x0,cx=(x0+x1)/2;
 (back||[]).forEach(function(g,k){for(var i=0;i<14;i++){var a=hash(i,k,s+20)*6.283,q=Math.sqrt(hash(i,k,s+21));L.push([g[0]+Math.cos(a)*q*g[2],g[1]+Math.sin(a)*q*g[2]*.6,4+hash(i,k,s+22)*g[2]*.42,i%4])}});
 var D=new Buf();if(L.length){puffs(D,L,CLOUD.slice(1,6),{lx:-.2,dither:.2,shade:function(x,yy){return -clamp((yy-y+16)/26,0,1)*.26+.02}});D=fluff(D,s+30);outline(D,hex('6e80b8'))}
 var M=[],n=Math.round(w/3.6);for(var i=0;i<n;i++){var u=hash(i,1,s)*2-1,k=Math.sqrt(1-Math.pow(Math.abs(u),2.6)),v=hash(i,2,s),r=5+hash(i,3,s)*8*k+1.5;M.push([cx+u*(w/2-3),y+3+v*(dp*k-3)*(.72+.28*Math.sin(u*9+s)),r,v*9])}
 for(i=0;i<w/7-1;i++)M.push([x0+5+i*7.1,y+5,6.5,2]);
 puffs(B,M,CLOUD,{lx:-.2,dither:.2,shade:function(x,yy){return .24-clamp((yy-y)/dp,0,1.3)*.5+(fbm(x/9,yy/6,s+9,2)-.5)*.3}});B=fluff(B,s+40);for(i=x0;i<x1;i++)for(var e=0;e<3;e++)if(!B.has(i,y+e))B.set(i,y+e,CLOUD[5]);
 for(var Y=0;Y<y;Y++)for(var X=0;X<W;X++)if(B.has(X,Y))B.erase(X,Y);outline(B,hex('4a5c9c'));
 [D,B].forEach(function(E){for(var Y=0;Y<H;Y++)for(var X=0;X<W;X++)if(E.has(X,Y)){var j=(Y*W+X)*4;b.set(X,Y,[E.d[j],E.d[j+1],E.d[j+2]])}})}
function swirl(b,cx,cy,r,f){for(var a=0;a<11;a+=.08){var q=r*(1-a/12);b.set(Math.round(cx+Math.cos(a)*q*f),Math.round(cy+Math.sin(a)*q*.86),hex('b08cb4'));if(a<7)b.set(Math.round(cx+Math.cos(a)*q*f),Math.round(cy+Math.sin(a)*q*.86)+1,hex('fff4e6'))}}
draw('pisos',function(b){
 deck(b,270,373,71,30,531,[[290,66,13],[352,64,12]]);
 deck(b,60,222,98,34,541,[[84,84,19],[112,90,15],[66,94,12]]);
 deck(b,420,590,98,34,551,[[566,84,19],[538,90,15],[584,94,12]]);
 deck(b,40,605,191,38,561,[[84,180,18],[120,186,13],[560,180,18],[524,186,13],[58,188,10],[588,188,10]]);
 [[142,212,7,1],[330,210,8,-1],[508,212,7,1],[120,114,6,1],[532,114,6,-1],[322,84,6,1]].forEach(function(s){swirl(b,s[0],s[1],s[2],s[3])})});

function block(b,x,y,w,h,s,P){P=P||STONE;for(var j=0;j<h;j++)for(var i=0;i<w;i++){var t=.64-i/(w-1||1)*.4+(noise((x+i)/2,(y+j)/2,s)-.5)*.4;if(j==0)t+=.22;if(j==h-1&&h>2)t-=.3;b.set(x+i,y+j,ton(P,t,x+i,y+j,.3))}}
function torii(b,x0,x1,y,yb){var w=x1-x0,X=[x0+6,x1-11];X.forEach(function(x,i){block(b,x,y+6,5,yb-y-6,600+i,TORII);block(b,x-1,yb-5,7,5,602+i)});block(b,x0+2,y+14,w-4,4,604,TORII);block(b,x0+(w>>1)-2,y+6,4,8,605,TORII);block(b,x0,y,w,7,606,TORII);b.rect(x0-2,y-1,3,4,TORII[3]);b.rect(x1-1,y-1,3,4,TORII[2])}
draw('arcos',function(b){torii(b,174,215,148,191);torii(b,363,405,148,191);outline(b,INK);
 // Faroles colgados de una nube.
 [[229,107,160],[431,107,154]].forEach(function(p){b.rect(p[0],p[1],1,p[2]-p[1]-9,INK);block(b,p[0]-5,p[2]-8,11,3,610,TORII);b.rect(p[0]-4,p[2]-5,9,11,INK);b.rect(p[0]-3,p[2]-4,7,9,hex('fcc878'));b.rect(p[0]-1,p[2]-3,3,7,hex('fff4d0'));b.rect(p[0]-4,p[2]+5,9,2,TORII[1])})});

draw('ruinas',function(b){
 function column(x,w,y,yb,s){for(var j=y;j<yb;j++)for(var i=0;i<w;i++){var g=i%4==3?-.22:0,t=.7-i/w*.46+g+(noise((x+i)/2,j/3,s)-.5)*.35;if((j-y)%19==18)t=.04;b.set(x+i,j,ton(STONE,t,x+i,j,.3))}block(b,x-2,y,w+4,4,s+1);block(b,x-2,yb-5,w+4,5,s+2);block(b,x-4,yb-3,w+8,3,s+3)}
 column(106,13,257,332,620);column(179,14,244,332,624);column(447,13,247,332,628);column(504,13,270,332,632);
 // Bloque caido.
 block(b,57,288,22,8,636);block(b,59,296,18,30,637);b.rect(62,302,12,1,STONE[1]);b.rect(62,318,12,1,STONE[1]);b.rect(67,306,2,9,STONE[1]);b.rect(63,309,10,2,STONE[1]);block(b,55,326,26,6,638);
 // Altar de piedra.
 block(b,210,255,33,4,640);block(b,207,259,39,5,641);block(b,213,264,27,5,642);block(b,215,269,23,34,643);b.rect(221,276,11,20,INK);b.rect(222,277,9,18,hex('5c4468'));b.rect(225,284,3,9,hex('fcc878'));b.rect(226,285,1,6,hex('fff4d0'));block(b,211,303,31,6,644);block(b,214,309,25,17,645);block(b,208,326,37,6,646);
 // Rocas que flotan.
 [[399,18,227,13,650],[415,26,234,14,651]].forEach(function(p){for(var j=0;j<p[3];j++){var k=Math.pow(j/p[3],1.5)*p[1]*.36;for(var i=Math.round(k);i<p[1]-k*.8;i++)b.set(p[0]+i,p[2]+j,ton(STONE,.62-i/p[1]*.35-j/p[3]*.25+(noise((p[0]+i)/3,(p[2]+j)/2,p[4])-.5)*.6,i,j,.3))}});
 // Faroles de piedra.
 [263,376].forEach(function(x,k){block(b,x-1,277,3,3,660);block(b,x-7,280,15,4,661);block(b,x-4,284,9,10,662);b.rect(x-2,286,5,6,hex('fcc878'));b.rect(x-1,287,2,4,hex('fff4d0'));block(b,x-6,294,13,3,663);block(b,x-3,297,7,25,664);block(b,x-7,322,15,4,665);block(b,x-9,326,19,6,666)});
 // Brasero.
 var K=pal('3c1c38 6c3040 a05440 cc8048 f0b868 fce0a0');for(var y=286;y<316;y++)for(var x=290;x<351;x++){var v=(y-286)/30,hw=y<291?25:22*Math.sqrt(Math.max(0,1-v*v*.86))+1,u=(x-320)/hw;if(Math.abs(u)>1)continue;var t=.6-u*.36-v*.2+(noise(x/2,y/2,670)-.5)*.35;if(y<288)t=.9-u*.2;if(y==291)t=.05;if(y>296&&y<303)t=(x+y)%8<2||(x-y+800)%8<2?.85:.2;b.set(x,y,ton(K,t,x,y,.3))}
 [[300,-1],[316,0],[336,1]].forEach(function(p){for(var j=0;j<20;j++)for(var i=0;i<7-(j>5&&j<15?2:0);i++)b.set(p[0]+i+Math.round(p[1]*j*.25),312+j,ton(K,.6-i*.08,i,j,.3))});
 [[293,-1],[347,1]].forEach(function(p){for(var a=0;a<6.3;a+=.12)b.rect(Math.round(p[0]+Math.cos(a)*5),Math.round(297+Math.sin(a)*6),2,2,K[a>3?4:2])});
 outline(b,INK)});

draw('pino',function(b){var K=pal('30244c 543c58 80566a a87c74 d4a488');
 function limb(P){for(var i=0;i+1<P.length;i++){var a=P[i],c=P[i+1],n=Math.ceil(Math.hypot(c[0]-a[0],c[1]-a[1]))*2;for(var k=0;k<=n;k++){var x=a[0]+(c[0]-a[0])*k/n,y=a[1]+(c[1]-a[1])*k/n,r=a[2]+(c[2]-a[2])*k/n;for(var u=-r;u<=r;u+=.7)for(var v=-r*.5;v<=r*.5;v+=.7)b.set(Math.round(x+u),Math.round(y+v),ton(K,.6-u/r*.32+(noise((x+u)/1.8,y/6,701)-.5)*.7,Math.round(x+u),Math.round(y),.3))}}}
 limb([[566,332,9],[568,322,6],[576,312,5.4],[582,302,5],[578,290,4.4],[572,280,4],[576,266,3.2],[584,254,2.4],[588,246,1.6]]);limb([[581,303,3],[594,296,2.4],[606,293,1.6]]);limb([[574,282,2.8],[560,276,2.2],[548,276,1.4]]);limb([[576,266,2],[566,258,1.6],[560,254,1]]);outline(b,INK);
 [[608,289,17,5],[596,292,10,4],[547,272,16,5],[560,253,15,5],[602,262,15,5],[586,240,20,7],[590,248,14,5]].forEach(function(g,k){var L=[];for(var i=0;i<18;i++){var u=hash(i,k,702)*2-1;L.push([g[0]+u*g[2],g[1]+(hash(i,k,703)-.6)*g[3]*(1-u*u*.6)*1.6,3+hash(i,k,704)*2.6*(1-Math.abs(u)*.5),i%3])}bloom(b,L,GREEN,705+k*7,3,INK,function(x,y){return -clamp((y-g[1])/g[3],-1,1)*.16})})});

draw('suelo',function(b){for(var y=332;y<360;y++)for(var x=0;x<W;x++){var r=y<345?0:1,h=r?15:13,v=(y-332-(r?13:0)),q=x+r*19+Math.floor(hash(r,1,711)*9),i=Math.floor(q/38),u=q%38,n=fbm(x/7,y/4,712,3),t=.6-r*.16+(hash(i,r,713)-.5)*.26+(n-.5)*.6-v*.012;if(u==0||v==0&&r)t=.02;else if(u==1||v==1&&r)t+=.16;if(Math.abs(n-.5)<.014)t-=.25;b.set(x,y,ton(STONE.slice(0,5),t,x,y,.35))}
 // Musgo que cuelga entre las losas.
 for(x=0;x<W;x++){h=noise(x/7,1,714);if(h>.62)for(y=0;y<(h-.62)*26;y++)b.set(x,336+y,GREEN[hash(x,y,715)>.5?1:2])}});

// Contorno verde de cada superficie que se pisa: [x0,x1,y,delgado].
draw('contorno',function(b){var G=pal('c4ff6e 54dc48 1e8c46 0e3e2c');[[57,79,288,1],[104,121,257,1],[177,195,244,1],[210,243,255,1],[502,519,270,1],[445,462,247,1],[413,441,234,1],[399,417,227,1],[40,605,191],[174,215,148,1],[363,405,148,1],[60,222,98],[420,590,98],[270,373,71],[0,640,332]].forEach(function(p,n){for(var x=p[0];x<p[1];x++){var h=p[3]?1:1+Math.floor(hash(x>>2,n,6)*2.4),e=p[0]>0&&(x==p[0]||x==p[1]-1);b.set(x,p[2],G[0]);b.set(x,p[2]+1,G[1]);for(var y=2;y<2+h;y++)b.set(x,p[2]+y,G[2]);b.set(x,p[2]+2+h,G[3]);if(e)for(y=1;y<5;y++)b.set(x,p[2]+y,G[1])}})});
spr.saveAs(OUT,true);
