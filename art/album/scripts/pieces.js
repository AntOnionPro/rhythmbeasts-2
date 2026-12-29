// Cada capa es una hoja de piezas que go.sh recorta.
draw('table',mesa);
draw('book',function(b){libro(b);papel(b);for(var x=56;x<302;x++)if(x%4<3)b.set(x,70,SOFT)});
// Pestañas sin texto: las letras las pone el juego.
function lengueta(b,i,x,y,on){var c=pal(TAB[i][1]),w=75,h=on?28:19;for(var j=0;j<h;j++)for(var u=0;u<w;u++){if(j<2&&(u<2-j||u>=w-2+j))continue;var ed=!j||!u||u==w-1||(j==1&&(u==1||u==w-2));
 b.set(x+u,y+j,ed?hex('1a0a12'):j==1||(j==2&&on)?c[1]:on?c[0]:tone([c[2],c[0]],.38-j/60,x+u,y+j,.5))}}
draw('tabs',function(b){for(var i=0;i<7;i++){lengueta(b,i,i*75,0,false);lengueta(b,i,i*75,28,true);ICON[i].forEach(function(r,j){for(var u=0;u<7;u++)if(r[u]=='#')b.set(i*7+u,56+j,WHITE)})}});
draw('photo',foto);draw('tape',cinta);
var SIZES=[[58,58,10],[74,43,130],[108,98,260]];
draw('bits',function(b){SIZES.forEach(function(s){slot(b,s[2],10,s[0],s[1]);cursor(b,s[2],130,s[0],s[1])});
 nueva(b,500,10);sello(b,520,60);rr(b,560,10,40,13,6,INK);rr(b,610,10,8,7,3.5,hex('b8711f'));rr(b,620,10,7,7,3.5,hex('c4a27a'));
 rr(b,630,10,7,7,3.5,hex('4a0c1c'));rr(b,631,11,5,5,2.5,hex('ff5a68'));big(b,'?',644,16,pal('1c1030 3c2c60 6a58a0 8f7cc8 b8a8e8'))});
// Tonos de los títulos: una fila por sección, luego lo bloqueado y el dorado.
draw('ramps',function(b){TAB.map(function(t,i){return pal(['2a0a14 5a1420 a02838 d84a50 ff8c7c ffd0b8','2c1008 5c2410 a04c18 dc7c34 fcb068 ffe4c0','2c1808 5c3a0c a06e14 d8a42c f8d060 fff0b0','10240c 24481c 3c7c30 64ac4c 9cd878 dcf8b8','08242c 10484c 1c7c84 40b0b4 80e0dc d0fcf0','0c1438 1c2c68 30509c 5480d0 90b4f4 d4e4ff','1c0c30 3c1c60 6a3a9c 9a62d0 c898f4 ecd4ff'][i])}).concat([pal('1c1030 3c2c60 6a58a0 8f7cc8 b8a8e8 b8a8e8'),GOLD]).forEach(function(p,j){p.forEach(function(c,i){b.set(i,j,c)})})});
// Estampas
function vista(b,n,x,y,w,h){rr(b,x+3,y+3,w-6,h-6,2,function(X,Y){var q=IMG[n],o=((Y-y-3)*q.w+X-x-3)*4;return [q.d[o],q.d[o+1],q.d[o+2]]})}
draw('cards',function(b){CARDS.forEach(function(c,i){var x=(i%8)*80,y=Math.floor(i/8)*70,w=c[1]=='wide'?74:58,h=c[1]=='wide'?43:58;card(b,x,y,w,h,COL[c[2]]||COL.azul);
 if(c[1]=='disc'){cut(b,c[0],x+29,y+29,WHITE);mid(b,c[0],x+29,y+29)}else vista(b,c[0],x,y,w,h)})});
draw('shapes',function(b){SHAPES.forEach(function(n,i){blit(b,n,i*40,0,function(){return hex('a8845e')})})});
// Letra pequeña, en casillas de 9x13
draw('font',function(b){var L="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789.,:;?\u00bf!\u00a1/-+<>%'\"()\u00c1\u00c9\u00cd\u00d3\u00da\u00dc\u00d1\u00e1\u00e9\u00ed\u00f3\u00fa\u00fc\u00f1";
 for(var i=0;i<L.length;i++){var x=(i%16)*9,y=Math.floor(i/16)*13;txt(b,L[i],x+1,y+3,[255,255,255]);console.log('GLYPH '+L.charCodeAt(i)+' '+x+' '+y+' '+wid(L[i]))}});
spr.saveAs(OUT,true);
