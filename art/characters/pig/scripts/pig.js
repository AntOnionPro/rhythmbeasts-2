// Cerdo por piezas: todo se calcula desde la pose, sin girar dibujos, para que los píxeles queden limpios.
// Coordenadas de 64x64 con los pies en y=62. El lienzo es de 112x96, igual que el del Lobo.
var DX=24,DY=26,LN=hex('5e2140'),SKIN=pal('a8466a d06f8c ec97a4 f9b8b6 ffd8cd'),SKINF=pal('8f3a5e b05878 cc7890 d98d9c e6a0a8'),NOSE=pal('c98a90 eec0b0 fbe0cc fff1df'),EYE=hex('24162c'),MUD=pal('46242c 6a3a38 8c5444 b07a58 d4a47c'),WHITE=hex('fff8ee'),NOSTRIL=hex('a03a5c');
function mask(){return new Uint8Array(W*H)}
function at(m,x,y){return x>=0&&y>=0&&x<W&&y<H&&m[y*W+x]}
function rotp(p,a,c){var s=Math.sin(a),k=Math.cos(a),x=p[0]-c[0],y=p[1]-c[1];return [c[0]+x*k-y*s,c[1]+x*s+y*k]}
// Cuerpos: superelipse [cx,cy,rx,ry,exponente,giro].
function boxed(f,x0,y0,x1,y1){f.box=[x0,y0,x1,y1];return f}
function sell(p){var R=Math.hypot(p[2],p[3])+1;return boxed(function(x,y){var q=rotp([x,y],-(p[5]||0),p),u=(q[0]-p[0])/p[2],v=(q[1]-p[1])/p[3],n=p[4]||2,d=Math.pow(Math.abs(u),n)+Math.pow(Math.abs(v),n);return d>1?null:[u,v,Math.sqrt(Math.max(0,1-u*u*.8-v*v*.8))*Math.min(p[2],p[3])]},p[0]-R,p[1]-R,p[0]+R,p[1]+R)}
// Pinta varios cuerpos unidos con un solo contorno. Los tonos van por zonas, sin tramado.
function solid(b,L,p,o){o=o||{};var m=mask(),X0=W,Y0=H,X1=0,Y1=0;L.forEach(function(f){var q=f.box;X0=Math.min(X0,q[0]+DX);Y0=Math.min(Y0,q[1]+DY);X1=Math.max(X1,q[2]+DX);Y1=Math.max(Y1,q[3]+DY)});X0=Math.max(0,Math.floor(X0));Y0=Math.max(0,Math.floor(Y0));X1=Math.min(W-1,X1);Y1=Math.min(H-1,Y1);for(var y=Y0;y<=Y1;y++)for(var x=X0;x<=X1;x++){var best=null;for(var j=0;j<L.length;j++){var h=L[j](x-DX,y-DY);if(h&&(!best||h[2]>best[2]))best=h}if(!best)continue;m[y*W+x]=1;
  var l=-best[0]*.3-best[1]*.78+.12+(o.lift||0),n=p.length,i=n==5?(l>.74?4:l>.38?3:l>-.22?2:l>-.62?1:0):n==4?(l>.6?3:l>.05?2:l>-.45?1:0):(l>.4?2:l>-.2?1:0);b.set(x,y,p[i])}
 if(o.line!==0)rim(b,m,o.over);return m}
function rim(b,m,over){for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(!at(m,x,y)&&(at(m,x+1,y)||at(m,x-1,y)||at(m,x,y+1)||at(m,x,y-1))&&!(over&&at(over,x,y)))b.set(x,y,LN)}
function area(b,pts,c,line){var m=mask(),P=pts.map(function(p){return [p[0]+DX,p[1]+DY]});poly({set:function(x,y){if(x>=0&&y>=0&&x<W&&y<H)m[y*W+x]=1}},P,function(){return 1});for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(m[y*W+x])b.set(x,y,typeof c=='function'?c(x-DX,y-DY):c);if(line!==0)rim(b,m);return m}
function px(b,x,y,rows,C,flip){rows.forEach(function(r,j){for(var i=0;i<r.length;i++){var c=C[r[i]];if(c)b.set(Math.round(x)+DX+(flip?r.length-1-i:i),Math.round(y)+DY+j,c)}})}
var HIP=[31,50],INK={k:EYE,w:WHITE,n:NOSTRIL,l:LN,r:hex('c8324a'),t:hex('ffb0a8'),d:SKIN[1],s:SKIN[0]};
// Las cejas llevan la expresión. Se dibujan las del ojo cercano y se reflejan para el lejano.
var BROWS={calm:[-11,['..kkkk','kkkk..']],focus:[-10,['kkkkkk','kkkkkk']],rage:[-11,['kk....','kkkk..','.kkkkk','...kkk']],worry:[-11,['....kk','..kkkk','kkkk..','kk....']],up:[-11,['.kkkk.','kkkkkk','k....k']],sad:[-11,['...kkk','.kkkk.','kkk...']]};
var EYES={open:[-8,['.kk.','kwwk','kwkk','kkkk','kkkk','kkkk','.kk.']],wide:[-8,['.kk.','kwwk','kwwk','kwkk','kkkk','kkkk','kkkk','.kk.']],half:[-6,['kkkk','kwkk','kkkk','kkkk','.kk.']],blink:[-4,['k..k','.kk.']],shut:[-6,['kk..','..kk','kk..']],joy:[-6,['.kk.','k..k','k..k']],squint:[-6,['kkkk','kwwk','.kk.']]};
function mirror(L){return L.map(function(r){return r.split('').reverse().join('')})}
function look(b,c,f){var B=BROWS[f[0]],E=EYES[f[1]],B2=f[2]?BROWS[f[2]]:B,flip=f[1]=='shut';px(b,c[0]-2,c[1]+E[0],E[1],INK);px(b,c[0]+8,c[1]+E[0],flip?mirror(E[1]):E[1],INK);px(b,c[0]-3,c[1]+B[0],B[1],INK);px(b,c[0]+7,c[1]+B2[0],mirror(B2[1]),INK)}
// Sin brazos: los puños flotan. Un pliegue marca los dedos.
function arm(b,s,h,side,far){solid(b,[sell([h[0],h[1],6.1,5.7,2.7])],far?SKINF:SKIN);var c=(far?SKINF:SKIN)[0];[[1,-1],[2,-1],[3,-1],[1,2],[2,2],[3,2]].forEach(function(q){b.set(Math.round(h[0]+q[0])+DX,Math.round(h[1]+q[1])+DY,c)})}
// Pata de una sola pieza: un bloque casi recto, con la base plana y las esquinas apenas recortadas.
function block(h,f,w,kick){var dx=f[0]-h[0],dy=f[1]-h[1],l=Math.hypot(dx,dy);return boxed(function(x,y){var t,u;if(kick){t=((x-h[0])*dx+(y-h[1])*dy)/l;u=(-(x-h[0])*dy+(y-h[1])*dx)/l}else{t=(y-h[1])*l/dy;u=x-h[0]-dx*clamp((t+3)/(l*.45+3),0,1)}
  var r=w-(t<1?1.5-t*.5:0)-(t>l-1?1:0)+(t>l*.6?.4:0);if(t<-3||t>l||Math.abs(u)>r)return null;return kick?[0,u/w*.8,w]:[u/w*1.3,.1,w]},Math.min(h[0],f[0])-9,Math.min(h[1],f[1])-9,Math.max(h[0],f[0])+9,Math.max(h[1],f[1])+9)}
function leg(b,h,f,far){solid(b,[block(h,f,5.6,Math.abs(f[2]||0)>30)],far?SKINF:SKIN)}
function ear(b,c,dir,far,flop){var p=far?SKINF:SKIN,X=function(a,q){return [c[0]+a*dir,c[1]+q+flop*(Math.abs(a)>4?1:0)]};
 var q=X(2,1);solid(b,[sell([q[0],q[1],5.2,5.2,2])],far?SKINF:SKIN);q=X(2.4,1.6);var m=sell([q[0],q[1],2.9,3,2]);for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(m(x-DX,y-DY))b.set(x,y,far?p[0]:p[1])}
// p: x,y cuerpo; t inclinación; h giro de cabeza; hx,hy; nh,fh manos; nf,ff pies; face [cejas, ojos]; c cola; fr, nr giro de puños
function render(p){var o={},B=function(n){return o[n]=new Buf()},r=[p.x||0,p.y||0],t=(p.t||0)*Math.PI/180,sq=p.sq||0,A=function(q){var v=rotp(q,t,HIP);return [v[0]+r[0],v[1]+r[1]]},b,bc=A([31,42+sq]),hc=A([37,22+sq*2]);hc[0]+=p.hx||0;hc[1]+=p.hy||0;
 var ha=t*.35+(p.h||0)*Math.PI/180,Q=function(x,y){return rotp([hc[0]+x,hc[1]+y],ha,hc)};
 b=B('cola');var c=A([16,43]),w=p.c||0;px(b,c[0]-9,c[1]-7+w,['..llll...','.lmmmml..','lmmllmml.','lmllllml.','lmlmmlml.','lmmmllml.','.lllmmml.','...lmmmml','....lllll'],{l:LN,m:SKIN[3]});
 b=B('brazo-lejano');arm(b,A([42,38]),p.fh||A([53,40]),p.fs||-1,true);
 b=B('pierna-lejana');leg(b,[37+r[0],51+r[1]],p.ff||[40,62],true,p.fk);
 b=B('torso');solid(b,[sell([bc[0],bc[1],15,13.2-sq,2.5,t])],SKIN);
 var belly=A([36,45+sq]);for(var y=0;y<H;y++)for(var x=0;x<W;x++){var h=sell([belly[0],belly[1],9.5,8.5-sq,2.3,t])(x-DX,y-DY);if(h&&b.has(x,y)&&sell([bc[0],bc[1],14,12.2-sq,2.5,t])(x-DX,y-DY))b.set(x,y,h[1]>.45?SKIN[3]:SKIN[4])}
 b=B('pierna-cercana');leg(b,[25+r[0],51+r[1]],p.nf||[23,62],false,p.nk);
 b=B('cabeza');var e1=Q(9,-11),e2=Q(-9,-11);ear(b,e1,1,true,p.flop||0);
 solid(b,[sell([hc[0],hc[1],14.5,12.6,2.9,ha]),sell([hc[0]-5,hc[1]+4,11,9.4,2.6,ha])],SKIN);
 ear(b,e2,-1,false,p.flop||0);
 b=B('cara');var n=Q(7.5,2.8),f=[Math.round(Q(0,-1.6)[0]),Math.round(Q(0,-1.6)[1])];
 look(b,f,p.face||['calm','open']);
 solid(b,[sell([n[0],n[1],7,4.4,3.6,ha])],NOSE,{lift:.25});px(b,n[0]-3,n[1]-1.5,['nn..nn','nn..nn','nn..nn'],INK);
 b=B('brazo-cercano');arm(b,A([20,37]),p.nh||A([18,52]),p.ns||1,false);
 return o}

