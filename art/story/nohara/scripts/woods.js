// Árboles verdes de las orillas, en casillas de 96 px: redondo verde, redondo azulado, pino y arbusto. La base queda en y=108.
var BASE=108,KT=pal('241826 40282c 644034 8a5c44 b08460');
var GR=[pal('123c34 1c5c3c 2c8040 48a448 78c858 b4e878'),pal('103840 1a5850 287c68 3ca080 64c49c a4e8c0'),pal('0c3034 164c40 24704c 3c9458 68b868 a4dc84'),pal('144038 206844 34904c 58b454 8cd468 c4f08c')];
function trunk(b,cx,w,h,s){for(var y=BASE-h;y<BASE;y++){var k=(y-BASE+h)/h,r=w*(.72+Math.pow(k,4)*.75);for(var x=-r;x<=r;x++)b.set(Math.round(cx+x),y,ton(KT,.62-x/r*.34-(k<.5?.24:0)+(noise((cx+x)/2,y/6,s)-.5)*.5,Math.round(cx+x),y,.3))}}
// Copa por pisos: cada piso es una fila de ramas redondas, con luz arriba a la izquierda y sombra debajo
function tiers(b,cx,P,L,s){var dark=P[0],T=new Buf();L.forEach(function(t,j){var B=new Buf(),Q=[],i;for(i=0;i<t[3];i++){var u=(i+.5)/t[3]*2-1,r=t[2]*(.86+hash(i,j,s)*.3);Q.push([cx+u*(t[1]-r*.7),t[0]-u*u*t[2]*.5+(hash(i,j,s+1)-.5)*2,r,(1-Math.abs(u))*6])}
  puffs(B,Q,P,{lx:-.5,dither:.35,shade:function(x,y){return -(x-cx)/t[1]*.13-.05+(noise(x/2.2,y/1.7,s+j)-.5)*.42-(y>t[0]+t[2]*.35?.2:0)-(hash(x>>1,y>>1,s)>.9?.14:0)}});
  outlineIn(B,mixc(P[0],P[1]));for(var i=0;i<W*H;i++)if(B.d[i*4+3])T.set(i%W,i/W|0,[B.d[i*4],B.d[i*4+1],B.d[i*4+2]])});
 for(var i=0;i<W*H;i++)if(T.d[i*4+3])b.set(i%W,i/W|0,[T.d[i*4],T.d[i*4+1],T.d[i*4+2]])}
function mixc(a,b){return a.map(function(v,i){return Math.round(v*.35+b[i]*.65)})}
function outlineIn(B,c){var L=[];for(var y=1;y<H;y++)for(var x=0;x<W;x++)if(!B.has(x,y)&&B.has(x,y-1))L.push([x,y]);L.forEach(function(p){B.set(p[0],p[1],c)})}
// Sin línea alrededor: solo una orilla más oscura del mismo color, abajo y a la derecha, donde no da la luz
function softEdge(b){var L=[],x,y;for(y=1;y<H;y++)for(x=1;x<W;x++)if(!b.has(x,y)){var f=b.has(x,y-1)?(y-1)*W+x:b.has(x-1,y)?y*W+x-1:-1;if(f>=0)L.push([x,y,[b.d[f*4]*.66|0,b.d[f*4+1]*.7|0,b.d[f*4+2]*.76|0]])}L.forEach(function(p){b.set(p[0],p[1],p[2])})}
draw('bosque',function(b){
 trunk(b,48,6,30,301);tiers(b,48,GR[0],[[80,30,12,6],[68,33,13,6],[54,30,13,5],[40,23,12,4],[29,13,11,2]],310);
 trunk(b,144,6,28,302);tiers(b,144,GR[1],[[82,27,11,6],[72,31,12,6],[59,29,12,5],[46,24,12,4],[34,16,11,3],[25,8,9,1]],330);
 trunk(b,240,5,20,303);tiers(b,240,GR[2],[[92,27,8,7],[80,24,9,6],[67,20,9,5],[54,16,9,4],[41,11,8,3],[29,6,7,1],[21,2,5,1]],350);
 tiers(b,336,GR[3],[[98,19,9,5],[90,16,9,4],[83,8,8,2]],370);
 softEdge(b)});
