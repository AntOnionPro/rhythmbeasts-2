// Viento del Águila, en acuarela: remolino, ráfaga, estrellas del aturdido y sombra de la caza.
DX=0;DY=0;K=1;
var TAU=Math.PI*2;
function put(f,fn){var b=new Buf();fn(b);spr.layer(0).cel(f).image.putImageData(b.d)}
// Vueltas de cinta alrededor de un eje; las de atrás van más finas.
function twist(b,cx,bottom,tall,r0,r1,n,p){var C=[TEAL,BLUE,VIOL,BLUE,TEAL,VIOL,BLUE,ROSE];for(var i=0;i<n;i++){var u=i/(n-1),y0=bottom-4-u*tall,R=r0+(r1-r0)*u;for(var a=0;a<290;a+=1.5){var q=a/290,g=a*Math.PI/180+i*.9+p*TAU,x=cx+Math.cos(g)*R,s=Math.sin(g),y=y0+s*R*.24,w=Math.round((s>0?4.6:2.4)*Math.sin(Math.PI*q));for(var k=0;k<w;k++)b.set(Math.round(x),Math.round(y)+k,C[i%8][k==0?4:k==1?3:2])}}}
// 0-3: aviso en el piso. 4-11: remolino completo.
function whirl(b,i){if(i<4){twist(b,32,78,9,20,24,3,i/4)}else{var p=(i-4)/8;twist(b,32,78,64,14,27,8,p)}
 for(var k=0;k<(i<4?6:14);k++){var t=(hash(k,1,5)+(i<4?i/4:(i-4)/8))%1,T=i<4?16:72,g=k*2.4+t*TAU,X=Math.round(32+Math.cos(g)*(16+t*13)),Y=Math.round(76-t*T);b.rect(X,Y,k%3?1:2,k%3?1:2,[TEAL,BLUE,VIOL,ROSE][k%4][2])}}
// La ráfaga va hacia la derecha: cintas que terminan en rizo.
function gust(b,i){var p=i/6*TAU;[[9,6,44,2,TEAL],[16,1,50,3,BLUE],[24,8,54,4,VIOL],[31,3,48,3,BLUE],[37,14,42,2,TEAL]].forEach(function(q,n){var tip=q[2]+Math.sin(p+n)*2;for(var x=q[1];x<=tip;x+=.5){var u=(x-q[1])/(tip-q[1]),y=q[0]+Math.sin(x/8-p+n*1.7)*1.8*(1-u*.5),w=Math.max(1,Math.round((q[3]+1.4)*Math.sin(Math.PI*Math.min(.62,u*.7))));for(var k=0;k<w;k++)b.set(Math.round(x),Math.round(y)+k,q[4][k==0?4:k==1?3:2])}
  if(q[3]>2){var s=n%2?1:-1,r=q[3]+1,yt=q[0]+Math.sin(tip/8-p+n*1.7)*.9;for(k=0;k<24;k++){var g=k/24*4.8,R=r*(1-k/32);b.set(Math.round(tip+Math.sin(g)*R),Math.round(yt+s*(r-Math.cos(g)*R)),q[4][k<12?4:3])}}});
 for(var k=0;k<9;k++){var t=(hash(k,1,6)+i/6)%1;b.rect(Math.round(4+t*54),Math.round(4+(k*13)%36),k%2?2:1,1,[ROSE,TEAL,VIOL][k%3][2])}}
// Estrellas y una vuelta de viento sobre la cabeza.
function dizzy(b,i){var p=i/6;for(var a=0;a<360;a+=2){var g=a*Math.PI/180;if(Math.sin(a/18+p*TAU)>-.2)b.set(Math.round(24+Math.cos(g)*20),Math.round(9+Math.sin(g)*4.5),(Math.sin(g)>0?BLUE:TEAL)[3])}
 for(var k=0;k<3;k++){g=(k/3+p/3)*TAU;var x=Math.round(24+Math.cos(g)*20),y=Math.round(9+Math.sin(g)*4.5),C={a:GOLD[4],b:GOLD[2],c:GOLD[0]};px(b,x-3,y-3,['...c...','..cac..','ccaaacc','.caabc.','..cbc..','.cbcbc.','..c.c..'],C)}}
// Sombra: 0 mientras busca, 1 y 2 cuando ya eligió dónde caer.
function shadow(b,i){for(var y=0;y<16;y++)for(var x=0;x<64;x++){var u=(x-31.5)/(i?26:21),v=(y-8)/(i?6:4.6),d=u*u+v*v,wing=Math.abs(v)<.5-Math.abs(x-31.5)/70&&Math.abs(x-31.5)<30;if(d<1||wing)b.set(x,y,i&&d>.72&&d<1?(i==1?ROSE[1]:ROSE[3]):GREY[0])}}
