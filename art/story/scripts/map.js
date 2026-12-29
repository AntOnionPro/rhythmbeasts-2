// Mapa: tierras en bloques de 4 px separadas por ríos. El parque es una colina chica
// al centro, con un lago al sur. Entre los cuatro pueblos hay zonas bloqueadas.
var K=4,GW=W/K,GH=H/K,CX=320,CY=162;
var N=['atenas','nohara','catania','corn','parque','selva','desierto','cristal','pantano','otono','playa','robots'];
var SEED=[[126,94,0],[514,94,0],[126,252,0],[514,252,0],null,[320,56,2],[268,292,0],[212,168,9],[430,168,9],[44,180,46],[598,180,46],[378,292,0]];
var ID=new Int8Array(GW*GH);
function wob(x,y,s){return (noise(x/16,y/11,s)-.5)*.3}
function lake(x,y){return Math.pow((x-322)/68,2)+Math.pow((y-224)/17,2)+wob(x,y,71)<1}
for(var gy=0;gy<GH;gy++)for(var gx=0;gx<GW;gx++){var x=gx*K+2,y=gy*K+2,wx=x+(fbm(x/42,y/34,5,3)-.5)*50,wy=y+(fbm(x/42,y/34,9,3)-.5)*38,D=SEED.map(function(s,i){return s?[Math.hypot((wx-s[0])*.8,(wy-s[1])*1.35)+s[2],i]:[1e9,i]}).sort(function(a,b){return a[0]-b[0]});
 var e=Math.pow(Math.abs((x-320)/300),3)+(y<168?Math.pow((168-y)/163,4):Math.pow((y-168)/138,3))+(fbm(x/34,y/30,13,3)-.5)*.5;
 var p=Math.pow((x-CX)/60,2)+Math.pow((y-CY)/36,2)+wob(x,y,72),m=Math.pow((x-CX)/73,2)+Math.pow((y-CY)/47,2)+wob(x,y,72);
 ID[gy*GW+gx]=e>1?-2:p<1?4:lake(x,y)?-3:m<1?-1:D[1][0]-D[0][0]<11?-1:D[0][1]}
for(var k=0;k<3;k++)for(gy=1;gy<GH-1;gy++)for(gx=1;gx<GW-1;gx++){var i=gy*GW+gx,v=ID[i];if([1,-1,GW,-GW].filter(function(o){return ID[i+o]==v}).length<2)ID[i]=ID[i+1]==ID[i-1]?ID[i+1]:ID[i-GW];else if(v>=0&&ID[i-1]!=v&&ID[i+1]!=v)ID[i]=ID[i-1]<0?ID[i-1]:ID[i+1]}
function id(x,y){x=Math.floor(x/K);y=Math.floor(y/K);return x<0||y<0||x>=GW||y>=GH?-2:ID[y*GW+x]}
var G=[pal('4c7c9c 649cb4 84b8c4 a8d4d0'),pal('3c8448 54a050 78b858 a0cc68'),pal('2c1430 401c38 582840 743848'),pal('c08c30 d8a83c ecc450 f8dc74'),pal('4ca044 68b84c 8ccc54 b0e068'),pal('0c5038 14683c 2c8840 54a848'),pal('d0a058 e0b868 f0cc80 f8e0a0'),pal('2c2458 3c3070 544488 7460a4'),pal('24443c 305848 48704c 64885c'),pal('5c4c24 80682c a88838 c8a848'),pal('d8b878 ecd090 f8e4a8 fff0c4'),pal('343c58 445070 586888 6c7ca0')];
var RIM=['f0fcff','f8d0e0','f8804c','fff4b0','f0fca8','b0f070','fff4d0','c8a8f8','a8d08c','f8d880','fffce0','a8e8f4'].map(hex),CLIFF=[pal('3c4c74 5c7098 8ca0c0'),pal('4c2c40 744454 a06468'),pal('180818 30101c 701c1c'),pal('5c3420 885430 b87c44'),pal('3c3428 5c4c34 847048'),pal('24241c 3c3828 5c5438'),pal('744428 a06c3c cc9858'),pal('180c34 2c1c54 483080'),pal('1c2420 342c28 544838'),pal('341c1c 5c3424 8c5838'),pal('8c5c38 b88850 dcb478'),pal('10142c 242c48 3c4868')];
function cerca4(x,y,r){for(var j=-r;j<=r;j+=4)for(var i=-r;i<=r;i+=4)if(id(x+i,y+j)!=-2)return true;return false}
draw('mar',function(b){var p=pal('05070f 080c1a 0b1428 102040 18305c');for(var y=0;y<H;y++)for(var x=0;x<W;x++){var d=0;for(var r=4;r<=28;r+=8)if(cerca4(x,y,r)){d=1-r/36;break}var t=.12+d*.62+(noise(x/18,y/3,3)-.5)*.2;b.set(x,y,tone(p,t,x,y,.35))}});
[0,1,2,3].forEach(function(f){draw('agua'+f,function(b){var p=pal('1c5494 2870b4 3c94cc 64bce0 b8ecf8');for(var y=0;y<H;y++)for(var x=0;x<W;x++){var v=id(x,y);if(v!=-1&&v!=-3)continue;var sh=v==-3?.36:.44,t=sh+(noise((x+f*4)/9,y/1.6+f*.4,41)-.5)*.62;if(id(x,y-7)>=0)t-=.22;if(hash(x>>2,y,f+50)>.985)t=.95;b.set(x,y,ton(p,t))}
 for(x=0;x<W;x++)for(y=1;y<H-14;y++)if(id(x,y-1)==-1&&id(x,y)==-2){for(var j=0;j<12;j++)b.set(x,y+j,ton(p,(j>9?.99:.5)+(noise(x/1.7,(y+j-f*3)/4,42)-.5)*.8-j*.01))}
 for(y=2;y<H;y++)for(x=0;x<W;x++)if(id(x,y)==-2&&id(x,y-13)>=0&&id(x,y-9)==-2&&noise((x+f*3)/6,y/2,44)>.52)b.set(x,y,hex('4c84b4'))})});
var DEC=N.map(function(){return []});
function add(r,x,y,f){DEC[r].push([y,f,x])}
function inside(r,x,y,m){return [[0,0],[-m,0],[m,0],[0,2],[0,-3]].every(function(o){return id(x+o[0],y+o[1])==r})}
function scatter(r,n,seed,m,f,skip){var P=[];for(var i=0;i<n*16&&P.length<n;i++){var x=hash(i,1,seed)*W,y=hash(i,2,seed)*H;if(!inside(r,x,y,m)||(skip&&skip(x,y))||P.some(function(p){return Math.hypot(p[0]-x,(p[1]-y)*1.7)<m*1.25}))continue;P.push([x,y]);(function(x,y,i){add(r,x,y,function(b){f(b,Math.round(x),Math.round(y),i)})})(x,y,i)}}
function costa(x){for(var y=0;y<H;y++)if(id(x,y)>=0)return y;return 0}
// L: [x, y, medio ancho, alto]; también deja libre la cordillera del norte
function far(L,norte){return function(x,y){return (norte&&y<costa(x)+norte)||L.some(function(p){return Math.abs(x-p[0])<p[2]&&y>p[1]-p[3]&&y<p[1]+6})}}
var F=function(r,L){L.forEach(function(e){add(r,e[1],e[2],function(b){e[0].apply(null,[b].concat(e.slice(1)))})})};
function box(L){return L.filter(function(e){return e[0]!=farol}).map(function(e){var f=e[0],w=typeof e[3]=='number'?e[3]:12;return f==montana||f==volcan?[e[1],e[2],w/2,e[4]*.9]:f==templo?[e[1],e[2],w*4+9,44]:f==pagoda?[e[1],e[2],25,50]:f==torii?[e[1],e[2],20,24]:f==coliseo?[e[1],e[2],32,34]:f==esfinge?[e[1],e[2],38,40]:f==piramide?[e[1],e[2],w/2+9,30]:f==temploSelva?[e[1],e[2],36,56]:[e[1],e[2],w/2+9,26]})}
// Cordillera en la orilla norte
var MN=[{out:hex('24305c'),c:pal('34487c 4c68a0 7494c0 a8bcd8')},{out:hex('2c2850'),c:pal('443c6c 645c90 8c88b4 bcb8d4')},{out:hex('0c2c30'),c:pal('24484c 38685c 5c906c 94b888')}];
// Busca el lugar más cercano, o un tamaño menor, donde el macizo cabe completo en su tierra
function cabe(r,x,y,L){return L.every(function(m){for(var t=0;t<=1;t+=.125)for(var u=-1;u<=1;u+=1)if(id(x+m[0]+u*m[1]*.5*t,y-m[2]*(1-t))!=r)return false;return id(x+m[0]-m[1]/2-3,y-4)==r&&id(x+m[0]+m[1]/2+3,y-4)==r&&id(x+m[0],y-m[2]-2)==r})}
function acomodar(r,x,y,L){for(var e=1;e>.45;e-=.08){var M=L.map(function(m){return m.map(function(v){return Math.round(v*e)})}),best=null;for(var dy=-6;dy<=22;dy+=2)for(var dx=-16;dx<=16;dx+=2)if(cabe(r,x+dx,y+dy,M)){var c=Math.abs(dx)+Math.abs(dy);if(!best||c<best[0])best=[c,x+dx,y+dy,M]}if(best)return best.slice(1)}console.log('NO CABE '+r+' '+x);return null}
function norte(r,G,p,snow){G.forEach(function(g,k){var y=costa(g[0])+g[1][0][2]+3,q=acomodar(r,g[0],y,g[1]);if(q)add(r,q[0],q[1]-.5,function(b){macizo(b,q[0],q[1],q[2],p,snow,g[0]%50+r)})})}
function monte(r,L){return L.map(function(e){if(e[0]!=montana)return e;var q=acomodar(r,e[1],e[2],[[0,e[3],e[4]]]);return q?[montana,q[0],q[1],q[2][0][1],q[2][0][2]].concat(e.slice(5)):null}).filter(Boolean)}
var AZ=['305884','4878a8'],RO=['8c3034','c45048'],MO=['5c3c80','8460ac'],VE=['28685c','40948c'],NA=['a85c24','e08c3c'],CR1=['fce8cc','d0b0a0'],OSC=['7c5464','503448'];
// Atenas
var A0=[[montana,92,92,66,52,MN[0],.42,3],[montana,150,84,82,64,MN[0],.5,8],[montana,200,94,50,40,MN[0],.38,14],[montana,56,116,44,34,MN[0],.4,21],[templo,142,130,5],[templo,84,142,3],[templo,178,120,2],[casaPlana,50,134,12,9],[casaPlana,112,116,10,8],[casaPlana,114,144,13,9],[casaPlana,218,112,9,7]];A0=monte(0,A0);F(0,A0);
norte(0,[[82,[[0,34,30],[17,28,22]]],[122,[[0,36,34],[-15,26,24]]],[176,[[-9,38,38],[13,36,31]]],[212,[[0,30,26]]]],MN[0],.45);
scatter(0,11,101,8,function(b,x,y){pino(b,x,y,12,1)},far(box(A0),20));
// Nohara
var A1=[[pagoda,506,112,3],[pagoda,566,130,2],[torii,443,111,1.3],[casa,474,96,12,7,CR1,AZ],[casa,538,96,14,8,CR1,VE],[casa,592,132,12,7,CR1,AZ],[casa,488,136,14,8,CR1,MO],[casa,530,140,11,7,CR1,AZ],[casa,432,96,11,7,CR1,VE],[casa,570,98,11,7,CR1,MO],[farol,460,113],[farol,426,113],[farol,520,122],[farol,492,120]];F(1,A1);
norte(1,[[424,[[0,36,34]]],[462,[[-11,34,30],[11,38,37]]],[508,[[0,40,40],[20,30,27],[-18,28,24]]],[552,[[0,34,32],[16,28,23]]],[588,[[0,30,26]]]],MN[1],.42);
scatter(1,13,102,10,function(b,x,y,i){arbol(b,x,y,7+i%3,ROSA)},far(box(A1),20));
scatter(1,10,112,6,function(b,x,y,i){bambu(b,x,y,15+i%5)},far(box(A1),20));
// Los que caen fuera de la tierra no se dibujan
function plantar(r,L,f){L.forEach(function(p,i){if(inside(r,p[0],p[1],5))add(r,p[0],p[1],function(b){f(b,p[0],p[1],i)})})}
plantar(1,[[492,92],[522,86],[556,88],[598,112],[612,124],[478,122],[540,120],[556,146],[508,146],[610,136],[424,118],[572,146],[462,138],[590,152]],function(b,x,y,i){arbol(b,x,y,6+i%3,ROSA)});
plantar(1,[[584,104],[420,82],[432,80],[572,84],[544,84],[600,142]],function(b,x,y,i){bambu(b,x,y,15+i%4)});
// Catania
var A2=[[volcan,108,240,88,58],[coliseo,180,268],[ruina,58,238,0],[ruina,132,276,1],[ruina,194,240,2],[casa,60,262,12,8,OSC,RO,'fcc040'],[casa,78,272,14,9,OSC,NA,'fcc040'],[casa,98,262,11,7,OSC,RO,'fcc040'],[casa,112,286,13,8,OSC,NA,'fcc040'],[casa,170,232,13,8,OSC,RO,'fcc040'],[casa,152,250,11,7,OSC,RO,'fcc040']];F(2,A2);
// Corn Valley: tres graneros de distinto tamaño y color
var RJ=['8c2430','c43c3c'],AZG=['2c5484','4484b8'],VG=['4c6c2c','78a43c'],TJ=['6c5c7c','9c8cac'],BL=['a83038','e05c4c'];
var A3=[[granja,496,238,30,32,RJ,TJ],[silo,519,236],[granja,558,274,22,22,AZG,['c8ccd8','f4f4f8']],[granja,578,238,36,34,VG,['7c4c2c','b07c44']],[silo,553,236],[molino,434,240],[casa,452,266,13,8,CR1,RO],[casa,474,272,11,7,CR1,AZ],[casa,528,280,12,8,CR1,NA],[molino,592,258],[paja,478,246],[paja,540,250],[paja,548,252],[cerca,488,256,6],[arbol,536,222,7,HOJA]];F(3,A3);
scatter(3,5,103,8,function(b,x,y){arbol(b,x,y,6,HOJA)},far(box(A3)));
// Parque central: dos escalones de colina; la espada en la cima
var LOMA=[[320,160,43,22,5],[320,153,23,11,5]];
F(4,[[espada,320,151],[fenix,287,165],[fuente,350,170],[resbaladilla,305,183],[columpio,330,188],[arbol,272,154,5,HOJA],[arbol,366,152,5,HOJA],[arbol,296,144,5,HOJA],[arbol,275,176,5,HOJA],[arbol,364,182,5,HOJA]]);
// Selva
var A5=[[temploSelva,320,100]];F(5,A5);norte(5,[[240,[[0,32,28],[16,28,21]]],[282,[[-9,36,34],[12,34,28]]],[356,[[-10,34,29],[12,38,36]]],[398,[[0,34,29],[-16,28,21]]],[320,[[0,30,22]]]],MN[2],0);
var COPAS=[[232,72,20],[250,82,23],[268,72,21],[284,88,23],[358,84,22],[376,74,21],[394,84,23],[410,72,20],[262,98,18],[380,98,18]].filter(function(p){return id(p[0],p[1])==5&&id(p[0],p[1]+2)==5});
COPAS.forEach(function(p){add(5,p[0],p[1],function(b){arbolSelva(b,p[0],p[1],p[2])})});
var esCopa=function(x,y){return COPAS.some(function(p){return Math.abs(x-p[0])<7&&Math.abs(y-p[1])<5})||far(box(A5),12)(x,y)};
scatter(5,9,105,6,function(b,x,y,i){palmaT(b,x,y,12+i%4)},esCopa);scatter(5,34,115,4,helecho,esCopa);
// Desierto
var A6=[[piramide,285,271,40,26],[esfinge,256,288],[piramide,303,290,24,16],[palmera,238,266],[palmera,284,298]];F(6,A6);
scatter(6,3,106,8,function(b,x,y,i){cactus(b,x,y,8+i%5)},far(box(A6)));
// Zonas extra
scatter(7,15,107,8,function(b,x,y,i){cristal(b,x,y,11+i%4*4,CR[i%3==0?1:0])});
scatter(8,9,108,9,function(b,x,y,i){hongo(b,x,y,9+i%4*3,[['8c2040','d03c54','fc7c7c'],['5c2c84','8c50b8','c088e8'],['a85018','e88830','fcc060']][i%3])});
scatter(8,9,118,7,function(b,x,y,i){ciprés(b,x,y,13+i%4)});
var A9=[[cabana,46,194]];F(9,A9);scatter(9,20,109,6,function(b,x,y,i){arbol(b,x,y,5+i%3,OTO[i%3])},far(box(A9)));
plantar(9,[[18,158],[30,154],[42,160],[78,166],[90,172],[30,172],[30,204],[76,186],[62,190],[88,182],[26,164]],function(b,x,y,i){arbol(b,x,y,5+i%3,OTO[i%3])});
var A10=[[faro,604,190],[sombrilla,566,192,'3c8ce0'],[sombrilla,584,200,'e8485c']];F(10,A10);scatter(10,6,110,7,function(b,x,y,i){palmaT(b,x,y,11+i%4)},far(box(A10)));
F(11,[[torre,346,272,11,24,'5cf0e0'],[torre,360,264,10,20,'fc6cc0'],[torre,398,270,12,26,'fcd05c'],[torre,410,280,9,17,'5cf0e0'],[cupula,352,292,12],[robot,379,290],[torre,388,262,9,14,'5cf0e0'],[cupula,402,296,8]]);
function colina(b){LOMA.forEach(function(L,k){var cx=L[0],cy=L[1];for(var y=-L[3];y<=L[3]+L[4];y++)for(var x=-L[2];x<=L[2];x++){var in0=x*x/(L[2]*L[2])+y*y/(L[3]*L[3])<1,yb=y-L[4],in1=x*x/(L[2]*L[2])+yb*yb/(L[3]*L[3])<1;if(in0){var e=x*x/(L[2]*L[2])+(y+1)*(y+1)/(L[3]*L[3])>=1||(x-1)*(x-1)/(L[2]*L[2])+y*y/(L[3]*L[3])>=1;var t=.62+k*.14-x/L[2]*.14+(fbm(x/7,y/4,66+k,3)-.5)*.7,c=e?hex('e4fc98'):ton(pal('54a844 6cbc4c 90d058 b4e468'),t);if(Math.abs(x-Math.sin(y/5)*3)<2&&y>0)c=hex('f4e4bc');b.set(cx+x,cy+y,c)}else if(in1&&y>0)b.set(cx+x,cy+y,Math.abs(x-Math.sin(y/5)*3)<2?hex(y%2?'d8bc8c':'a88858'):ton(pal('2c5c34 3c7c3c 549848'),.75-x/L[2]*.35+(hash(x>>1,y,5)-.5)*.4))}})}
function suelo(b,r){for(var y=0;y<H;y++)for(var x=0;x<W;x++){if(id(x,y)!=r)continue;var g=x>>2,h=y>>2,t=.5+(fbm(g/5,h/4,60+r,3)-.5)*1.1+(hash(g,h,r)-.5)*.2,c=ton(G[r],t);
  if(r==1&&noise(g/2.5,h/2,77)>.66&&hash(x,y,5)>.45)c=hex('f8b0cc');
  if(r==0&&noise(g/3.2,h/2.4,78)>.56)c=hex(hash(g,h,9)>.5?'e4f4f8':'f8ffff');
  if(r==3){var f=noise(g/7,h/6,79);if(f>.55)c=hex(y%4<2?'7cb040':'4c8c38');else if(f>.4)c=hex((x+(y>>2))%4<2?'f8dc74':'d09834')}
  if(r==2){var n=Math.abs(fbm(x/20,y/13,80,3)-.5);if(n<.013)c=hex('ffd84c');else if(n<.026)c=hex('f8741c');else if(n<.042)c=hex('a82820')}
  if(r==6&&Math.sin(y/3.2+Math.sin(x/19)*2.2+noise(x/22,y/9,4)*4)>.8)c=hex('c08c4c');
  if(r==4&&hash(x,y,8)>.985)c=hex(['ffffff','fce060','f89cb8'][x%3]);
  if(r==5&&noise(x/5,y/3,82)>.7)c=hex(hash(x,y,4)>.5?'78cc4c':'2c8840');
  if(r==7){n=Math.abs(fbm(x/15,y/9,83,3)-.5);if(n<.014)c=hex('d8a8ff');else if(n<.03)c=hex('8458c8')}
  if(r==8){n=fbm(x/17,y/8,84,3);if(n>.56)c=hex(n>.59?(noise(x/6,y/1.4,85)>.68?'7cb8a0':'2c6468'):'1c3c3c')}
  if(r==9&&noise(x/5,y/3,86)>.62)c=hex(['e88030','c85028','fcc050'][hash(x,y,4)*3|0]);
  if(r==10){n=fbm(x/19,y/8,87,3)+(x-590)/260;if(n>.6)c=hex(n>.64?(noise(x/6,y/1.4,85)>.66?'b8f8f0':'48c8d0'):'fffaf0')}
  if(r==11){if(x%16==0||y%10==0)c=hex('242c48');if((x%16==8&&hash(x>>4,y/10|0,6)>.6)||(y%10==5&&hash(x>>4,y/10|0,7)>.6))c=hex('5ce0e8')}
  b.set(x,y,c)}
 if(r==4)colina(b);
 for(y=0;y<H;y++)for(x=0;x<W;x++)if(id(x,y)==r){var w=[id(x-1,y),id(x+1,y),id(x,y-1),id(x,y+1)].some(function(v){return v!=r});if(w)b.set(x,y,RIM[r]);else if([id(x-2,y),id(x+2,y),id(x,y-2),id(x,y+2)].some(function(v){return v!=r})){var o=(y*W+x)*4;for(var k=0;k<3;k++)b.d[o+k]=b.d[o+k]*.62+RIM[r][k]*.38}}
 for(x=0;x<W;x++)for(y=1;y<H;y++)if(id(x,y-1)==r&&id(x,y)!=r&&id(x,y)<0){var deep=id(x,y+6)==-2?9:5;for(var j=0;j<deep;j++)if(id(x,y+j)<0)b.set(x,y+j,ton(CLIFF[r],.95-j/deep*.75+(hash(x>>2,j>>1,r)-.5)*.4))}}
N.forEach(function(n,r){draw(n,function(b){suelo(b,r);DEC[r].sort(function(a,c){return a[0]-c[0]}).forEach(function(d){d[1](b)});if(r==5)COPAS.slice().sort(function(a,c){return a[0]-c[0]}).forEach(function(a,i,S){var c=S[i+1];if(c&&c[0]-a[0]>9&&c[0]-a[0]<40)liana(b,a[0]+1,a[1]-a[2]+7,c[0]-1,c[1]-c[2]+7,6)})})});
// ---- Puentes: el cruce más angosto entre dos tierras vecinas
function cruce(a,c,vert,cen){var best=null,n=vert?W:H,m=vert?H:W,at=function(p,q){return vert?id(p,q):id(q,p)};for(var p=8;p<n-8;p+=2)for(var q=4;q<m-4;q+=2){if(at(p,q)!=a||at(p,q+2)>=0)continue;var e=q+2;while(e<m&&at(p,e)<0&&at(p,e)!=-2&&e-q<34)e+=2;if(at(p,e)!=c||at(p-6,q-4)!=a||at(p+6,q-4)!=a||at(p-6,e+5)!=c||at(p+6,e+5)!=c)continue;var g=e-q+Math.abs(p-cen)*.35;if(!best||g<best[0])best=[g,p,q-4,e+5]}return best}
function puenteH(b,x0,x1,y){var n=x1-x0;for(var i=0;i<=n;i++){var yy=Math.round(y-Math.sin(i/n*Math.PI)*4),x=x0+i;for(var j=-3;j<=3;j++)b.set(x,yy+j,hex(i%3==0?'7c4c30':j<0?'dcac70':'b88450'));b.set(x,yy-4,hex('f4d09c'));b.set(x,yy+4,hex('4c2c24'));b.set(x,yy+5,hex('2c1820'));if(i%5==0){b.rect(x,yy-7,1,4,hex('f4d09c'));b.rect(x,yy+1,1,4,hex('8c5c3c'))}}}
function puenteV(b,x,y0,y1){for(var y=y0;y<=y1;y++){for(var i=-4;i<=4;i++)b.set(x+i,y,hex((y-y0)%3==0?'7c4c30':i<0?'dcac70':'b88450'));b.set(x-5,y,hex('f4d09c'));b.set(x+5,y,hex('8c5c3c'));b.set(x+6,y,hex('2c1820'));if((y-y0)%5==0){b.rect(x-6,y-3,2,4,hex('f4d09c'));b.rect(x+5,y-3,2,4,hex('b88450'))}}}
draw('puentes',function(b){PUENTES.forEach(function(p){var c=cruce(p[0],p[1],p[2],p[3]);if(!c){console.log('SIN PUENTE '+p);return}if(p[2])puenteV(b,c[1],c[2],c[3]);else puenteH(b,c[2],c[3],c[1])});islote(b,352,228);barco(b,300,229)});
draw('niebla',function(b){var A=hex('ffffff'),B=hex('d4e4f4');[[74,78,34],[128,66,30],[176,84,36],[98,98,40],[206,96,26],[50,112,24],[150,92,28]].forEach(function(c,k){for(var j=-4;j<=4;j++)for(var i=-c[2];i<=c[2];i++){var w=c[2]*(1-Math.abs(j)/5.5)*(.8+noise(j+k*9,k,5)*.35),t=Math.sin(i/7+k*2)*1.4;if(Math.abs(i+j*2)<w)b.set(c[0]+i,c[1]+j+t,j<0?A:B)}})});
draw('niebla-pantano',function(b){var A=hex('d8ecd8'),B=hex('a8c8b4');[[392,132,26],[440,150,34],[486,164,30],[410,186,32],[456,196,30]].forEach(function(c,k){for(var j=-3;j<=3;j++)for(var i=-c[2];i<=c[2];i++){var w=c[2]*(1-Math.abs(j)/4.4)*(.75+noise(j+k*9,k,6)*.4);if(Math.abs(i+j*3)<w)b.set(c[0]+i,c[1]+j+Math.sin(i/8+k*2)*1.3,j<0?A:B)}})});
// Se repiten al desplazarse: el juego las mueve y las recorta con la forma de su tierra
draw('nieve',function(b){for(var i=0;i<620;i++){var x=hash(i,1,130)*W|0,y=hash(i,2,130)*H|0;b.set(x,y,hex('ffffff'));if(i%4==0){b.set((x+1)%W,y,hex('ffffff'));b.set(x,(y+1)%H,hex('dcecfc'));b.set((x+1)%W,(y+1)%H,hex('dcecfc'))}}});
draw('lluvia',function(b){for(var i=0;i<760;i++){var x=hash(i,1,131)*W|0,y=hash(i,2,131)*H|0,l=4+i%4;for(var j=0;j<l;j++)b.set((x-(j>>1)+W)%W,(y+j)%H,hex(j<l-2?'a8d0f0':'e0f4ff'))}});
[0,1,2].forEach(function(f){draw('humo'+f,function(b){for(var i=0;i<4;i++){var t=(i+f/3)/4;puffs(b,[[108+Math.sin(t*5)*4+t*10,178-t*34,3+t*5]],pal('34203c 54345c 7c5478 a07c90'),{dither:.3})}})});
draw('candados',function(b){CAND.forEach(function(c){candado(b,c[0],c[1])})});
spr.saveAs(OUT,true);console.log('listo');
