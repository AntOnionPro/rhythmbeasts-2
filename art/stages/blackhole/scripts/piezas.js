// Nácar con el nombre del juego: las letras del título del menú, apagadas y rotas.
// Nácar: una película de aceite que se tuerce alrededor de un agujero mudo. Color por grosor, como en una burbuja.
var F=pal('1b1140 2a1f78 1f4fa8 1693b8 27c9b0 9af0c0 f7f3c4 ffc9b0 ff8fb8 d957c4 8a35b0 47207a'),K=hex('05040c'),W8=hex('fffdf6');
function film(t,x,y,dk){t+=(bay(x,y)-.5)*.045;t-=Math.floor(t);var c=F[Math.floor(t*12)];return dk?c.map(function(v,i){return v*(1-dk)+K[i]*dk|0}):c}
function nacar(u,r,x,y){var e=R+(pn(u*40,2,4,40)-.5)*5;if(r<e){var q=(e-r)/90;if(q>1)return K;var s=ring(u,r/12,5,16,3);return s*1.15>q+bay(x,y)*.35?film(q*1.1+s*.6,x,y,Math.floor(clamp(.45+q*.6,0,.95)*8)/8):K}
 var d=r-e;if(d<3)return W8;var wx=ring(u,r/80,8,5,3),w2=ring(u+(wx-.5)*.16,(r+wx*90)/46,9,7,4),t=Math.pow(d/300,.6)*1.55+(w2-.5)*1.9,f=(ring(u,r/7,10,40,2)-.5)*.13;
 var line=t*4-Math.floor(t*4);var dk=clamp((d-70)/300,0,.72)+(w2>.62?.12:0);if(line<.07&&d>14)return d<150?W8:film(t+.5,x,y,.2);return film(t+f,x,y,Math.floor(dk*8)/8)}
strokes(function(n){return n>.8?hex('2a1f78'):n>.7?hex('16103a'):K},.02);
var NEON=pal('63f0d0 3fd0e8 5aa0ff 9a7cff d46cf0 ff7cc8 ffa8b8 ffe0b0'),FACE=pal('07060f 0c0a1c 14102e 1d1744 2a2160 3a2f7c'),SIDE=pal('050409 0a0718 130d2c 1f1546'),LIT=pal('5a1c8c 8a2ca8 c23cb4 ff62b0 ff90a8 ffc0a0 ffe8b4 fffdf0');
function neon(q){return NEON[clamp(Math.floor(q*8),0,7)]}
function mixc(a,b,t){return a.map(function(v,i){return v+(b[i]-v)*t|0})}
var CHIPS=[];
function word(b,name,x0,y,s,on){var I=INFO[name]||[0,0,LET[name][0].length],O=I[0],GW=INFO[name]?368:LET[name][0].length,G=LET[name],h=G.length,w=G[0].length,F=new Int16Array(W*H),K0=new Int16Array(W*H),ex=h>50?7:h>40?6:4;
 for(var j=0;j<h;j++)for(var i=0;i<w;i++){var ch=G[j].charCodeAt(i)-65;if(ch<0||ch>30)continue;var r=hash(ch,1,s),r2=hash(ch,2,s),q=j/h,cr=h*(.42+.38*r)+((i+O)%60-30)*(r2-.5)*.55+(noise((i+O)/4,ch,s)-.5)*h*.16,low=r2>.56&&j>cr,sz=h>50?9:6.5;
  // Pedazos que faltan, más hacia abajo
  var gx=(i+O)/sz,gy=j/sz,best=9,id=0;for(var v=-1;v<2;v++)for(var u=-1;u<2;u++){var a=Math.floor(gx)+u,c=Math.floor(gy)+v,d=Math.hypot(gx-a-hash(a,c,s),gy-c-hash(a,c,s+1));if(d<best){best=d;id=hash(a,c,s+2)}}
  if(q>.45&&id<.20*Math.pow(q,1.6)){if(hash(i>>2,j>>2,s)>.45&&!(i%4)&&!(j%4))CHIPS.push([x0+i+(hash(i,j,1)-.5)*24,y+j+8+hash(i,j,2)*22,1+hash(i,j,3)*3|0]);continue}
  var X=x0+i,Y=y+j;if(low){if(Math.abs(j-cr)<1.2)continue;X+=Math.round((hash(ch,3,s)-.5)*7);Y+=1+Math.round(hash(ch,4,s)*(h>50?6:3))}
  if(X<0||X>=W||Y>=H)continue;F[Y*W+X]=ch*2+1+(low?1:0);K0[Y*W+X]=j}
 // Costado, corrido hacia abajo y a la derecha como en el título
 for(var e=ex;e>0;e--)for(var yy=y;yy<H;yy++)for(var x=x0-8;x<Math.min(W,x0+w+8);x++)if(F[yy*W+x])b.set(x+e,yy+Math.round(e*.8),tone(on?pal('1a0c3c 2c1460 46208c 6030a8'):SIDE,.95-e/ex*.8,x+e,yy+e,.5));
 function f(x,yy){return x<0||yy<0||x>=W||yy>=H?0:F[yy*W+x]}
 for(yy=y;yy<H;yy++)for(x=Math.max(0,x0-8);x<Math.min(W,x0+w+12);x++){var o=f(x,yy);if(!o)continue;var k=K0[yy*W+x],qx=(x-x0+O)/GW,n=neon(qx+(bay(x,yy)-.5)*.1),c;
  var rim=f(x-1,yy)!=o||f(x+1,yy)!=o||f(x,yy-1)!=o||f(x,yy+1)!=o,near=!rim&&(f(x-2,yy)!=o||f(x+2,yy)!=o||f(x,yy-2)!=o||f(x,yy+2)!=o),near2=!rim&&!near&&(f(x-3,yy)!=o||f(x+3,yy)!=o||f(x,yy-3)!=o||f(x,yy+3)!=o);
  var dead=noise((x-x0+O)/13,(yy-y)/11,s+8)>.74;
  if(on){c=tone(LIT,1.02-k/h*1.0,x,yy,.8);if(rim)c=k<h*.5?W8:mixc(c,[255,255,255],.25);if(f(x-1,yy-1)==0&&rim)c=W8}
  else{c=tone(FACE,.62-k/h*.5+(noise((x-x0+O)/5,(yy-y)/4,s+3)-.5)*.3,x,yy,.6);if(rim)c=dead?mixc(FACE[3],n,.22):n;else if(near&&!dead)c=h>50?mixc(n,FACE[2],.12):mixc(c,n,.4);else if(near2&&!dead)c=mixc(c,n,((x+yy)&1)?.42:.24)}
  // Zarpazos de la A y la S
  b.set(x,yy,c)}
 if(name=='b2'||name=='b3'){var big=true,ax=x0-O+118,aw=big?122:58;for(var z=0;z<3;z++)for(i=0;i<aw;i++){var yb=y+h*(.24+z*.2)+i*.13,th=Math.sin(Math.PI*i/aw)*(big?2.3:1.1);for(j=-th;j<th;j++){x=ax+i-z*(big?5:2)|0;var Yb=Math.round(yb+j);if(f(x,Yb))b.set(x,Yb,j>th-1.3?(on?W8:neon((x-x0+O)/GW)):K)}}}
 // Halo de neón y orilla oscura
 edge(b,K);edge(b,K);
 // Halo de neón alrededor, en puntos
 var S=new Uint8Array(W*H);for(i=0;i<W*H;i++)S[i]=b.d[i*4+3]>0;for(yy=y+4;yy<H;yy++)for(x=Math.max(0,x0-6);x<Math.min(W,x0+w+16);x++){if(S[yy*W+x])continue;var dd=9;for(v=-3;v<4;v++)for(u=-3;u<4;u++){var X2=x+u,Y2=yy+v;if(X2>=0&&Y2>=0&&X2<W&&Y2<H&&S[Y2*W+X2])dd=Math.min(dd,Math.hypot(u,v))}if(dd<3.2&&bay(x,yy)>dd/3.4)b.set(x,yy,neon((x-x0+O)/GW))}
 // El tubo de arriba siempre está entero: es el piso
 for(x=x0+I[1];x<x0+I[2];x++){b.set(x,y-1,K);b.set(x,y,W8);b.set(x,y+1,W8);b.set(x,y+2,neon((x-x0+O)/GW));b.set(x,y+3,K)}}
function edge(b,c){var a=new Uint8Array(W*H);for(var i=0;i<W*H;i++)a[i]=b.d[i*4+3]>0;for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(!a[y*W+x]&&((x&&a[y*W+x-1])||(x<W-1&&a[y*W+x+1])||(y&&a[(y-1)*W+x])||(y<H-1&&a[(y+1)*W+x])))b.set(x,y,c)}
