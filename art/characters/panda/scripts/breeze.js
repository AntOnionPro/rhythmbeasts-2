// Pétalos y cintas del Panda en pixel art. Cada trazo va en las medidas de sus poses (64x64) y se pinta
// en "atras" o en "frente". El estilo plano tiene las mismas funciones, pero con formas lisas.
var BACK,FRONT,TONES={pink:[IVORY,PINK[3],PINK[2]],deep:[PINK[3],PINK[2],PINK[1]],cane:[IVORY,CANE[3],CANE[2]],gold:[IVORY,STRAW[3],STRAW[2]]},TAU=Math.PI*2;
function sheet_(back){return back?BACK:FRONT}
// Cinta: "p(t)" da el punto (con un tercer valor va detrás), "w" su ancho y t=1 es la punta. "fade" es
// cuánto se ha deshecho, de 0 a 1.
function ribbon(p,w,tone,fade,n){n=n||220;fade=fade||0;var C=TONES[tone],last=null;for(var i=0;i<=n;i++){var t=i/n,a=p(t),c=p(Math.min(1,t+.01)),e=p(Math.max(0,t-.01)),dx=c[0]-e[0],dy=c[1]-e[1],l=Math.hypot(dx,dy)||1,r=w(t)*K/2;
  if(fade&&hash(Math.floor(i/n*26),Math.round(a[0]),3)<fade*(1.25-t*.6))continue;var X=vx(a[0]),Y=vy(a[1]),nx=-dy/l,ny=dx/l,s=ny>0||(ny==0&&nx>0)?-1:1,b=sheet_(a[2]);
  if(r<.55){b.set(Math.round(X),Math.round(Y),C[1]);continue}
  for(var u=-r;u<=r;u+=.45){var q=u/r*s;b.set(Math.round(X+nx*u),Math.round(Y+ny*u),q>.2?C[0]:q>-.45?C[1]:C[2])}}}
function growing(w){return function(t){return w*Math.pow(t,1.1)*(t>.94?1-(t-.94)*9:1)}}
function lens(w){return function(t){return w*Math.pow(Math.sin(Math.PI*Math.min(1,t*.96+.04)),.8)}}
function flake(x,y,s,a,k,back){petal(sheet_(back),vx(x),vy(y),Math.round(a/90)+k,s>1.7)}
// Bambú clavado en el piso.
function pole(q,back){staff(sheet_(back),q)}
// Flor de cerezo gigante de cinco pétalos que se abre girando. "open" va de 0 a 1, y "gone" también:
// los pétalos se sueltan hacia afuera y se hacen chicos.
function blossom(cx,cy,r,rot,open,gone){var b=BACK,X=vx(cx),Y=vy(cy),R=r*K,z=1-gone*.85;
 for(var n=0;n<5;n++){var m=(n*72+rot)*Math.PI/180,mx=Math.cos(m),my=Math.sin(m),far=.55+gone*.5;for(var y=Math.floor(Y-R*1.4);y<=Y+R*1.4;y++)for(var x=Math.floor(X-R*1.4);x<=X+R*1.4;x++){
   var u=(x-X-mx*far*R)/z/R+mx*.55,v=(y-Y-my*far*R)/z/R+my*.55,d=Math.hypot(u,v),g=(Math.atan2(v,u)-m)*180/Math.PI;g=((g+180)%360+360)%360-180;if(Math.abs(g)>=36||d<.05)continue;
   var h=petalEdge(g,open),e=(h-d)*R*z;if(e<0)continue;var vein=Math.abs(g)<1.1/Math.max(.2,d)&&d<h*.62;b.set(x,y,e<1.6?PINK[0]:e<4.2*z?PINK[1]:d<.2?PINK[0]:vein||d<.27?PINK[1]:PINK[2])}}
 if(gone<.3)for(var i=0;i<10;i++){m=(i*36+rot)*Math.PI/180;var l=R*(.24+.06*(i%2))*open;b.line(X+Math.cos(m)*R*.08,Y+Math.sin(m)*R*.08,X+Math.cos(m)*l,Y+Math.sin(m)*l,1,STRAW[2]);b.rect(Math.round(X+Math.cos(m)*l)-1,Math.round(Y+Math.sin(m)*l)-1,2,2,STRAW[3])}}
// Borde de un pétalo a "g" grados de su centro: redondo, con la muesca en la punta.
function petalEdge(g,open){var q=Math.abs(g)/(36*(.55+.45*open));if(q>=1)return 0;return Math.pow(1-Math.pow(q,2.6),.5)*(1-.17*Math.exp(-Math.pow(q/.16,2)))}
