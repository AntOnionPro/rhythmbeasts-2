// Fuente de comic. Cada cuadro es una parte de las letras, que el juego pinta una sobre otra:
// borde, contorno, lado, relleno claro y relleno de fuego. TYPE: alto, grosor, contorno, sombra, borde.
var CHARS='ABCDEFGHIJKLMNÑOPQRSTUVWXYZÁÉÍÓÚÜ0123456789¡!¿?.,\':-';
var FIRE=pal('fff6b8 ffe066 ffc23c ff9a2e f26a28'),WHITE=hex('ffffff'),PALE=pal('ffffff ffffff fff3d0 ffe9b0');
var S=TYPE[0],w=TYPE[1],OL=TYPE[2],SH=TYPE[3],RIM=TYPE[4],B=[0,1,2,3,4].map(function(){return new Buf()});
CHARS.split('').forEach(function(ch,n){var X=(n%COLS)*CW,Y=Math.floor(n/COLS)*CH,D=new Float32Array(CW*CH),V=new Float32Array(CW*CH);
 for(var y=0;y<CH;y++)for(var x=0;x<CW;x++){var v=(y-TOP)/S,u=(x-LEFT)/S+(v-1)*.16,d=9;G[ch].forEach(function(P){for(var i=0;i+1<P.length;i++)d=Math.min(d,segd(u,v,P[i],P[i+1]))});D[y*CW+x]=(d-w)*S;V[y*CW+x]=v}
 function at(x,y){return x<0||y<0||x>=CW||y>=CH?99:D[y*CW+x]}
 for(y=0;y<CH;y++)for(x=0;x<CW;x++){var m=99,k,d=at(x,y);for(k=0;k<=SH;k++)m=Math.min(m,at(x-k,y-k));
  if(m<OL+RIM)B[0].set(X+x,Y+y,WHITE);if(m<OL)B[1].set(X+x,Y+y,WHITE);if(m<0)B[2].set(X+x,Y+y,WHITE);
  if(d<0){var t=clamp((V[y*CW+x]+w)/(1+2*w)+(((x+y)&1)?.03:-.03),0,.999),hi=at(x-1,y-(S>30?2:1))>=0&&S>18;
   B[3].set(X+x,Y+y,S>30?PALE[Math.floor(t*4)]:WHITE);B[4].set(X+x,Y+y,hi?WHITE:FIRE[Math.floor(t*5)])}}});
B.forEach(function(b,f){spr.layer(0).cel(f).image.putImageData(b.d)});
console.log('ADV '+CHARS.split('').map(function(c){return Math.round((GW[c]+2*w+.03)*S)}).join(','));
spr.saveAs(OUT,true);
