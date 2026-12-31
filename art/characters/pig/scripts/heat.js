// Fuego por trazos. Primero se suma el calor de cada trazo y al final se vuelve píxeles, para que todo sea una sola flama.
var BACK,FRONT,SPARKS,LIMIT=999,FX=56,FY=58,R=Math.PI/180;
function field(){return new Float32Array(W*H)}
function dot(f,x,y,r,v){for(var Y=Math.max(0,Math.floor(y-r));Y<=Math.min(H-1,y+r,LIMIT);Y++)for(var X=Math.max(0,Math.floor(x-r));X<=Math.min(W-1,x+r);X++){var d=Math.hypot(X-x,Y-y)/r;if(d>1)continue;var k=v*(1-.62*d*d),i=Y*W+X;if(k>f[i])f[i]=k}}
// Trazo de calor: "p(t)" da el punto en el dibujo de 64x64 (con un tercer valor va detrás), y "r" y
// "v" el ancho y el calor. t=1 es la punta, la parte más viva.
function flame(p,r,v,n){n=n||150;for(var i=0;i<=n;i++){var t=i/n,q=p(t);dot(q[2]?BACK:FRONT,q[0]+FX,q[1]+FY,Math.max(.6,r(t)),v(t))}}
function tail(w){return function(t){return w*Math.pow(t,1.15)*(t>.93?1-(t-.93)*7:1)+.5}}
function warm(a,b){return function(t){return a+(b-a)*t}}
function arc(cx,cy,rx,ry,a0,a1,ring){return function(t){var a=(a0+(a1-a0)*t)*R;return [cx+Math.cos(a)*rx,cy+Math.sin(a)*ry,ring&&Math.sin(a)<0]}}
// Lengua que nace en (x,y) y sube "h" inclinándose "lean".
function tongue(x,y,w,h,lean,v,k,back){flame(function(t){return [x+lean*t*t+Math.sin(t*4.2+k)*w*.45*t,y-h*t,back]},function(t){return w*Math.pow(1-t,.75)+.4},function(t){return v*(1-t*.72)},70)}
function sparks(cx,cy,rx,ry,n,s,late){for(var i=0;i<n;i++)SPARKS.push([cx+(hash(i,1,s)-.5)*2*rx+FX,cy+(hash(i,2,s)-.5)*2*ry+FY,hash(i,3,s)+(late||0)])}
function cook(f,s){var b=new Buf();for(var y=0;y<H;y++)for(var x=0;x<W;x++){var v=f[y*W+x];if(v<=0)continue;var n=noise(x/3.4,y/3.9,s)*.62+noise(x/1.7,y/1.9,s+9)*.38;heat(b,x,y,v+(n-.5)*.62*Math.min(1,1.5-v*.5),[.2,.36,.52,.74,.98,1.22])}return b}
