// Piezas del álbum: letra, libro, pestañas, recuadros y foto.
for(var k in IMG){var q=IMG[k],u=new Uint8Array(q.w*q.h*4);for(var i=0;i<u.length;i++)u[i]=parseInt(q.d.substr(i*2,2),16);q.d=u}
var KEEP={};
function paint(name,fr,f,same){for(var i=0;i<spr.layerCount;i++)if(spr.layer(i).name==name){var b=same&&KEEP[name];if(!b){b=new Buf();f(b);if(same)KEEP[name]=b}spr.layer(i).cel(fr).image.putImageData(b.d);return}console.log('NO LAYER '+name)}
function blit(b,n,x,y,f){var q=IMG[n];for(var j=0;j<q.h;j++)for(var i=0;i<q.w;i++){var o=(j*q.w+i)*4;if(q.d[o+3]<128)continue;var c=[q.d[o],q.d[o+1],q.d[o+2]];if(f)c=f(c,i,j);if(c)b.set(x+i,y+j,c)}}
function mid(b,n,cx,cy,f){var q=IMG[n];blit(b,n,Math.round(cx-q.w/2),Math.round(cy-q.h/2),f)}
// Borde blanco recortado, como una calcomanía.
function cut(b,n,cx,cy,c){for(var y=-2;y<=2;y++)for(var x=-2;x<=2;x++)if(x*x+y*y<=5)mid(b,n,cx+x,cy+y,function(){return c})}
// Letra pequeña de 5x7
var G={A:'7E1111117E',B:'7F49494936',C:'3E41414122',D:'7F4141221C',E:'7F49494941',F:'7F09090901',G:'3E4149497A',H:'7F0808087F',I:'417F41',J:'2040413F01',K:'7F08142241',L:'7F40404040',M:'7F020C027F',N:'7F0408107F',O:'3E4141413E',P:'7F09090906',Q:'3E4151215E',R:'7F09192946',S:'4649494931',T:'01017F0101',U:'3F4040403F',V:'1F2040201F',W:'3F4038403F',X:'6314081463',Y:'0708700807',Z:'6151494543',
0:'3E5149453E',1:'427F40',2:'4261514946',3:'2141454B31',4:'1814127F10',5:'2745454539',6:'3C4A494930',7:'0171090503',8:'3649494936',9:'064949291E',
a:'2054545478',b:'7F48444438',c:'3844444420',d:'384444487F',e:'3854545418',f:'087E0901',h:'7F08040478',i:'7D',k:'7F102844',l:'3F40',m:'7C04180478',n:'7C08040478',o:'3844444438',r:'7C080404',s:'4854545420',t:'043F4420',u:'3C4040207C',v:'1C2040201C',w:'3C4030403C',x:'4428102844',z:'4464544C44',
'.':'60','\u0131':'7C',',':'8060',':':'36','?':'0201510906','\u00bf':'3048454020','!':'5F','\u00a1':'7D','/':'2010080402','-':'080808',';':'805600','%':'4326106864','\'':'07','"':'070007','(':'1C2241',')':'41221C','<':'08142241','>':'41221408','+':'08083E0808'};
// Con rabito: bajan de la línea
var DOWN={g:[0x38,0x144,0x144,0x144,0xFC],j:[0x100,0xFD],p:[0x1FC,0x44,0x44,0x44,0x38],q:[0x38,0x44,0x44,0x44,0x1FC],y:[0x3C,0x140,0x140,0x140,0xFC]};
for(var k in G){var L=[];for(var i=0;i<G[k].length;i+=2)L.push(parseInt(G[k].substr(i,2),16));G[k]=L}for(k in DOWN)G[k]=DOWN[k];
var AC={'\u00c1':'A','\u00c9':'E','\u00cd':'I','\u00d3':'O','\u00da':'U','\u00e1':'a','\u00e9':'e','\u00ed':'\u0131','\u00f3':'o','\u00fa':'u','\u00d1':'N','\u00f1':'n','\u00dc':'U','\u00fc':'u'};
function wid(s){var w=0;for(var i=0;i<s.length;i++){var g=G[AC[s[i]]||s[i]];w+=g?g.length+1:3}return w-1}
function txt(b,s,x,y,c){for(var i=0;i<s.length;i++){var ch=s[i],k=AC[ch]||ch,g=G[k];if(!g){x+=3;continue}var w=g.length;for(var u=0;u<w;u++){var v=g[u];for(var r=0;r<9;r++)if(v>>r&1)b.set(x+u,y+r,c)}
 if(AC[ch]){var m=x+(w>>1),up=k>='a'?0:-2;if(k=='n'||k=='N'){b.set(m-1,y+up,c);b.set(m,y+up,c);b.set(m+1,y+up-1,c);b.set(m-2,y+up+0,c)}else if(ch=='\u00dc'||ch=='\u00fc'){b.set(m-1,y+up,c);b.set(m+1,y+up,c)}else{b.set(m,y+up,c);b.set(m+1,y+up-1,c)}}x+=w+1}}
function ctxt(b,s,cx,y,c){txt(b,s,Math.round(cx-wid(s)/2),y,c)}
function mw(s){var w=0;for(var i=0;i<s.length;i++)w+=MF[s[i]][4];return w}
function big(b,s,x,y,p){var q=IMG.letras;for(var i=0;i<s.length;i++){var m=MF[s[i]];for(var v=0;v<m[3];v++)for(var u=0;u<m[2];u++){var o=((m[1]+v)*q.w+m[0]+u)*4;if(q.d[o+3]<128)continue;var l=(q.d[o]*.3+q.d[o+1]*.6+q.d[o+2]*.1)/255;b.set(x-4+u,y-6+v,ton(p,l))}x+=m[4]}}
function ton(p,t){return p[clamp(Math.floor(clamp(t,0,.999)*p.length),0,p.length-1)]}
// Rectángulo de esquinas redondeadas
function rr(b,x,y,w,h,r,f){for(var j=0;j<h;j++)for(var i=0;i<w;i++){var dx=Math.max(r-i-.5,i+.5-(w-r),0),dy=Math.max(r-j-.5,j+.5-(h-r),0);if(dx*dx+dy*dy>r*r)continue;var c=typeof f=='function'?f(x+i,y+j):f;if(c)b.set(x+i,y+j,c)}}
var INK=hex('3a2230'),SOFT=hex('80604f'),WHITE=hex('fffaf0');
var PAPER=pal('c9a679 dbbc8c e8cfa0 f1ddb4 f7e8c6 fbf0d6'),GOLD=pal('3a1c14 7a4218 b8711f e2a53a f8d873 fff4bc');
var TAB=[['Personajes','c23a44 e8606a 7c2034'],['Escenarios','cf6a24 f0954a 86401a'],['Objetos','b98a1c e4bc48 785610'],['Combos','4c8f3a 78bb5a 2c5c28'],['Canciones','2a8a94 50bcc0 185a66'],['Logros','3a62b8 6890e2 243e7c'],['Secretos','7a48ac a876da 4c2a74']];
var ICON=[['..#.#..','#.#.#.#','#.....#','..###..','.#####.','.#####.','..#.#..'],['...#...','..###..','.##.##.','.#...#.','##...##','#######','.......'],['#######','#..#..#','#..#..#','#######','#..#..#','#..#..#','#######'],['....##.','...##..','..##...','.######','...##..','..##...','.##....'],['..#####','..#...#','..#...#','..#...#','###.###','###.###','.......'],['#######','#.###.#','#.###.#','.#####.','...#...','..###..','.#####.'],['.#####.','##...##','....##.','...##..','...##..','.......','...##..']];
var PAW=['...##..##...','..####.###..','..####.###..','##.##..##.##','###......###','###.####.###','.#.######.#.','..########..','..########..','...##..##...'];
function paw(b,x,y,c,f){PAW.forEach(function(r,j){for(var i=0;i<r.length;i++)if(r[i]=='#'&&(!f||f(x+i,y+j)))b.set(x+i,y+j,c)})}

// ---- Mesa de madera, con las luces roja y azul del salón de elección
var WR=pal('0c0711 180a18 260e1f 3a1426 53202c 6e2f33'),WB=pal('080814 0e0e22 141834 1c264c 283a66 385080');
function mesa(b){for(var y=0;y<H;y++){var p=Math.floor(y/30),yy=y%30;for(var x=0;x<W;x++){var off=hash(p,3,5)*300,j=(x+off)%230,n=fbm((x+p*97)/38,(y+noise(x/40,p,9)*7)/2.6,p+3,3);
 var side=clamp((x-W/2)/150+(bay(x,y)-.5)*.6,-1,1),d=Math.hypot((x-W/2+(side<0?230:-230))/300,(y-H/2+30)/230),t=.70-d*.5+(n-.5)*.42;
 if(yy==0||j<1)t=.02;else if(yy==1)t+=.12;b.set(x,y,tone(side<0?WR:WB,t,x,y,.55))}}}
// ---- Libro
var X0=34,X1=606,Y0=36,Y1=334,PX0=44,PX1=596,PY0=42,PY1=325,CX=320;
var LEA=pal('1c0a14 341020 4c182a 682436 863444');
function libro(b){rr(b,X0-5,Y0+6,X1-X0+10,Y1-Y0+4,8,function(x,y){return hex('060308')});
 rr(b,X0,Y0,X1-X0,Y1-Y0,6,hex('16060e'));
 rr(b,X0+1,Y0+1,X1-X0-2,Y1-Y0-2,5,function(x,y){return tone(LEA,.55+(fbm(x/3,y/3,4,2)-.5)*.6-(y-Y0)/900,x,y,.4)});
 [[X0,Y0,1,1],[X1-1,Y0,-1,1],[X0,Y1-1,1,-1],[X1-1,Y1-1,-1,-1]].forEach(function(c){for(var j=0;j<22;j++)for(var i=0;i<22-j;i++){if(i+j<3)continue;var e=i+j==21||i+j==3||!i||!j;b.set(c[0]+c[2]*i,c[1]+c[3]*j,e?GOLD[0]:tone(GOLD,.62-(i+j)/50+(c[3]>0?.1:-.12)+(i+j==20?-.2:0)+(i+j==4||i==1||j==1?.25:0),c[0]+i,c[1]+j,.5))}});
 // Hojas de abajo
 for(var k=4;k>=0;k--){rr(b,PX0-k,PY0+k,PX1-PX0+2*k,PY1-PY0,3,k%2?hex('8c6a4c'):hex('d8bd90'))}}
function papel(b){rr(b,PX0,PY0,PX1-PX0,PY1-PY0,3,function(x,y){var d=Math.abs(x-CX),e=Math.min(x-PX0,PX1-x,y-PY0,PY1-y),t=.80+(fbm(x/46,y/40,31,4)-.5)*.5;
  if(d<26)t-=Math.pow(1-d/26,2)*.85;else if(d<90)t+=.07*Math.sin((d-26)/64*Math.PI);if(e<14)t-=(14-e)/14*.2+(noise(x/5,y/5,8)-.5)*.15;
  return tone(PAPER,t,x,y,.3)});
 for(var y=PY0;y<PY1;y++){b.set(CX,y,hex('6b4636'));if(y%2)b.set(CX-1,y,hex('9a7350'))}
 // Pentagrama impreso, muy tenue
 [0,1].forEach(function(s){for(var k=0;k<5;k++)for(var x=s?346:58;x<(s?536:294);x++){var yy=(s?294:48)+k*4+Math.round(Math.sin(x/38+s)*2);if(b.has(x,yy)&&s)b.set(x,yy,PAPER[2])}});
 [[372,1],[404,0],[438,2],[480,1],[514,0]].forEach(function(n){var x=n[0],y=300+n[1]*4+Math.round(Math.sin(x/38+1)*2);b.rect(x,y,5,3,PAPER[1]);b.rect(x+1,y-1,3,5,PAPER[1]);b.rect(x+4,y-12,1,13,PAPER[1]);b.rect(x+5,y-12,3,2,PAPER[1])})}
// ---- Pestañas
function pestanas(b,s){TAB.forEach(function(t,i){var c=pal(t[1]),on=i==s,x=50+i*77.3|0,w=75,y=on?16:23,h=(on?PY0+2:PY0)-y;
 for(var j=0;j<h;j++)for(var u=0;u<w;u++){if(j<2&&(u<2-j||u>=w-2+j))continue;var ed=!j||!u||u==w-1||(j==1&&(u==1||u==w-2));b.set(x+u,y+j,ed?hex('1a0a12'):j==1||(j==2&&on)?c[1]:on?c[0]:tone([c[2],c[0]],.38-j/60,x+u,y+j,.5))}
 var tw=10+wid(t[0]),tx=Math.round(x+(w-tw)/2),ty=y+(on?8:6),cc=on?WHITE:hex('ecd6c0');ICON[i].forEach(function(r,j){for(var u=0;u<7;u++)if(r[u]=='#'){b.set(tx+u,ty+j,cc)}});txt(b,t[0],tx+10,ty,cc)})}
// ---- Estampas
function card(b,x,y,w,h,p,o){for(var k=3;k>0;k--)rr(b,x+k-1,y+k,w,h,4,k==3?PAPER[2]:PAPER[0]);rr(b,x,y,w,h,4,hex('5a3c3a'));rr(b,x+1,y+1,w-2,h-2,3,WHITE);
 rr(b,x+4,y+4,w-8,h-8,2,function(X,Y){var d=Math.hypot((X-x-w/2)/w,(Y-y-h*.5)/h);var a=Math.atan2(Y-y-h*.55,X-x-w/2),r=(Math.floor((a+7)/(Math.PI/8))&1)?.13:0;return tone(p,.98-d*1.15-r,X,Y,.35)})}
function slot(b,x,y,w,h){rr(b,x,y,w,h,4,function(X,Y){return tone(PAPER,.36+(fbm(X/9,Y/9,3,2)-.5)*.3+(Y-y<3?-.2:0),X,Y,.3)});
 for(var i=3;i<w-3;i++)if((i>>2)%2){b.set(x+i,y,SOFT);b.set(x+i,y+h-1,SOFT)}for(var j=3;j<h-3;j++)if((j>>2)%2){b.set(x,y+j,SOFT);b.set(x+w-1,y+j,SOFT)}}
function sil(b,n,cx,cy,oval){var q=IMG[n];mid(b,n,cx,cy,function(c,i,j){if(oval&&Math.pow((i-q.w/2)/23,2)+Math.pow((j-q.h/2)/8,2)>1)return null;return hex('a8845e')})}
function qmark(b,cx,cy,small){if(!small){mid(b,'interrogacion',cx,cy);return}big(b,'?',cx-7,cy-8,pal('1c1030 3c2c60 6a58a0 8f7cc8 b8a8e8'))}
function nueva(b,x,y){var s='\u00a1NUEVA!',w=wid(s)+8;rr(b,x-w,y,w,12,3,hex('4a0c1c'));rr(b,x-w+1,y+1,w-2,10,2,hex('e83850'));b.rect(x-w+3,y+1,w-6,1,hex('ff8a90'));txt(b,s,x-w+4,y+3,WHITE)}
function cursor(b,x,y,w,h){var S=w<90,N=S?9:13,o=S?3:4;[[x-o,y-o,1,1],[x+w+o-1,y-o,-1,1],[x-o,y+h+o-1,1,-1],[x+w+o-1,y+h+o-1,-1,-1]].forEach(function(c){function L(o,t,col){for(var i=0;i<=N;i++)for(var k=0;k<t;k++){b.set(c[0]+c[2]*(i+o),c[1]+c[3]*(k+o),col);b.set(c[0]+c[2]*(k+o),c[1]+c[3]*(i+o),col)}}
  L(-1,5,GOLD[0]);for(var i=0;i<N;i++)for(var k=0;k<3;k++){var g=GOLD[k==0?5:k==1?4:3];b.set(c[0]+c[2]*i,c[1]+c[3]*k,g);b.set(c[0]+c[2]*k,c[1]+c[3]*i,g)}})}
var COL={rojo:pal('3c0a18 6c1424 a02430 cc4040 e86a54'),verde:pal('0c2c34 144c50 207470 38a090 78ccb0'),morado:pal('28123c 48205c 6c3484 9450ac bc7cd0'),naranja:pal('4c200c 8c4410 c47018 eca038 fcd070'),azul:pal('10204c 1c3c7c 2c64ac 4c94d4 90c8f0'),rosa:pal('5c1c40 943460 cc5888 ec88b0 fcbcd0'),paja:pal('44301c 705424 a0843c c8b464 e8dc98'),noche:pal('0c0818 1a1030 2c1c48 402c64 5c4488')};
function head(b,t,n,p){big(b,t,58,51,p);var s=n;var w=wid(s)+12;rr(b,300-w,51,w,13,6,INK);txt(b,s,306-w,54,hex('f8d873'));for(var x=56;x<302;x++)if(x%4<3)b.set(x,70,SOFT)}
// Título en tono de cada sección
var TI=[pal('2a0a14 5a1420 a02838 d84a50 ff8c7c ffd0b8'),0,pal('2c1808 5c3a0c a06e14 d8a42c f8d060 fff0b0'),0,0,0,pal('1c0c30 3c1c60 6a3a9c 9a62d0 c898f4 ecd4ff')];
var CELL2=function(i){return [66+(i%2)*120,80+(i>>1)*121,108,98]},CELL3=function(i){return [59+(i%3)*82,77+Math.floor(i/3)*81,74,60]};
// ---- Página derecha: foto pegada con cinta
function tape(b,x,y,s){for(var j=0;j<11;j++)for(var i=0;i<34;i++){var X=x+i,Y=y+j+Math.round(s*i*.45);if((i==0||i==33)&&j%2)continue;b.set(X,Y,tone(pal('c8b070 dcc888 ecdca4'),.6+(noise(X/4,Y/2,5)-.5)*.6+(j==0||j==10?-.3:0),X,Y,.3))}}
function foto(b){var x=355,y=54;rr(b,x+3,y+4,204,122,2,PAPER[0]);rr(b,x,y,204,122,2,hex('6a4c44'));rr(b,x+1,y+1,202,120,1,WHITE);b.rect(x+6,y+6,192,110,hex('2a1a24'));
 {for(var j=0;j<108;j++)for(var i=0;i<190;i++)b.set(x+7+i,y+7+j,tone(COL.noche,.42-Math.hypot((i-95)/190,(j-54)/108)*.5,i,j,.6));}}
function cinta(b){tape(b,342,61,-1);tape(b,538,47,1)}
function wrap(s,w){var o=[],l='';s.split(' ').forEach(function(p){if(l&&wid(l+' '+p)>w){o.push(l);l=p}else l=l?l+' '+p:p});o.push(l);return o}
function ficha(b,t,p,d,rows,tag){big(b,t,Math.round(457-mw(t)/2),181,p);var y=208;if(tag){ctxt(b,tag,457,y,hex('a03038'));y+=13}wrap(d,224).forEach(function(l){ctxt(b,l,457,y,INK);y+=11});y+=6;
 (rows||[]).forEach(function(r){txt(b,r[0],352,y,hex('a03038'));for(var x=352+wid(r[0])+4;x<410;x+=3)b.set(x,y+6,SOFT);txt(b,r[1],414,y,INK);y+=12})}
function sello(b,x,y){for(var j=-17;j<=17;j++)for(var i=-17;i<=17;i++){var r=Math.hypot(i,j);if(((r<16.5&&r>14.6)||(r<13&&r>12.1))&&noise((x+i)/2,(y+j)/2,77)>.22)b.set(x+i,y+j,hex('c04a4c'))}paw(b,x-6,y-5,hex('c04a4c'),function(X,Y){return noise(X/2,Y/2,78)>.2})}
function pie(b,n){big(b,'\u00c1LBUM',14,339,GOLD);var s=n+'/100';big(b,s,626-mw(s),339,GOLD);
 var K=[['< >','Elegir'],['Q E','Secci\u00f3n'],['ESC','Volver']],x=212;K.forEach(function(k){var w=wid(k[0])+8;rr(b,x,341,w,13,3,hex('0a0610'));rr(b,x+1,342,w-2,10,2,hex('d8c8b8'));b.rect(x+2,351,w-4,1,hex('8c7a78'));txt(b,k[0],x+4,343,INK);txt(b,k[1],x+w+4,344,hex('e8d8c8'));x+=w+wid(k[1])+20})}

