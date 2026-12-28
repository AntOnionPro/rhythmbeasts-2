// Fuego sin contorno, por píxeles sueltos. Todo se repite sin saltos: el ruido es periódico.
var HOT=pal('5c1f3a 9c2c3a cf452f ef7a2c fbb040 fde272 fff7c4');
function pnoise(x,y,px,py,s){var a=Math.floor(x),b=Math.floor(y),u=sm(x-a),v=sm(y-b),M=function(n,m){return ((n%m)+m)%m},h=function(i,j){return hash(M(i,px),M(j,py),s)};var p=h(a,b),q=h(a+1,b),r=h(a,b+1),t=h(a+1,b+1);return p+(q-p)*u+(r-p)*v+(p-q-r+t)*u*v}
function heat(b,x,y,v,L){var i=-1;L.forEach(function(l,k){if(v>l)i=k});if(i>=0)b.set(x,y,HOT[i+1])}
// Piso en llamas: k es el cuadro del ciclo de 8 y g cuánto ha crecido. El ancho se puede repetir.
// Son lenguas con punta que se mecen y se estiran; el ruido rompe el borde en píxeles sueltos.
var TONGUES=[[6,40,9],[17,25,7],[27,49,10],[38,30,8],[47,42,9],[57,24,7],[67,52,11],[78,32,8],[88,38,8]];
function floorFire(b,k,g){var T=Math.PI*2,p=k/8*T;for(var x=0;x<W;x++)for(var y=0;y<H;y++){var h=H-1-y,v=.62-h/(9*g+1)*.55;
 TONGUES.forEach(function(t,i){var hh=t[1]*g*(.84+.2*Math.sin(p+i*2.3)+.08*Math.sin(p*2+i)),q=h/hh;if(q>1.15)return;var c=t[0]+Math.sin(p-q*3.2+i*1.7)*4.2*q,d=Math.abs(((x-c+W*1.5)%W)-W/2),w=t[2]*(1-Math.pow(clamp(q,0,1),1.25))+.9;v=Math.max(v,1.3-q*.82-d/w*.62)});
 var n=pnoise(x/3,(h-k*3)/4,W/3,6,11)*.65+pnoise(x/1.5,(h-k*3)/2,W/1.5,12,13)*.35;v+=(n-.5)*(.35+.5*Math.min(1,h/(30*g)));heat(b,x,y,v,[.3,.42,.58,.8,1.02,1.32])}
 for(var i=0;i<20;i++){var t=((k/8+hash(i,1,7))%1),X=Math.floor(hash(i,2,7)*W+Math.sin(t*6+i)*3+W)%W,Y=H-1-(14+t*(H-16))*Math.min(1,g+.15);if(t<.85&&hash(i,3,7)<g+.1){b.set(X,Y,HOT[t<.35?4:t<.65?3:2]);if(t<.4)b.set(X,Y+1,HOT[3])}}}
// Bola de fuego: cabeza almendrada, cola que ondula y una cinta que la rodea. ph va de 0 a 1.
function fireball(b,cx,cy,s,ph,len){var T=Math.PI*2,k,x,y;len=len||72;
 var mid=function(d){return cy+Math.sin(d/len*T*1.15-ph*T)*6.5*s*Math.pow(clamp(d/len,0,1),.8)};
 for(x=0;x<cx;x++){var d=(cx-x)/s,q=d/len;if(q>1)continue;var w=(8.6*Math.pow(1-q,.75)*(1-.45*Math.exp(-Math.pow((q-.42)/.16,2)))+.6)*s,m=mid(d);
  for(y=0;y<H;y++){var e=Math.abs(y-m)/w,n=pnoise((x+ph*48*1)/6,y/4,8,99,4);if(e>1.05-n*.35)continue;var v=1.05-q*1.35-e*.42+(n-.5)*.5;b.set(x,y,HOT[v>.72?5:v>.5?4:v>.26?3:v>.02?2:v>-.3?1:0])}}
 [[0,1],[Math.PI,2]].forEach(function(r){for(var d=4;d<len*.55;d+=.4){var a=d/len*T*2.1-ph*T+r[0],R=(10.5-d*.12)*s,X=cx-d*s,Y=mid(d)+Math.sin(a)*R;if(Math.cos(a)<-.15&&r[1]==2)continue;b.set(Math.round(X),Math.round(Y),HOT[d<16?3:d<27?2:1]);if(d<20)b.set(Math.round(X),Math.round(Y)+1,HOT[2])}});
 for(k=0;k<9;k++){var t=(ph+hash(k,5,2))%1,X=cx+10*s-t*len*.9*s,Y=cy+(hash(k,6,2)-.5)*(20+t*16)*s;if(t<.9)b.set(X,Y,HOT[t<.3?5:t<.55?3:1])}
 for(y=0;y<H;y++)for(x=0;x<W;x++){var u=(x-cx)/(14*s),v2=(y-cy)/(9.6*s*(u>0?1-u*u*.35:1+u*.15)),D=Math.hypot(u,v2);if(D<1){var f=Math.hypot(u-.12,v2+.08),c=D>.86?3:D>.72?4:f>.42?5:6;if(c==5&&Math.abs(Math.hypot(u+.12,v2-.1)-.55)<.07&&u>-.1)c=4;b.set(x,y,HOT[c])}}}
// Impacto: estalla, se abre en anillo y deja brasas. q va de 0 a 1.
function burst(b,cx,cy,q){for(var y=0;y<H;y++)for(var x=0;x<W;x++){var u=x-cx,v=y-cy,d=Math.hypot(u,v),a=Math.atan2(v,u),R=(9+17*Math.sqrt(q))*(.72+.5*pnoise(a/(Math.PI*2)*9+9,q*2,9,9,8)),r=R*Math.max(0,q*1.25-.28),n=noise(x/4,y/4,Math.floor(q*9)+3);if(d<R&&d>r*(.8+n*.4)){var h=1-d/R-q*.55+(n-.5)*.45;b.set(x,y,HOT[h>.45?6:h>.22?5:h>0?4:h>-.2?3:h>-.38?2:1])}}
 for(var i=0;i<18;i++){var a=i*2.4,d=(8+hash(i,1,4)*22)*(.5+q*.75);if(hash(i,2,4)>q*.7)b.rect(Math.round(cx+Math.cos(a)*d),Math.round(cy+Math.sin(a)*d),q<.5?2:1,q<.5?2:1,HOT[q<.4?5:q<.7?3:2])}}
function put(f,fn){var b=new Buf();fn(b);spr.layer(0).cel(f).image.putImageData(b.d)}
