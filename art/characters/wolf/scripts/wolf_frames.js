// Cuadros del Lobo. Las coordenadas son las del dibujo aprobado de 64x64; el lienzo es mayor.
var DX=23,DY=25,LN=hex('4c4068'),OUTC='76,64,104';
var C={g:hex('9096a5'),d:hex('74688a'),h:hex('b4bac8'),w:hex('eef1f7'),v:hex('c4b7d6'),f:hex('74688a'),fd:hex('574c70'),k:hex('241c33'),r:hex('e6206a')};
// --- Piezas en píxeles ---
function load(n){var s=SRC[n],p=s.pal.split(' ').map(hex),g=[];for(var y=0;y<64;y++)for(var x=0;x<64;x++){var c=s.rows[y].charCodeAt(x);g.push(c==46?null:p[c-97])}return g}
function crop(g,f){return g.map(function(c,i){return c&&f(i%64,i>>6)?c:null})}
function bare(g){return g.map(function(c){return c&&c.join()==OUTC?null:c})}
function same(a,b){return a===b||(a&&b&&a[0]==b[0]&&a[1]==b[1]&&a[2]==b[2])}
// Scale2x tres veces: al girar desde aquí los bordes quedan limpios.
function up(g,n){var o=new Array(n*n*4),m=n*2;for(var y=0;y<n;y++)for(var x=0;x<n;x++){var e=g[y*n+x],b=y?g[(y-1)*n+x]:null,h=y<n-1?g[(y+1)*n+x]:null,d=x?g[y*n+x-1]:null,f=x<n-1?g[y*n+x+1]:null,q=!same(b,h)&&!same(d,f),i=y*2*m+x*2;o[i]=q&&same(d,b)?d:e;o[i+1]=q&&same(b,f)?f:e;o[i+m]=q&&same(d,h)?d:e;o[i+m+1]=q&&same(h,f)?f:e}return o}
var BIG={};function big(n,g){return BIG[n]||(BIG[n]=up(up(up(g,64),128),256))}
function rot(p,a,c){var s=Math.sin(a),k=Math.cos(a),x=p[0]-c[0],y=p[1]-c[1];return [c[0]+x*k-y*s,c[1]+x*s+y*k]}
// Pone la pieza con su pivote en "to", girada "a" grados.
function put(b,name,g,piv,to,a,line,flip){var m=newMask(),r=a*Math.PI/180,s=Math.sin(-r),k=Math.cos(-r),G=a?big(name,g):null,tx=Math.round(to[0]),ty=Math.round(to[1]);
 for(var y=0;y<H;y++)for(var x=0;x<W;x++){var u=x-DX-tx,v=y-DY-ty,c;if(flip)u=-u;
  if(!a){u+=piv[0];v+=piv[1];c=u>=0&&v>=0&&u<64&&v<64?g[v*64+u]:null}
  else{var U=(piv[0]+.5+u*k-v*s)*8|0,V=(piv[1]+.5+u*s+v*k)*8|0;c=U>=0&&V>=0&&U<512&&V<512?G[V*512+U]:null}
  if(c){b.set(x,y,c);m[y*W+x]=1}}
 if(line)edge(b,m);return m}
function edge(b,m,no){for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(!M(m,x,y)&&!(no&&M(no,x,y))&&(M(m,x+1,y)||M(m,x-1,y)||M(m,x,y+1)||M(m,x,y-1)))b.set(x,y,LN)}
var P={};['cola','torso','melena','cabeza','cara'].forEach(function(n){P[n]=n=='cara'?load(n):bare(load(n))});
P.pieL=crop(bare(load('pierna-cercana')),function(x,y){return y>=55});
P.pieR=crop(bare(load('pierna-lejana')),function(x,y){return y>=56});
P.nleg=bare(load('pierna-cercana'));P.fleg=bare(load('pierna-lejana'));P.narm=bare(load('brazo-cercano'));P.farm=bare(load('brazo-lejano'));
// Caras: normal, parpadeo, golpe y KO.
function face(rows){var g=crop(P.cara,function(x,y){return !(y>=24&&y<=28&&x<=51&&x>=36)||(y>=28)});rows.forEach(function(r){for(var i=0;i<r[2].length;i++){var c=r[2][i];if(C[c])g[r[1]*64+r[0]+i]=C[c]}});return g}
P.blink=face([[37,25,'kk'],[39,26,'kkkk'],[47,25,'kkk']]);
P.hurt=face([[37,24,'kk'],[39,25,'kk'],[41,26,'k'],[39,27,'kk'],[37,28,'kk'],[48,24,'kk'],[47,25,'k'],[48,26,'kk'],[40,34,'kkkkkk'],[40,35,'krrrrk'],[41,36,'kkkk']]);
P.ko=face([[38,24,'k..k'],[39,25,'kk'],[39,26,'kk'],[38,27,'k..k'],[47,24,'k.k'],[48,25,'k'],[47,26,'k.k']]);
P.shout=crop(P.cara,function(){return true});[[42,34,'kkkkkk'],[42,35,'kwrrwk'],[43,36,'kkkk']].forEach(function(r){for(var i=0;i<r[2].length;i++)P.shout[r[1]*64+r[0]+i]=C[r[2][i]]});
// --- Brazos y piernas dibujados ---
function bend(a,b,l1,l2,side){var x=b[0]-a[0],y=b[1]-a[1],d=Math.max(Math.hypot(x,y),.01),q=Math.min(d,l1+l2-.01);q=Math.max(q,Math.abs(l1-l2)+.01);var k=(l1*l1+q*q-l2*l2)/(2*l1*q),t=Math.atan2(y,x)+side*Math.acos(clamp(k,-1,1));return [a[0]+Math.cos(t)*l1,a[1]+Math.sin(t)*l1]}
function L(c){return limb(c.map(function(p){return [p[0]+DX,p[1]+DY,p[2]]}))}
function cel(b,m,p,s,l){for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(M(m,x,y))b.set(x,y,!M(m,x+s-1,y+s)?p[0]:l&&!M(m,x-1,y-l)?p[2]:p[1])}
function arm(b,s,h,side,far){var e=bend(s,h,11.5,11,side),A=L([[s[0],s[1],3.9],[e[0],e[1],3.1]]),B=L([[e[0],e[1],3.1],[h[0],h[1],2.7]]),F=L([[h[0],h[1],4.3],[h[0],h[1],4.3]]),U=join(A,B);
 edge(b,A,B);edge(b,B,A);cel(b,A,far?[C.fd,C.f,C.f]:[C.d,C.g,C.h],3,far?0:2);cel(b,B,far?[C.fd,C.f,C.f]:[C.d,C.g,C.h],2,far?0:1);
 // Puño redondo: su contorno se abre hacia el antebrazo.
 var open=L([[e[0]+(h[0]-e[0])*.45,e[1]+(h[1]-e[1])*.45,2.2],[h[0],h[1],2.2]]);edge(b,F,open);cel(b,F,[C.v,C.w,C.w],2,0)}
function leg(b,h,f,far,left,side){var a=[f[0],f[1]-1],k=bend(h,a,8.5,8.5,side||-1),T=L([[h[0],h[1],far?4.2:5],[k[0],k[1],3.6]]),S=L([[k[0],k[1],3.4],[a[0],a[1],2.3]]),N=L([[k[0]+(a[0]-k[0])*.55,k[1]+(a[1]-k[1])*.55,2.7],[a[0],a[1],2.3]]),U=join(T,S),c=far?[C.fd,C.f,C.f]:[C.d,C.g,C.g];
 edge(b,U);cel(b,U,c,3,0);cel(b,N,[C.v,C.w,C.w],2,0);
 var m=put(new Buf(),'pie'+(left?'L':'R'),P[left?'pieL':'pieR'],left?[24,56]:[43,57],[f[0],f[1]],f[2]||0,false);
 var t=new Buf();put(t,'pie'+(left?'L':'R'),P[left?'pieL':'pieR'],left?[24,56]:[43,57],[f[0],f[1]],f[2]||0,false);
 edge(b,m,join(U,N));for(var i=0;i<m.length;i++)if(m[i])b.set(i%W,(i/W)|0,[t.d[i*4],t.d[i*4+1],t.d[i*4+2]])}
var HIP=[36,49],NS=[28,35],FS=[43,36],NK=[38,35],TL=[22,46],NH=[30,47],FH=[41,46];
// p: x,y cuerpo; t torso; h cabeza; hx,hy cabeza; c cola; nh,fh manos; nf,ff pies [x,y,ángulo]; nl pie cercano hacia atrás; face
var KOB=null;
function spin(k){var o={},n;if(!KOB){KOB={};var r=render(KO);for(n in r){var g=[];for(var i=0;i<4096;i++){var x=24+i%64,y=26+(i>>6),j=(y*W+x)*4;g.push(r[n].d[j+3]?[r[n].d[j],r[n].d[j+1],r[n].d[j+2]]:null)}KOB[n]=g}}
 for(n in KOB){var b=o[n]=new Buf(),G=big('ko-'+n,KOB[n]),a=k*Math.PI/4,c=Math.cos(a),s=Math.sin(a);for(var y=0;y<H;y++)for(var x=0;x<W;x++){var u=x+.5-56,v=y+.5-58,U=(32+u*c-v*s)*8|0,V=(32+u*s+v*c)*8|0;if(U>=0&&V>=0&&U<512&&V<512&&G[V*512+U])b.set(x,y,G[V*512+U])}}return o}
function render(p){if(p.spin!==undefined)return spin(p.spin);var r=[p.x||0,p.y||0],t=(p.t||0)*Math.PI/180,at=function(q){var v=rot(q,t,HIP);return [v[0]+r[0],v[1]+r[1]]},o={},B=function(n){return o[n]=new Buf()};
 var nk=at(NK),ha=(p.t||0)*.4+(p.h||0),tl=at(TL);nk[0]+=p.hx||0;nk[1]+=p.hy||0;
 put(B('cola'),'cola',P.cola,TL,tl,(p.t||0)*.5+(p.c||0),true);
 var b=B('brazo-lejano');if(p.fh)arm(b,at(FS),p.fh,p.fs||1,true);else put(b,'farm',P.farm,FS,at(FS),p.t||0,true);
 b=B('pierna-lejana');if(p.ff)leg(b,[FH[0]+r[0],FH[1]+r[1]],p.ff,true,false,p.ks);else put(b,'fleg',P.fleg,FH,FH,0,true);
 put(B('torso'),'torso',P.torso,HIP,[HIP[0]+r[0],HIP[1]+r[1]],p.t||0,true);
 put(B('melena'),'melena',P.melena,HIP,[HIP[0]+r[0],HIP[1]+r[1]],p.t||0,false);
 b=B('pierna-cercana');if(p.nf)leg(b,[NH[0]+r[0],NH[1]+r[1]],p.nf,false,p.nl,p.ks);else put(b,'nleg',P.nleg,NH,NH,0,true);
 put(B('cabeza'),'cabeza',P.cabeza,NK,nk,ha,true);
 var F=p.face||'cara';put(B('cara'),F,P[F],NK,nk,ha,false);
 b=B('brazo-cercano');if(p.nh)arm(b,at(NS),p.nh,p.ns||1,false);else put(b,'narm',P.narm,NS,at(NS),p.t||0,true);
 return o}
// --- Animaciones ---
var ANIM=[],F=[];function anim(n,list){ANIM.push([n,F.length,list.length]);F=F.concat(list)}
function mix(a,b){var o={},k;for(k in a)o[k]=a[k];for(k in b)o[k]=b[k];return o}
anim('idle',[{},{c:2},{y:1,c:3},{y:1,c:1}]);
anim('blink',[{face:'blink'}]);
anim('stretch',[{y:-1,t:-4,h:-3,nh:[15,30],fh:[54,20],fs:1,face:'blink'},{y:-2,t:-7,h:-6,c:-6,nh:[12,16],ns:1,fh:[56,12],face:'blink'},{y:-2,t:-7,h:-6,c:-1,nh:[13,15],fh:[57,11],face:'blink'}]);
anim('scratch',[{y:1,t:2,h:6,nh:[26,31],c:2},{y:1,t:2,h:7,nh:[29,28],c:4}]);
anim('look',[{h:4,fh:[56,27]},{h:5,hy:1,fh:[56,26]}]);
var i,W8=[],R8=[];
for(i=0;i<8;i++){var a=Math.PI*2*i/8,s=Math.sin(a),c=Math.cos(a),u=function(v){return Math.max(v,0)};
 W8.push({x:1,y:Math.round(1.4*Math.abs(c)),t:3,c:3*s,nf:[35+9*c,57-4*u(-s),14*u(-s)],ff:[37-9*c,57-4*u(s),14*u(s)],nh:[30-6*c,48-u(-c)],fh:[52+3*c,38]});
 R8.push({x:3,y:Math.round(2*Math.abs(c)-1),t:14,h:-9,c:-14+5*s,nf:[34+14*c,56-9*u(-s),34*u(-s)+(c<-.5?18:0)],ff:[38-14*c,56-9*u(s),34*u(s)+(c>.5?18:0)],nh:[36-13*c,45-3*Math.abs(c)],fh:[53+9*c,42-4*u(c)]})}
anim('walk',W8);anim('run',R8);
anim('jump',[{y:-1,t:5,h:-5,c:-16,nf:[27,59,28],ff:[46,52,12],nh:[24,49],fh:[56,30]},{y:-2,t:2,c:0,nf:[29,56,18],ff:[45,54,6],nh:[19,42],fh:[57,34]},{y:-2,t:-3,h:4,c:14,nf:[28,56,8],ff:[47,57,-10],nh:[13,28],fh:[58,24]}]);
anim('attack_1',[{x:-2,t:-6,h:2,fh:[45,31],fs:1,nh:[28,48],ff:[42,57]},{x:7,y:1,t:9,h:-7,c:-12,fh:[69,24],nh:[22,50],nf:[25,56,16],ff:[53,57],face:'shout'},{x:7,y:1,t:8,h:-6,c:-9,fh:[67,25],nh:[23,50],nf:[25,56,16],ff:[53,57],face:'shout'},{x:3,t:3,h:-2,c:-4,fh:[58,31],nh:[26,49],ff:[48,57]}]);
anim('attack_2',[{x:-4,y:1,t:-13,h:7,c:10,nh:[11,20],fh:[54,37],ff:[42,55,-10],nl:1,nf:[23,57]},{x:4,y:1,t:4,h:-2,c:-6,nh:[38,16],fh:[53,42],ns:1,ff:[50,57],nf:[25,57,10],face:'shout'},{x:11,y:3,t:18,h:-13,hx:-1,hy:-2,c:-22,nh:[67,32],ns:1,fh:[52,50],ff:[59,57],nf:[24,55,28],face:'shout'},{x:11,y:3,t:19,h:-13,c:-18,nh:[62,43],fh:[51,50],ff:[59,57],nf:[24,55,28],face:'shout'},{x:5,y:1,t:7,h:-5,c:-8,nh:[41,48],fh:[54,42],ff:[50,57],nf:[25,57,10]}]);
anim('block',[{x:-1,y:3,t:-3,h:6,c:6,nh:[50,28],ns:1,fh:[56,26],nf:[24,57],nl:1,ff:[45,57]},{x:-1,y:4,t:-3,h:6,c:8,nh:[50,29],fh:[56,27],nf:[24,57],nl:1,ff:[45,57]}]);
anim('hit',[{x:-4,y:1,t:-15,h:-13,c:14,nh:[33,49],fh:[60,42],ff:[43,56,-16],face:'hurt'},{x:-2,y:1,t:-9,h:-7,c:9,nh:[30,49],fh:[58,42],ff:[43,57,-6],face:'hurt'}]);
anim('launched',[{x:-3,y:-6,t:-42,h:10,c:24,nh:[42,30],ns:1,fh:[60,24],nf:[49,54,-40],ff:[56,46,-55],face:'hurt'},{x:-3,y:-6,t:-48,h:12,c:30,nh:[40,28],fh:[58,21],nf:[50,52,-46],ff:[57,44,-60],face:'hurt'}]);
// KO: sale volando y da vueltas hacia atrás. Es una sola pose girada en ocho pasos.
var KO={x:0,y:-4,t:-34,h:6,c:26,nh:[24,20],ns:1,fh:[60,24],nf:[50,50,-36],ff:[56,42,-52],face:'ko'};
anim('ko',[0,1,2,3,4,5,6,7].map(function(k){return {spin:k}}));
// Golpe especial: se prepara, araña con el brazo lejano, con el cercano, y termina cansado.
var RUSH={x:8,y:2,t:15,h:-11,face:'shout'};
anim('special',[{x:-3,y:3,t:4,h:-2,c:-8,nh:[12,24],ns:1,fh:[52,16],nf:[23,57],nl:1,ff:[46,57],face:'shout'},
 mix(RUSH,{c:-20,fh:[66,17],nh:[22,36],nf:[24,55,26],ff:[56,57]}),
 mix(RUSH,{x:9,c:-15,fh:[70,43],nh:[24,20],ns:1,nf:[28,53,20],ff:[55,57]}),
 mix(RUSH,{x:9,c:-20,nh:[62,14],ns:1,fh:[58,38],nf:[52,57],ff:[34,54,24]}),
 mix(RUSH,{x:10,c:-15,nh:[67,45],ns:1,fh:[60,20],nf:[51,57],ff:[38,52,18]}),
 {x:3,y:4,t:15,h:-2,hy:1,c:6,nh:[37,53],fh:[54,51],nf:[25,57,6],ff:[50,57]}]);
