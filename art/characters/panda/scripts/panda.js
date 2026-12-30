// Panda por piezas, calculadas desde la pose. Coordenadas de 64x64 con los pies en y=62.
var FUR=pal('1e1a30 2a2742 3a3858 53527a 7675a0'),FURF=pal('1a172a 221f36 2e2b46 403e60 5a5880'),SNOW=pal('8683a6 b4b0ca dcd8e6 f3eff2 fffdf6'),STRAW=pal('7c4a2c b47a3a dda750 f3cf7c fdeeb4'),CANE=pal('2c6238 4c9444 84c458 c6ec8c'),PINK=pal('a8487a dc749e f6a8c2 ffd4e0'),INKK=hex('171326'),IVORY=hex('fffdf6'),BLUSH=hex('f4a4b4');
var HIP=[31,52],C1={k:INKK,w:IVORY,b:BLUSH,f:FUR[1],s:SNOW[1],p:PINK[1],q:PINK[2],r:PINK[3],y:STRAW[3],g:CANE[1],h:CANE[2],i:CANE[3],d:PINK[0],t:hex('e0607c')};
function cap(a,c,r,r2){var dx=c[0]-a[0],dy=c[1]-a[1],l=Math.max(.01,Math.hypot(dx,dy));return boxed(function(x,y){var t=clamp(((x-a[0])*dx+(y-a[1])*dy)/l/l,0,1),w=r+(r2-r)*t,u=(x-a[0]-dx*t)/w,v=(y-a[1]-dy*t)/w,d=u*u+v*v;return d>1?null:[u,v,Math.sqrt(1-d)*w+t*2]},Math.min(a[0],c[0])-9,Math.min(a[1],c[1])-9,Math.max(a[0],c[0])+9,Math.max(a[1],c[1])+9)}
function recolor(b,from,to,test){for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(b.has(x,y)&&test(ux(x),uy(y))){var i=(y*W+x)*4;for(var k=0;k<from.length;k++)if(b.d[i]==from[k][0]&&b.d[i+1]==from[k][1]&&b.d[i+2]==from[k][2]){b.set(x,y,to[k]);break}}}
function elbow(s,h,side,l){var dx=h[0]-s[0],dy=h[1]-s[1],d=Math.max(.1,Math.hypot(dx,dy)),k=d<2*l?Math.sqrt(l*l-d*d/4):0;return [s[0]+dx/2-dy/d*k*side,s[1]+dy/2+dx/d*k*side]}
// Brazo de una sola pieza, corto y con la punta redonda. El puño no lleva línea que lo separe.
function limb(b,s,h,side,far){var e=elbow(s,h,side,7);solid(b,[cap(s,e,6.2,6),cap(e,h,6,5.7)],far?FURF:FUR,{lift:-.05})}
// Pone la punta de un brazo ya dibujado por encima de lo que sostiene.
function grip(b,from,h){for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(from.has(x,y)&&Math.hypot(ux(x)-h[0],uy(y)-h[1])<7.4){var i=(y*W+x)*4;b.set(x,y,[from.d[i],from.d[i+1],from.d[i+2]])}}
// Bastón: [x, y del centro, ángulo, largo]. Nudos cada 11 píxeles y dos hojas en la punta.
function staff(b,q){var a=q[2]*Math.PI/180,c=Math.cos(a),s=Math.sin(a),L=q[3]||62,m=mask();for(var y=0;y<H;y++)for(var x=0;x<W;x++){var X=ux(x)-q[0],Y=uy(y)-q[1],t=X*c+Y*s+L/2,u=-X*s+Y*c;if(t<0||t>L)continue;var n=((t+5)%12),k=n<1.3,w=k||n>10.8?2.5:1.95;if(Math.abs(u)>w)continue;m[y*W+x]=1;var lit=Math.abs(c)>.5?-u*Math.sign(c):u*Math.sign(s);b.set(x,y,k?CANE[0]:lit>.75?CANE[3]:lit>-.6?CANE[2]:CANE[1])}
 rim(b,m);if(q[4]===0)return;
 var T=[q[0]+c*(L/2-5),q[1]+s*(L/2-5)],N=[-s,c];[[1,-7,8],[-1,-3,8]].forEach(function(f){var R=[T[0]+N[0]*2*f[0],T[1]+N[1]*2*f[0]],E=[R[0]+N[0]*f[2]*f[0]*.75+c*f[1],R[1]+N[1]*f[2]*f[0]*.75+s*f[1]+2],M=[(R[0]+E[0])/2,(R[1]+E[1])/2],d=[(E[1]-R[1])*.28,-(E[0]-R[0])*.28];area(b,[R,[M[0]+d[0],M[1]+d[1]],E,[M[0]-d[0],M[1]-d[1]]],function(x,y){return ((x-M[0])*d[0]+(y-M[1])*d[1])>0?CANE[2]:CANE[1]})})}
// Abanico abierto: radio r, hacia el ángulo a, con varillas y borde claro.
function fan(b,x0,y0,r,a,open){a=a*Math.PI/180;open=open||1.15;var m=mask();for(var y=0;y<H;y++)for(var x=0;x<W;x++){var X=ux(x)-x0,Y=uy(y)-y0,d=Math.hypot(X,Y),g=Math.atan2(Y,X)-a;g=Math.atan2(Math.sin(g),Math.cos(g));if(d>r||Math.abs(g)>open)continue;m[y*W+x]=1;var k=Math.floor((g+open)/(2*open)*7*2)%2;b.set(x,y,d<r*.38?(k?STRAW[1]:STRAW[3]):d>r-1.6?IVORY:d>r-3?PINK[1]:k?PINK[2]:PINK[3])}nubs(b,m);rim(b,m)}
// Pierna que patea: va recta hasta el pie, que queda de frente al golpe. k: x, y del pie.
function kick(b,a,k){var g=Math.atan2(k[1]-a[1],k[0]-a[0]),c=Math.cos(g),s=Math.sin(g);solid(b,[cap(a,[k[0]-c*3,k[1]-s*3],7,5.6),cap([k[0]+s*4,k[1]-c*4],[k[0]-s*2.5,k[1]+c*2.5],4,4)],FURF)}
var o_,EYE_={open:['ww.','wkk','wkk','.w.'],focus:['w..','wwk','wkk','.w.'],joy:['...','.w.','w.w','...'],shut:['...','...','www','...'],pain:['w..','.ww','w..','...'],wide:['www','wkk','wkk','www'],hurt:['w..','.ww','w..','...']};
var BROW_={calm:[['.kkk','k...'],['kkk.','...k']],rage:[['kk..','.kkk'],['..kk','kkk.']],worry:[['..kk','kk..'],['kk..','..kk']]};
function head(p,o,B,hc,ha){var Q=function(x,y){return rotp([hc[0]+x,hc[1]+y],ha,hc)},b=B('orejas'),e;
 [[11.5,-10.5,true],[-11,-10.5,false]].forEach(function(q){e=Q(q[0],q[1]);solid(b,[sell([e[0],e[1],5.4,5.2,2])],q[2]?FURF:FUR)});
 b=B('cabeza');solid(b,[sell([hc[0],hc[1],15,12.2,2.5,ha]),sell([hc[0]-1,hc[1]+3.5,15.6,9.4,2.5,ha])],SNOW,{lift:.34});
 b=B('cara');var L=Q(-1.5,-.2),R=Q(10.2,-.2);
 [[L,.45,4],[R,-.45,3.4]].forEach(function(q){var f=sell([q[0][0],q[0][1]+1,q[2],4.7,2.1,q[1]+ha]);for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(f(ux(x),uy(y)))b.set(x,y,FUR[1])});
 var E=EYE_[p.face[1]],W2=BROW_[p.face[0]];px(b,L[0]-1,L[1]-1,E,C1);if(p.face[2])px(b,R[0]-1,R[1]-1,EYE_[p.face[2]],C1);else px(b,R[0]-1,R[1]-1,p.face[1]=='hurt'?E.map(function(r){return r.split('').reverse().join('')}):E,C1);
 px(b,L[0]-2,L[1]-7,W2[0],C1);px(b,R[0]-1,R[1]-7,W2[1],C1);
 var n=Q(5.6,4);px(b,n[0]-2,n[1]-1,['kkkk','kkkk','.kk.'],C1);
 var M={smile:['k..k..k','.kk.kk.'],open:['.kkkkk.','.kttk..','..kk...'],firm:['.......','.kkkkk.'],chew:['..kkk..','.k...k.']}[p.mouth||'smile'];px(b,n[0]-3,n[1]+2,M,C1);
 e=Q(-6.5,6);px(b,e[0]-2,e[1]-1,['.bbb.','bbbbb'],C1);e=Q(13,6);px(b,e[0]-1,e[1]-1,['bb.','bbb'],C1);
 b=B('sombrero');if(p.hat=='hat'){var m=mask();for(var y=0;y<H;y++)for(var x=0;x<W;x++){var q=rotp([ux(x),uy(y)],-ha,hc),X=q[0]-hc[0]-1,Y=q[1]-hc[1],a=Math.abs(X)/21;if(a>1)continue;var top=-26+18.5*Math.pow(a,.8),bot=-7.5+3.4*Math.sqrt(1-a*a);if(Y<top||Y>bot)continue;m[y*W+x]=1;
   var h=clamp((Y+26)/19,0,1),r=X/(21*Math.max(.12,h)),v=.62-r*.42-(Y>bot-2?.5:0)+(Math.floor(h*8.5+Math.abs(r)*.8)%2?.09:-.07)+((Math.floor((r+1)*7)%2)?.05:-.05);
   var band=h>.52&&h<.7;b.set(x,y,Y>bot-1.2?STRAW[1]:band?PINK[clamp(Math.floor((.75-r*.5)*3.2),0,3)]:STRAW[clamp(Math.floor(v*5),0,4)])}rim(b,m);var f=Q(-7,-11.5);px(b,f[0]-3,f[1]-2,['..kk...','.krrkk.','krrrrrk','krryrrk','.krrrk.','..kkk..'],C1)}
 if(p.hat=='band'){var ff=sell([hc[0],hc[1],15,12.2,2.5,ha]);for(y=0;y<H;y++)for(x=0;x<W;x++){var z=rotp([ux(x),uy(y)],-ha,hc),Y2=z[1]-hc[1]+.012*Math.pow(z[0]-hc[0],2);if(Y2>-9.6&&Y2<-5.6&&ff(ux(x),uy(y)))b.set(x,y,Y2<-8.6||Y2>-6.6?PINK[1]:PINK[2])}e=Q(-14,-6);area(b,[[e[0],e[1]-1],[e[0]-9,e[1]-3+(p.c||0)],[e[0]-7,e[1]+1],[e[0]-10,e[1]+4+(p.c||0)],[e[0],e[1]+2]],PINK[2])}}
// p: x,y; t inclinación; h giro de cabeza; nh,fh manos; ns,fs codos; nf,ff pies; st bastón; sit sentado
function render(p){var o=o_={},B=function(n){return o[n]=new Buf()},r=[p.x||0,p.y||0],t=(p.t||0)*Math.PI/180,A=function(q){var v=rotp(q,t,HIP);return [v[0]+r[0],v[1]+r[1]]},b,x,y,s=p.sit?6:0,bc=A([31,42+s]),hc=A([36,21+s]);hc[0]+=p.hx||0;hc[1]+=p.hy||0;
 p.face=p.face||['calm','open'];var n1=A([18,37.5+s*.7]),f1=A([44,38+s*.7]),nh=p.nh,fh=p.fh;
 b=B('atras');(p.back||[]).forEach(function(f){fan(b,f[0],f[1],f[2],f[3],f[4])});
 if(p.st&&p.sb){staff(b,p.st)}
 b=B('brazo-lejano');limb(b,f1,fh,p.fs||-1,true);
 b=B('pierna-lejana');if(p.fk)kick(b,[40+r[0],52+r[1]],p.fk);else if(!p.sit)solid(b,[cap([40+r[0],54+r[1]],[p.ff[0],p.ff[1]-4],6.8,5.8),cap([p.ff[0]-2,p.ff[1]-3.2],[p.ff[0]+3,p.ff[1]-3.2],3.8,3.8)],FURF);
 b=B('pierna-cercana');if(!p.sit)solid(b,[cap([22+r[0],54+r[1]],[p.nf[0],p.nf[1]-4],7,6),cap([p.nf[0]-2,p.nf[1]-3.4],[p.nf[0]+3.5,p.nf[1]-3],3.6,3.6)],FUR);
 b=B('torso');var bd=sell([bc[0],bc[1],17.4,p.sit?14.6:15.4,2.35,t]);solid(b,[bd],SNOW,{lift:.3});
 recolor(b,SNOW,FUR,function(X,Y){var q=rotp([X,Y],-t,bc);return q[1]-bc[1]<-2.6-.018*Math.pow(q[0]-bc[0]-4,2)+1.5});
 if(p.belt){for(y=0;y<H;y++)for(x=0;x<W;x++){var q=rotp([ux(x),uy(y)],-t,bc),Y=q[1]-bc[1]-5+.02*Math.pow(q[0]-bc[0]-3,2);if(bd(ux(x),uy(y))&&Y>-2.2&&Y<2.4)b.set(x,y,Y<-1.2?PINK[3]:Y>1.4?PINK[1]:PINK[2])}var k=A([41,46+s]);area(b,[[k[0],k[1]],[k[0]-3,k[1]+10],[k[0]+1,k[1]+8],[k[0]+4,k[1]+11],[k[0]+3,k[1]]],PINK[2]);solid(b,[sell([k[0]+1,k[1],3,2.7,2])],PINK)}
 b=B('patas-sentado');if(p.sit)[[43,true],[20,false]].forEach(function(q){var X=q[0]+r[0],Y=55.6+r[1];solid(b,[cap([X+(q[1]?-5:4),Y-1],[X,Y],6.6,6.8)],q[1]?FURF:FUR);var f=sell([X+1,Y+.4,5.6,6,2.2]);solid(b,[f],q[1]?FURF:FUR,{lift:.25});px(b,X-2,Y-3.5,['p.p.p','.....','.qqq.','qqqqq','.qqq.'],C1)});
 head(p,o,B,hc,ha=t*.35+(p.h||0)*Math.PI/180);
 b=B('baston');if(p.st&&!p.sb)staff(b,p.st);
 b=B('mano-lejana');if(p.fo)grip(b,o['brazo-lejano'],fh);if(p.ff2)p.ff2.forEach(function(f){fan(b,f[0],f[1],f[2],f[3],f[4]);grip(b,o['brazo-lejano'],fh)});
 b=B('brazo-cercano');limb(b,n1,nh,p.ns||1,false);
 b=B('efectos');if(p.fx)p.fx(b);if(p.nf2)p.nf2.forEach(function(f){fan(b,f[0],f[1],f[2],f[3],f[4]);grip(b,o['brazo-cercano'],nh)});
 return o}
var ha;
