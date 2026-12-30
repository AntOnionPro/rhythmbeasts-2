// Lo que comparten los diseños de prueba del agujero negro (640x360).
var CX=322,CY=-46,R=226,TAU=Math.PI*2;
function pn(x,y,s,n){var a=Math.floor(x),b=Math.floor(y),u=sm(x-a),v=sm(y-b),i=((a%n)+n)%n,j=(i+1)%n,p=hash(i,b,s),q=hash(j,b,s),r=hash(i,b+1,s),t=hash(j,b+1,s);return p+(q-p)*u+(r-p)*v+(p-q-r+t)*u*v}
function ring(u,v,s,n,o){var z=0,a=.5,m=0;for(var i=0;i<o;i++){z+=a*pn(u*n,v,s+i*13,n);m+=a;a*=.5;n*=2;v*=2}return z/m}
function sky(f){draw('cielo',function(b){for(var y=0;y<H;y++)for(var x=0;x<W;x++){var dx=x-CX,dy=y-CY;b.set(x,y,f((Math.atan2(dy,dx)/TAU+1)%1,Math.hypot(dx,dy),x,y))}})}
var SLABS=[[136,504,268,40],[84,194,206,22],[446,556,206,22],[264,376,146,20]];
// f(k,h,x,u,grieta,s): color a k pixeles del borde de arriba, en una columna de alto h.
function slabs(f,rough){draw('plataformas',function(b){SLABS.forEach(function(p,n){var s=70+n,x0=p[0],x1=p[1],w=x1-x0;for(var x=x0;x<x1;x++){var u=(x-(x0+x1)/2)/(w/2),h=Math.max(4,p[3]*Math.pow(1-u*u,.7)*(.5+.65*noise(x/7,1,s))+((noise(x/3,2,s)-.5)*5+Math.pow(noise(x/11,3,s),4)*p[3]*1.1)*(rough===undefined?1:rough));
 for(var k=(x<x0+3||x>x1-4)?1:0;k<h;k++){var gx=x/11,gy=k/8+x/40,a=9,c=9;for(var v=-1;v<2;v++)for(var q=-1;q<2;q++){var i=Math.floor(gx)+q,j=Math.floor(gy)+v,d=Math.hypot(gx-i-hash(i,j,s),gy-j-hash(i,j,s+1));if(d<a){c=a;a=d}else if(d<c)c=d}
  b.set(x,p[2]+k,f(k,h,x,u,c-a,s))}}})})}
var SH=[[60,232,7],[116,300,5],[222,236,4],[420,232,5],[580,250,8],[528,304,5],[214,150,5],[418,118,4],[30,150,5],[606,150,6]];
function shards(f){draw('piedras',function(b){SH.forEach(function(p,n){var r=p[2];for(var y=-r*1.5|0;y<=r*1.5;y++)for(var x=-r|0;x<=r;x++){var an=Math.atan2(y/1.4,x),l=r*(.62+.5*hash(Math.floor((an+3.2)*1.3),1,50+n));if(Math.hypot(x,y/1.4)<l)b.set(p[0]+x,p[1]+y,f(Math.hypot(x,(y-1.3)/1.4)>=l&&y<0,x,y,n))}})})}
function brush(b,P,s,dry,f){var L=[],len=0;for(var i=0;i+1<P.length;i++){var A=P[Math.max(0,i-1)],B=P[i],C=P[i+1],D=P[Math.min(P.length-1,i+2)],n=Math.ceil(Math.hypot(C[0]-B[0],C[1]-B[1])*1.5);for(var k=0;k<n;k++){var t=k/n;L.push([0,1,2].map(function(j){return .5*(2*B[j]+(C[j]-A[j])*t+(2*A[j]-5*B[j]+4*C[j]-D[j])*t*t+(3*B[j]-A[j]-3*C[j]+D[j])*t*t*t)}))}}
 for(i=1;i<L.length;i++){var p=L[i],q=L[i-1],dx=p[0]-q[0],dy=p[1]-q[1],m=Math.hypot(dx,dy)||1,nx=-dy/m,ny=dx/m,w=Math.max(p[2],1);len+=m;
  for(var j=-w/2;j<=w/2;j+=.6){var v=j/w*2,h=noise(len/34,v*22,s)*.62+noise(len/9,v*34,s+1)*.38;if(h>dry+.62-v*v*.5-Math.pow(i/L.length,3)*.16)continue;b.set(Math.round(p[0]+nx*j),Math.round(p[1]+ny*j),f(noise(len/22,v*28,s+2)))}
  if(hash(i,1,s)>.95){var far=(hash(i,2,s)-.5)*w*2.1,z=1+hash(i,3,s)*2.4|0;b.rect(Math.round(p[0]+nx*far),Math.round(p[1]+ny*far),z,Math.max(1,z-1),f(0))}}}
var STROKES=[[[-14,-16,50],[30,48,60],[76,140,38],[112,214,26],[152,280,16],[200,330,8],[232,352,3]],[[604,-20,44],[566,56,62],[520,126,46],[462,184,40],[438,250,22],[402,318,13],[372,362,4]],[[660,150,54],[606,226,44],[562,288,26],[502,334,12],[462,364,4]],[[-10,96,20],[22,170,16],[60,250,8],[84,300,2]]];
function strokes(f,dry){draw('tinta',function(b){STROKES.forEach(function(P,i){brush(b,P,20+i,dry,f)})})}
function mist(top,s,f){draw('bruma',function(b){for(var x=0;x<W;x++){var h=top-(ring(x/W,1,s,4,4)-.5)*70;for(var y=Math.max(0,h-14|0);y<H;y++){var q=ring(x/W,y/26,s+3,16,4),k=(y-h)/46+(q-.5)*1.5;if(k<=0||k<(hash(x,y,s)-.1)*.42)continue;var c=f(k,x,y,q);if(c)b.set(x,y,c)}}})}
