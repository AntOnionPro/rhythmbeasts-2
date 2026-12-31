// Águila por piezas, calculadas desde la pose, pintada como acuarela: manchas de color que se
// mezclan, pigmento que se junta en las orillas y contorno del mismo color, nunca negro.
// Coordenadas de 64x64 con los pies en y=62.
K=.9;
var GREY=pal('39425a 5d6982 8a97ad b7c1cf dfe5eb'),BLUE=pal('24366c 3859a8 5b8ad6 90baea c6def5'),TEAL=pal('1b525e 2c8488 52b4a8 90d8c4 caeee0'),VIOL=pal('3e2f6c 6750a6 9480ca bfaee0 e2d8f1'),ROSE=pal('783056 b2557c da88a2 f1b9c4 fbdfe1'),ORNG=pal('88381c ca662a ee944a f7c189 fde5c5'),GOLD=pal('74450f c47e1e eeb43a f9d674 ffefba'),SNOW=pal('717c9a b2bdd0 dfe6ee f5f7fa ffffff'),INKB=hex('1c2140'),WHITE=hex('ffffff');
var HIP=[29,46],E1={k:INKB,w:WHITE,g:GOLD[2],h:GOLD[1],s:SNOW[1],d:GREY[1],l:SNOW[0],e:GREY[0]};
// Cada forma lleva sus límites (f.q), para no recorrer el cuadro entero.
function box(f,x0,y0,x1,y1){f.q=[x0,y0,x1,y1];return f}
function cap(a,c,r,r2){var dx=c[0]-a[0],dy=c[1]-a[1],l=dx*dx+dy*dy+.001;return box(function(x,y){var t=clamp(((x-a[0])*dx+(y-a[1])*dy)/l,0,1),w=r+(r2-r)*t,u=x-a[0]-dx*t,v=y-a[1]-dy*t;return u*u+v*v<=w*w},Math.min(a[0],c[0])-Math.max(r,r2),Math.min(a[1],c[1])-Math.max(r,r2),Math.max(a[0],c[0])+Math.max(r,r2),Math.max(a[1],c[1])+Math.max(r,r2))}
function ell(cx,cy,rx,ry,a,n){var s=Math.sin(a||0),k=Math.cos(a||0);n=n||2;var M=Math.max(rx,ry)*1.45;return box(function(x,y){var u=((x-cx)*k+(y-cy)*s)/rx,v=(-(x-cx)*s+(y-cy)*k)/ry;return Math.pow(Math.abs(u),n)+Math.pow(Math.abs(v),n)<=1},cx-M,cy-M,cx+M,cy+M)}
function shape(P){var U=P.map(function(p){return p[0]}),V=P.map(function(p){return p[1]});return box(function(x,y){var c=false;for(var i=0,j=P.length-1;i<P.length;j=i++){var p=P[i],q=P[j];if((p[1]>y)!=(q[1]>y)&&x<(q[0]-p[0])*(y-p[1])/(q[1]-p[1])+p[0])c=!c}return c},Math.min.apply(null,U),Math.min.apply(null,V),Math.max.apply(null,U),Math.max.apply(null,V))}
// Pinta la unión de varias formas. ramp(x,y) da el color de cada punto; o.l aclara; o.s es la semilla.
function wash(b,L,ramp,o){o=o||{};var m=mask(),x,y,i,D=new Uint8Array(W*H),Y0=1e9,Y1=-1e9,X0=1e9,X1=-1e9,s=o.s||1;
 for(i=0;i<L.length;i++){var q=L[i].q,a=Math.max(0,Math.floor(vx(q[0]))-1),c=Math.min(W-1,Math.ceil(vx(q[2]))+1),d=Math.min(H-1,Math.ceil(vy(q[3]))+1);for(y=Math.max(0,Math.floor(vy(q[1]))-1);y<=d;y++)for(x=a;x<=c;x++)if(!m[y*W+x]&&L[i](ux(x),uy(y))){m[y*W+x]=1;Y0=Math.min(Y0,y);Y1=Math.max(Y1,y);X0=Math.min(X0,x);X1=Math.max(X1,x)}}
 nubs(b,m);for(y=Y0;y<=Y1;y++)for(x=X0;x<=X1;x++)if(at(m,x,y))D[y*W+x]=!at(m,x-1,y)||!at(m,x+1,y)||!at(m,x,y-1)||!at(m,x,y+1)?1:2;
 var w=X1-X0+1,h=Y1-Y0+1;
 for(y=Y0;y<=Y1;y++)for(x=X0;x<=X1;x++){if(!at(m,x,y))continue;var R=typeof ramp=='function'?ramp(ux(x),uy(y)):ramp,n=fbm(x/7+s*3,y/7,s,2)-.5,v=.66-(y-Y0)/h*.42-(x-X0)/w*.08*(o.r||1)+n*.75+(o.l||0);
  if(D[y*W+x]==1&&h>5&&w>5)v-=.13;b.set(x,y,R[v>.66?4:v>.44?3:v>.2?2:1])}
 if(o.line!==0)for(y=Y0-1;y<=Y1+1;y++)for(x=X0-1;x<=X1+1;x++)if(!at(m,x,y)){q=at(m,x,y+1)?[x,y+1]:at(m,x,y-1)?[x,y-1]:at(m,x+1,y)?[x+1,y]:at(m,x-1,y)?[x-1,y]:null;if(q){R=typeof ramp=='function'?ramp(ux(q[0]),uy(q[1])):ramp;b.set(x,y,R[0])}}
 return m}
// Mezcla de manchas: gris, y según el ruido, otros colores.
function stain(list,s,k){return function(x,y){var v=noise(x/(k||9)+s*7,y/(k||9)+s*3,s)*.86+noise(x/3,y/3,s+5)*.14;v=clamp((v-.1)/.8,0,.999);return list[Math.floor(v*list.length)]}}
// Ala de una sola pieza. Su borde de arriba es una curva: s hombro, c control y w punta. De él
// cuelgan las plumas, que van del ángulo b (junto al cuerpo) al a (en la punta), con largos l y L.
function wing(b,q,far){var s=q.s,c=q.c,w=q.w,A=Math.PI/180,P=function(t){var u=1-t;return [u*u*s[0]+2*u*t*c[0]+t*t*w[0],u*u*s[1]+2*u*t*c[1]+t*t*w[1]]},
 G=function(t){return (q.b+(q.a-q.b)*Math.pow(t,1.25))*A},len=function(t){return q.l+(q.L-q.l)*t+Math.sin(t*Math.PI)*(q.k===undefined?3:q.k)},
 C=far?[GREY,VIOL,ROSE,VIOL,TEAL,BLUE,BLUE,VIOL]:[GREY,VIOL,ROSE,TEAL,TEAL,BLUE,BLUE,BLUE],
 layer=function(n,k,r,ramp,o){for(var i=0;i<n;i++){var t=(i+.25)/(n-.5),p=P(t),g=G(t),l=len(t)*k,X=Math.cos(g),Y=Math.sin(g);wash(b,[cap(p,[p[0]+X*l,p[1]+Y*l],r,r*.62)],ramp(t,p,X,Y,l),{s:i+o,l:far?-.1:.04})}};
 // Plumas largas, de colores hacia la punta.
 layer(q.n||9,1,3.7,function(t,p,X,Y,l){var R=C[Math.min(C.length-1,Math.floor(t*C.length))];return function(x,y){return ((x-p[0])*X+(y-p[1])*Y)/l<.5+.14*noise(x/3,y/3,7)?GREY:R}},far?20:4);
 // Plumas medias.
 layer(8,.52,3.6,function(){return stain(far?[GREY,VIOL,BLUE]:[GREY,BLUE,GREY,VIOL],far?8:5,8)},far?40:30);
 // Lo de arriba es una sola mancha, ancha junto al cuerpo y con la orilla en ondas.
 var L=[],T=[],D=[];for(var i=0;i<=16;i++){var t=i/16,p=P(t),g=G(t),l=len(t)*.2;T.push(p);D.unshift([p[0]+Math.cos(g)*l,p[1]+Math.sin(g)*l])}
 L.push(shape(T.concat(D)));for(i=0;i<7;i++){t=(i+.3)/6.6;p=P(t);g=G(t);l=len(t)*.22;L.push(cap(p,[p[0]+Math.cos(g)*l,p[1]+Math.sin(g)*l],2.6,2.3))}
 wash(b,L,stain(far?[GREY,VIOL,GREY,BLUE]:[GREY,GREY,BLUE,GREY,VIOL],far?8:5,9),{s:far?9:6,l:far?-.1:.1})}
function talon(b,f,a,far){var c=Math.cos(a||0),s=Math.sin(a||0),Q=function(x,y){return [f[0]+x*c-y*s,f[1]+x*s+y*c]};
 [[-5,1.2,-7.4,2],[5.2,-.6,8,2],[2.6,.6,5,2.2]].forEach(function(t,i){wash(b,[cap(Q(0,-1.4),Q(t[0],t[1]-1),1.9,1.5)],ORNG,{l:far?-.2:.1,s:i+2});var A=Q(t[0]+(t[0]>0?1.2:-1.2),t[1]-.6),B=Q(t[2],t[3]);b.line(Math.round(vx(A[0])),Math.round(vy(A[1])),Math.round(vx(B[0])),Math.round(vy(B[1])),1,INKB)})}
// Pata muy corta: un puño de plumas pegado al torso y, debajo, la garra.
function leg(b,h,f,far,a){var u=Math.atan2(f[1]-h[1],f[0]-h[0]),k=[h[0]*.72+f[0]*.28,h[1]*.72+(f[1]-2)*.28];wash(b,[cap(k,[f[0],f[1]-2],2.5,2.1)],ORNG,{l:far?-.25:0,s:3});talon(b,f,a,far);
 var c=Math.cos(u),z=Math.sin(u),Q=function(x,y){return [k[0]+x*c-y*z,k[1]+x*z+y*c]};
 wash(b,[cap(h,k,4.8,3.9),shape([Q(-1,-4.4),Q(2.6,-3.6),Q(1.2,-1.4),Q(3.6,0),Q(1.2,1.4),Q(2.6,3.6),Q(-1,4.4)])],stain(far?[GREY,VIOL]:[GREY,BLUE,GREY],far?12:11,8),{l:far?-.16:.02,s:far?14:13})}
function tail(b,p,a,open){a=a*Math.PI/180;for(var i=0;i<5;i++){var g=a+(i-2)*(open||.2),c=Math.cos(g),s=Math.sin(g),L=17-Math.abs(i-2)*1.6;wash(b,[cap(p,[p[0]+c*L,p[1]+s*L],2,3)],(function(i,c,s,L){return function(x,y){var d=((x-p[0])*c+(y-p[1])*s)/L;return d>.86?SNOW:d>.6&&i%2?BLUE:GREY}})(i,c,s,L),{s:i+30,l:i%2?-.04:.06})}}
var EYE_={calm:['.kkkkk','kwggkk','.kggk.','..kk..'],focus:['kkk...','.kkkkk','.kwgkk','..kkk.'],shut:['......','k....k','.kkkk.','......'],wide:['.kkkk.','kwggkk','kgkkgk','.kggk.'],hurt:['kk..k.','..kk..','.kkk..','k...k.']};
var BROW_={calm:['..lll..','ll...ll'],firm:['ll.....','.lll...','...lll.'],worry:['....ll.','..lll..','ll.....'],up:['..lll..','ll...ll','.......']};
function head(b,p,hc,ha){var Q=function(x,y){return rotp([hc[0]+x,hc[1]+y],ha,hc)},S=function(L){return shape(L.map(function(q){return Q(q[0],q[1])}))},o=p.beak=='open'?2.4:0;
 // Cuello con picos y copete hacia atrás.
 var n=p.crest||0;
 wash(b,[ell(hc[0],hc[1],10.6,9.8,ha,2.2),S([[-9,-5],[-15,-7-n],[-10.5,-2],[-16,-1-n*.6],[-10.5,2],[-14.5,6],[-9,6],[-11.5,12],[-6.5,9.6],[-6,15.5],[-2,11.4],[.6,16.4],[3.2,11],[7,13.6],[8,6],[4,-8]])],function(x,y){var v=fbm(x/6,y/6,41,2);return y-hc[1]>4&&v<.44?TEAL:x-hc[0]<-6&&v>.56?VIOL:SNOW},{l:.3,s:17});
 if(p.away)return;
 // Pico ganchudo.
 if(o)wash(b,[S([[7,3.4],[13.4,4.6+o*.6],[14,6.2+o],[8,6.4+o*.6]])],ORNG,{s:5,l:-.1});
 wash(b,[S([[7,-3.8],[11.4,-4.6],[15.8,-3.2],[18.6,.2],[19.4,4.4],[18.6,8.4],[16.6,5.2],[14,3],[10.6,3.4],[7,4.2]])],function(x,y){return x-hc[0]>15.4?ORNG:GOLD},{s:6,l:.16});
 var c=Q(11.2,-1.6);b.rect(Math.round(vx(c[0])),Math.round(vy(c[1])),2,1,ORNG[1]);if(!o)for(var i=0;i<4;i++){c=Q(6.6+i*1.5,2.2-i*.25);b.set(Math.round(vx(c[0])),Math.round(vy(c[1])),ORNG[0])}
 var e=Q(2.2,-2.4);var u=Q(5.6,1);b.rect(Math.round(vx(u[0])),Math.round(vy(u[1])),2,2,ORNG[3]);px(b,e[0]-2.6,e[1]-1.6,EYE_[p.face[1]],E1);px(b,e[0]-3.4,e[1]-4.4,BROW_[p.face[0]],E1);
 var f=Q(1.6,3.8);px(b,f[0]-1,f[1],['.r.','rrr'],{r:ROSE[3]})}
// Gotas de pintura que salpican. L: [x, y, radio, color].
function drops(b,L){L.forEach(function(q){var X=Math.round(vx(q[0])),Y=Math.round(vy(q[1])),r=q[2];if(r<1)b.set(X,Y,q[3][2]);else if(r<2)b.rect(X,Y,2,2,q[3][2]);else{b.rect(X,Y-1,2,4,q[3][2]);b.rect(X-1,Y,4,2,q[3][2]);b.set(X,Y,q[3][3])}})}
// El ala con su hombro, si no trae otro.
function at_(w,s){var o={};for(var k in w)o[k]=w[k];o.s=w.s||s;return o}
// p: x,y; t inclinación; h giro de cabeza; nw,fw alas; nf,ff pies; na,fa giro de garras; tl cola;
// spine torso de espaldas; away cabeza de espaldas
function render(p){var o={},B=function(n){return o[n]=new Buf()},r=[p.x||0,p.y||0],t=(p.t||0)*Math.PI/180,A=function(q){var v=rotp(q,t,HIP);return [v[0]+r[0],v[1]+r[1]]},b,bc=A([31,33]),wc=A([28,47]),hc=A([36.5,13.5]);hc[0]+=p.hx||0;hc[1]+=p.hy||0;
 ['atras','cola','ala-lejana','pierna-lejana','pierna-cercana','torso','cabeza','ala-cercana','efectos'].forEach(B);
 if(p.bk)p.bk(o.atras);tail(o.cola,A([21,50]),p.tl===undefined?142:p.tl,p.to);
 if(p.fw)wing(o['ala-lejana'],at_(p.fw,A([41,26])),true);
 leg(o['pierna-lejana'],A([33,54]),p.ff,true,p.fa);leg(o['pierna-cercana'],A([24,54.5]),p.nf,false,p.na);
 // Torso en V: pecho grande y cintura estrecha.
 b=o.torso;var V=[[-15,-6],[-12.5,3],[-9.8,10],[-10.4,18],[-8.6,23.4],[-2.6,25.4],[3.4,24.8],[7.4,20.5],[8.6,12],[12.6,6],[15.4,-3]].map(function(q){return rotp([bc[0]+q[0],bc[1]+q[1]],t,bc)});
 wash(b,[ell(bc[0],bc[1]-2,15.4,12.4,t,2.3),shape(V)],stain([GREY,BLUE,GREY,GREY,VIOL,GREY],3,10),{l:.03,s:2});
 // De espaldas no se le ve la pechera.
 if(!p.spine)chest(b,bc,t);
 head(o.cabeza,p,hc,t*.4+(p.h||0)*Math.PI/180);
 if(p.nw)wing(o['ala-cercana'],at_(p.nw,A([20,26.5])),false);
 if(p.fx)p.fx(o.efectos);return o}
// Pechera clara, partida en dos, plumitas y abdomen marcado.
function chest(b,bc,t){ var C2=function(x,y){return rotp([bc[0]+x,bc[1]+y],t,bc)},q1=C2(-.6,-1.5),q2=C2(8.6,-2);
 wash(b,[ell(q1[0],q1[1],7.4,9.6,t+.12,2.3),ell(q2[0],q2[1],5.6,9,t-.12,2.3)],stain([SNOW,SNOW,TEAL,SNOW,ROSE,SNOW],15,9),{l:.16,s:8,line:0});
 for(var i=-7;i<=8;i++){var z=C2(4.4-i*.05,i),u=C2(-6+(i+7)*.72,7.2+Math.sin((i+7)/15*Math.PI)*2);if(i>-5)b.set(Math.round(vx(z[0])),Math.round(vy(z[1])),SNOW[1]);if(i<8&&i>-7)b.set(Math.round(vx(u[0])),Math.round(vy(u[1])),GREY[2])}
 [[-3.4,-1],[.4,-.2],[8,-.6],[-2,3.2],[1.6,3.6],[7.6,3.2]].forEach(function(q){var z=C2(q[0],q[1]);px(b,z[0]-1,z[1],['s.s','.s.'],{s:SNOW[1]})});
 [[1.5,12],[1.2,15.5]].forEach(function(q){var z=C2(q[0],q[1]);px(b,z[0]-3,z[1],['d....d','.dddd.'],{d:GREY[1]})})}
