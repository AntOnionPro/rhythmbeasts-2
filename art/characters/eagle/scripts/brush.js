// Pinceladas, salpicaduras y plumas del Águila. Van en las medidas de sus poses (64x64) y se pintan en
// BACK o en FRONT: un tercer valor verdadero en el punto lo manda detrás del cuerpo.
var BACK,FRONT,TAU=Math.PI*2;
function sheet_(back){return back?BACK:FRONT}
// "p(t)" da el punto, "w" su ancho y t=1 es donde está el pincel. Cambia de pigmento a lo largo (C es una
// lista), el color se junta en las orillas y el principio queda seco, en rayas. "fade" lo seca, de 0 a 1.
function stroke(p,w,C,fade,s,n){n=n||260;fade=fade||0;s=s||1;for(var i=0;i<=n;i++){var t=i/n,a=p(t),c=p(Math.min(1,t+.01)),e=p(Math.max(0,t-.01)),dx=c[0]-e[0],dy=c[1]-e[1],l=Math.hypot(dx,dy)||1,r=w(t)*K/2,X=vx(a[0]),Y=vy(a[1]),b=sheet_(a[2]),R=C[Math.min(C.length-1,Math.floor(clamp(t+(noise(i/14,s,5)-.5)*.25,0,.999)*C.length))],dry=clamp((.42-t)*1.25,0,.55)+fade*(1.05-t*.35);
  if(r<.6){if(hash(i>>2,s,8)>dry*.9)b.set(Math.round(X),Math.round(Y),R[2]);continue}
  for(var u=-r;u<=r;u+=.45){var q=u/r,z=noise(u*.95+s*9,t*7,s);if(z<dry*.95)continue;var k=noise(u*.5+s*4,t*11,s+3);
   b.set(Math.round(X-dy/l*u),Math.round(Y+dx/l*u),R[Math.abs(q)>.74?2:q<-.15&&k>.34?4:k>.2?3:2])}}}
function growing(w){return function(t){return w*Math.pow(t,.9)*(t>.93?1-(t-.93)*8:1)}}
function lens(w){return function(t){return w*Math.pow(Math.sin(Math.PI*Math.min(1,t*.96+.04)),.75)}}
function orbit(cx,cy,rx,ry,a0,a1,ring){return function(t){var a=(a0+(a1-a0)*t)*Math.PI/180;return [cx+Math.cos(a)*rx,cy+Math.sin(a)*ry,ring&&Math.sin(a)<0]}}
function behind(p){return function(t){var q=p(t);return [q[0],q[1],true]}}
// Gota de pintura: un charquito con la orilla oscura y su brillo.
function blot(x,y,r,R,back){var b=sheet_(back),X=Math.round(vx(x)),Y=Math.round(vy(y));if(r<1){b.set(X,Y,R[2]);return}
 for(var j=-3;j<=3;j++)for(var i=-3;i<=3;i++){var d=Math.hypot(i,j);if(d<=r)b.set(X+i,Y+j,R[d>r-1?2:3])}if(r>=2)b.set(X-1,Y-1,R[4])}
// Pluma de "l" de largo que apunta a "a" grados: curva, gris con la punta de color y el cañón blanco.
function feather(x,y,l,a,R,back){var b=sheet_(back),c=Math.cos(a*Math.PI/180),s=Math.sin(a*Math.PI/180),X=vx(x),Y=vy(y),L=l*K,r=L*.17;
 for(var pass=0;pass<2;pass++)for(var j=Math.floor(-L);j<=L;j++)for(var i=Math.floor(-L);i<=L;i++){var u=(i*c+j*s)/L+.5,v=-i*s+j*c-Math.sin(u*3)*L*.11;if(u<-.02||u>1.02)continue;var h=u<.2?.5:r*Math.pow(Math.sin(Math.PI*Math.pow((u-.2)/.8*.9+.07,.62)),.6)*(v<0?.8:1.1);
  if(pass?Math.abs(v)<=h:Math.abs(v)<=h+1&&u>.12)b.set(Math.round(X+i),Math.round(Y+j),pass?(Math.abs(v)<.55&&u<.86?SNOW[4]:(u>.46?R:GREY)[v<0?3:2]):(u>.42?R:GREY)[1])}}
var PIG_=[TEAL,BLUE,VIOL,ROSE,BLUE,TEAL];
// Gotas en una elipse; "late" quita las que ya se fueron.
function mist(cx,cy,rx,ry,n,s,late,back){for(var i=0;i<n;i++){if(hash(i,4,s)<(late||0))continue;var a=hash(i,1,s)*TAU,d=Math.sqrt(hash(i,2,s));blot(cx+Math.cos(a)*rx*d,cy+Math.sin(a)*ry*d,hash(i,3,s)*hash(i,6,s)*3.2,PIG_[i%6],back)}}
// Salpicadura desde un punto hacia un lado, "q" de 0 a 1: cada gota deja un hilo de pintura.
function splash(cx,cy,r,a0,a1,n,s,q){for(var i=0;i<n;i++){if(hash(i,4,s)<q*.6)continue;var a=(a0+(a1-a0)*(i+hash(i,1,s))/n)*Math.PI/180,d=r*(.35+.65*hash(i,2,s))*(.4+.6*q),x=cx+Math.cos(a)*d,y=cy+Math.sin(a)*d+q*q*7,R=PIG_[(i+s)%6],m=(1-q)*7*hash(i,5,s);
 for(var k=0;k<m;k++)FRONT.set(Math.round(vx(x-Math.cos(a)*k)),Math.round(vy(y-Math.sin(a)*k)),R[3]);blot(x,y,(1-q*.4)*(.8+hash(i,3,s)*2.4),R)}}
// Plumas que se sueltan y caen meciéndose. L: [x, y, largo, giro].
function plumes(L,q,back){L.forEach(function(f,i){feather(f[0]+Math.sin(q*3+i*2)*5*q,f[1]+q*15,f[2],f[3]+Math.sin(q*4+i)*28*q,PIG_[i%4],back)})}
