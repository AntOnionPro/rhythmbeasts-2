// Aire que deja el Lobo en sus movimientos rápidos: cintas finas que lo rodean. Lienzo de 176x144,
// con el centro del cuerpo en x=88 y el piso en y=120. "atras" va detrás del cuerpo y "frente" encima.
var AIR=[[255,255,255,215],[214,232,250,150],[176,204,236,85]],MOON=[[255,252,226,235],[250,232,160,170],[214,196,236,95]];
var LIMIT=999;function px(b,x,y,c){x|=0;y|=0;if(x<0||y<0||x>=W||y>=H||y>LIMIT)return;var i=(y*W+x)*4;if(b.d[i+3]>=c[3])return;b.d[i]=c[0];b.d[i+1]=c[1];b.d[i+2]=c[2];b.d[i+3]=c[3]}
// Cinta: "f(t)" da el punto. Es gruesa cerca de la punta (t=1) y se deshace hacia la cola.
function ribbon(f,w,cols,o){o=o||{};var n=o.n||260,a=o.from||0,z=o.to===undefined?1:o.to;for(var i=0;i<=n;i++){var t=i/n;if(t<a||t>z)continue;
 var u=(t-a)/(z-a),k=Math.pow(u,1.3)*(u>.9?Math.max(0,(1-u)*10):1)*w,p=f(t),q=f(Math.min(t+.004,1.004)),L=Math.hypot(q[0]-p[0],q[1]-p[1])||1,nx=-(q[1]-p[1])/L,ny=(q[0]-p[0])/L,b=p[2]?BACK:FRONT;
 // La cola se corta una o dos veces, para que se vea como aire y no como tela.
 var cut=.1+.2*hash(o.seed||1,2,7);if(Math.abs(u-cut)<.025||Math.abs(u-cut-.17)<.015)continue;
 for(var r=-k;r<=k;r+=.5){var e=Math.abs(r)/(k||1),c=u<.4?cols[2]:e<.35?cols[0]:e<.75?cols[1]:cols[2];px(b,Math.round(p[0]+nx*r),Math.round(p[1]+ny*r),c)}}}
var R=Math.PI/180;
function arc(cx,cy,rx,ry,a0,a1,tilt,ring){var s=Math.sin((tilt||0)*R),k=Math.cos((tilt||0)*R);return function(t){var a=(a0+(a1-a0)*t)*R,x=Math.cos(a)*rx,y=Math.sin(a)*ry;return [cx+x*k-y*s,cy+x*s+y*k,ring&&Math.sin(a)<0]}}
function lines(L,cols){L.forEach(function(l,i){for(var x=0;x<=l[2];x++){var u=x/l[2];px(FRONT,l[0]+x,l[1],u>.55?cols[1]:cols[2]);if(l[3]&&u>.6)px(FRONT,l[0]+x,l[1]+1,cols[2])}})}
function dust(cx,cy,r,s){for(var i=0;i<9;i++){var a=Math.PI*(1+i/8),d=r*(.6+.5*hash(i,s,3)),x=cx+Math.cos(a)*d*1.5,y=cy+Math.sin(a)*d*.45,z=Math.max(1,3.2*(1-r/26));for(var v=-z;v<=z;v++)for(var u=-z;u<=z;u++)if(u*u+v*v<=z*z)px(FRONT,x+u,y+v,v<0?AIR[1]:AIR[2])}}
var CX=88,FY=120,MY=FY-34;
var AF=[
 // Colmillo: aire que se junta atrás, líneas de velocidad y dos cintas que se cierran como colmillos.
 function(){ribbon(arc(CX-10,MY+4,26,20,20,200),1.2,AIR,{seed:3})},
 function(){ribbon(arc(CX-12,MY+4,31,24,10,250),1.8,AIR,{seed:4});ribbon(arc(CX-12,MY+4,22,16,60,280),1.1,AIR,{seed:5})},
 function(){lines([[34,70,44,1],[24,84,52,0],[38,98,40,1],[30,110,34,0]],AIR);dust(CX-26,FY-1,10,1)},
 function(){ribbon(arc(CX+8,MY-2,46,30,-150,-12),4.2,AIR,{seed:6});ribbon(arc(CX+8,MY+2,46,30,150,12),4.2,AIR,{seed:7});lines([[22,78,46,0],[30,96,40,0]],AIR);dust(CX-30,FY-1,16,1)},
 function(){ribbon(arc(CX+9,MY-2,50,34,-120,6),3.2,AIR,{seed:6,from:.25});ribbon(arc(CX+9,MY+2,50,34,120,-6),3.2,AIR,{seed:7,from:.25})},
 function(){ribbon(arc(CX+10,MY-2,53,38,-80,10),1.6,AIR,{seed:6,from:.4});ribbon(arc(CX+10,MY+2,53,38,80,-10),1.6,AIR,{seed:7,from:.4})},
 null,
 // Acecho: el aire sale del piso, gira con la voltereta y termina en un zarpazo.
 function(){ribbon(arc(CX,FY-6,30,7,-20,200,0,true),1.2,AIR,{seed:8})},
 function(){ribbon(arc(CX,FY-10,27,8,-160,200,0,true),1.7,AIR,{seed:8});ribbon(function(t){return [CX-20+t*8,FY-2-t*62]},1.4,AIR,{seed:9});dust(CX,FY-1,14,2)}
];
for(var i=0;i<5;i++)(function(i){AF.push(function(){var a=40+i*70;ribbon(arc(CX,MY+4,32,31,a-250,a-20),2.6-.2*Math.abs(i-2),AIR,{seed:10+i});ribbon(arc(CX,MY+4,24,23,a-70,a+90),1.3,AIR,{seed:20+i})})})(i);
AF.push(function(){ribbon(arc(CX-2,FY-5,34,7,170,20,0,true),1.6,AIR,{seed:15});dust(CX,FY-1,12,3)},
 function(){ribbon(arc(CX+2,MY+4,47,40,100,-28),4.4,AIR,{seed:16})},
 function(){ribbon(arc(CX+2,MY+3,50,44,40,-62),3,AIR,{seed:16,from:.2})},
 function(){ribbon(arc(CX+2,MY+2,52,48,0,-84),1.4,AIR,{seed:16,from:.35})},
 // Luna llena: el pie deja la luna dibujada en el aire.
 function(){ribbon(arc(CX,FY-6,28,6,-10,190,0,true),1.2,AIR,{seed:17})},
 function(){ribbon(arc(CX+4,MY,36,38,130,40),2,AIR,{seed:18});dust(CX,FY-1,12,4)});
[[-24,170,3.4],[-68,190,4.6],[-116,220,5.4],[-172,250,5],[-236,240,3.8],[-290,190,2.2]].forEach(function(m,i){AF.push(function(){ribbon(arc(CX+3,MY-2,44,43,m[0]+m[1],m[0]),m[2],MOON,{seed:30+i,n:520});if(i<5)ribbon(arc(CX+3,MY-2,34,33,m[0]+m[1]*.6,m[0]+8),1,AIR,{seed:40+i})})});
AF.push(function(){ribbon(arc(CX-3,FY-5,32,6,190,10,0,true),1.4,AIR,{seed:36});dust(CX-3,FY-1,14,5)},
 // Patada voladora.
 function(){ribbon(arc(CX-4,MY+4,26,22,200,40),1.2,AIR,{seed:50})},
 function(){lines([[38,80,40,1],[30,92,48,0],[44,104,32,1]],AIR);ribbon(function(t){return [CX-6+t*52,MY+24-t*8-Math.sin(t*3.1)*6]},3.4,AIR,{seed:51})},
 function(){ribbon(function(t){return [CX+2+t*48,MY+23-t*7-Math.sin(t*3.1)*7]},2.2,AIR,{seed:51,from:.2});lines([[34,88,30,0]],AIR)},
 null,
 // Garra que gira y baja.
 function(){ribbon(arc(CX,MY+4,30,28,60,-120),1.5,AIR,{seed:60})},
 function(){ribbon(arc(CX,MY+4,33,31,-150,100),2.8,AIR,{seed:61});ribbon(arc(CX,MY+4,24,22,0,170),1.2,AIR,{seed:62})},
 function(){ribbon(arc(CX,MY+4,34,32,-30,220),3,AIR,{seed:63});ribbon(arc(CX,MY+4,25,23,110,280),1.2,AIR,{seed:64})},
 function(){ribbon(arc(CX+2,MY+4,48,44,-130,12),4.6,AIR,{seed:65})},
 function(){ribbon(arc(CX+2,MY+5,50,46,-60,48),3.4,AIR,{seed:65,from:.2})},
 function(){ribbon(arc(CX+2,MY+6,51,48,0,66),1.5,AIR,{seed:65,from:.3})});
var BACK,FRONT;
AF.forEach(function(f,i){BACK=new Buf();FRONT=new Buf();LIMIT=(i<9||i>13&&i<20||i==26)?FY:999;if(f)f();for(var l=0;l<spr.layerCount;l++)spr.layer(l).cel(i).image.putImageData((spr.layer(l).name=='atras'?BACK:FRONT).d)});
