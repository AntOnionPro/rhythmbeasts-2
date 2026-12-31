// Pétalos, cintas y bambú alrededor del cuerpo en los combos, la voltereta y los golpes en el aire del
// Panda; los aros de sus combos y lo que deja al correr. Sirve para el pixel art (breeze.js) y para el
// estilo plano: aquí solo se dice qué va en cada cuadro.
function orbit(cx,cy,rx,ry,a0,a1,ring){return function(t){var a=(a0+(a1-a0)*t)*Math.PI/180;return [cx+Math.cos(a)*rx,cy+Math.sin(a)*ry,ring&&Math.sin(a)<0]}}
// Lo mismo, pero siempre detrás de él.
function behind(p){return function(t){var q=p(t);return [q[0],q[1],true]}}
// Pétalos sueltos en una elipse. "far" los aleja del centro y "late" quita los que ya se fueron.
function shower(cx,cy,rx,ry,n,s,late,back){for(var i=0;i<n;i++){if(hash(i,4,s)<(late||0))continue;var a=hash(i,1,s)*TAU,d=Math.sqrt(hash(i,2,s));flake(cx+Math.cos(a)*rx*d,cy+Math.sin(a)*ry*d,1.1+hash(i,3,s)*1.7,hash(i,5,s)*360,i,back)}}
// Pétalos que salen de un punto hacia un lado, "q" de 0 a 1.
function burst_(cx,cy,r,a0,a1,n,s,q){for(var i=0;i<n;i++){if(hash(i,4,s)<q*.55)continue;var a=(a0+(a1-a0)*hash(i,1,s))*Math.PI/180,d=r*(.25+.75*hash(i,2,s))*(.35+.65*q);flake(cx+Math.cos(a)*d,cy+Math.sin(a)*d+q*q*7,1.2+hash(i,3,s)*1.6,hash(i,5,s)*360+q*200,i)}}
// Dos cintas que suben dando vueltas a su alrededor.
function helix(y0,y1,r,turn,w,fade){[['pink',0],['cane',120],['deep',240]].forEach(function(o){ribbon(function(t){var a=(turn+o[1]+t*430)*Math.PI/180,R=r*(1.1-.35*t);return [31+Math.cos(a)*R,y0+(y1-y0)*t+Math.sin(a)*R*.22,Math.sin(a)<0]},function(t){return w*Math.sin(Math.PI*Math.min(1,t*.95+.06))},o[0],fade,420)})}
// Vuelta del bastón: una cinta por cada punta.
function wheel(cx,cy,r,a,len,w,fade){[0,180].forEach(function(o,i){ribbon(orbit(cx,cy,r,r,a+o-len,a+o-4),growing(w),i?'pink':'cane',fade);ribbon(orbit(cx,cy,r*.72,r*.72,a+o-len*.8,a+o-8),growing(w*.4),i?'deep':'pink',fade)})}
var AROUND=[
 // Catapulta: la cinta sigue a la punta del bambú, de abajo del rival hasta su espalda.
 function(){shower(56,58,20,5,6,1)},
 function(){ribbon(function(t){return [22+t*74,63-Math.sin(t*3)*3]},growing(4),'cane');shower(80,57,20,8,9,2)},
 function(){ribbon(orbit(27,52,66,60,14,-40),growing(11),'pink');ribbon(orbit(27,52,52,47,10,-36),growing(4),'cane');burst_(84,26,34,-150,40,16,3,.35)},
 function(){ribbon(orbit(27,46,60,76,-26,-88),growing(10),'pink');ribbon(orbit(27,46,48,62,-22,-84),growing(4),'cane');burst_(66,-6,40,-170,60,17,4,.55)},
 function(){ribbon(orbit(20,40,56,66,-72,-146),growing(9),'pink');ribbon(orbit(20,40,45,54,-70,-142),growing(3.5),'deep');shower(10,-14,46,24,17,5,.15)},
 function(){ribbon(orbit(14,34,52,54,-128,-192),growing(7),'pink',.25);burst_(-36,46,34,-190,20,16,6,.4)},
 function(){shower(-16,30,44,32,13,7,.3)},
 // Pértiga: el bastón se queda clavado mientras él pasa por encima.
 function(){shower(12,60,18,4,5,8)},
 function(){burst_(66,62,22,-170,-10,10,9,.4)},
 function(){pole([60.5,41,-97,66],true);ribbon(function(t){return [8+t*20,66-t*20-Math.sin(t*3)*3,true]},growing(5),'pink');burst_(64,72,24,-170,-10,10,10,.7)},
 function(){pole([48,52,-90,66],true);ribbon(behind(orbit(48,56,46,46,-178,-122)),growing(7),'pink');shower(20,56,26,20,9,11,.1)},
 function(){pole([33,57,-79,66],true);ribbon(behind(orbit(46,62,58,57,-176,-96)),growing(9),'pink');ribbon(behind(orbit(46,62,47,47,-168,-100)),growing(3),'cane');shower(14,40,28,34,11,12,.2)},
 function(){ribbon(function(t){return [-36+t*112,20+t*20-Math.sin(t*3.1)*17,true]},growing(14),'pink');ribbon(function(t){return [-26+t*98,50-t*2+Math.sin(t*3.1)*5,true]},growing(6),'cane');ribbon(orbit(74,42,9,20,-100,100),lens(5),'pink');burst_(80,42,34,-80,80,18,13,.35)},
 function(){ribbon(function(t){return [-14+t*88,22+t*20-Math.sin(t*3.1)*16,true]},growing(8),'pink',.25);ribbon(orbit(78,42,13,28,-100,100),lens(3),'pink',.2);burst_(82,42,46,-80,80,20,13,.75)},
 function(){burst_(30,63,46,-175,-5,16,14,.5);shower(56,30,40,26,8,15,.4)},
 function(){shower(30,50,48,14,8,16,.35)},
 // Flor de cerezo: se abre detrás de él mientras las cintas suben.
 function(){[0,1,2,3,4,5,6,7,8,9].forEach(function(i){var a=i*36*Math.PI/180;flake(31+Math.cos(a)*44,46+Math.sin(a)*20,2,i*70,i,i>5)});ribbon(orbit(31,61,40,6,150,-130,true),lens(2.4),'pink')},
 function(){blossom(31,38,26,-60,.35,0);ribbon(orbit(31,60,44,8,-20,250,true),growing(4.5),'pink');ribbon(orbit(31,60,34,6,160,430,true),growing(3.5),'cane');shower(31,50,46,18,10,18)},
 function(){blossom(31,34,42,-36,.7,0);helix(63,30,42,0,5.5);shower(31,40,50,28,12,19)},
 function(){blossom(31,30,58,-14,1,0);helix(64,8,44,110,7);shower(31,26,62,42,20,20)},
 function(){blossom(31,29,63,2,1,0);helix(64,-14,44,230,7);shower(31,16,66,50,22,21)},
 function(){blossom(31,24,65,18,1,.14);helix(58,-34,41,350,6.5);shower(31,4,66,54,24,22,.05)},
 function(){blossom(31,13,66,37,1,.4);helix(40,-46,37,470,5.5,.1);shower(31,-4,66,56,24,23,.1)},
 function(){blossom(31,4,67,54,1,.68);helix(14,-54,32,590,4,.3);shower(31,0,66,58,24,24,.15)},
 function(){shower(31,10,66,58,24,25,.2)},
 function(){shower(31,30,66,44,17,26,.35)}];
// Voltereta: una cinta sale de cada punta del bastón.
[45,117,189,261,333].forEach(function(a,i){AROUND.push(function(){[0,180].forEach(function(o){ribbon(behind(orbit(32,38,31,31,a+o-92,a+o-8)),growing(4.5),o?'pink':'cane')});shower(20,42,32,26,4,30+i)})});
AROUND.push(
 // Hélice.
 function(){shower(58,34,20,20,4,36)},
 function(){wheel(62,37,31,-18,150,11);burst_(62,37,42,-180,180,9,37,.5)},
 function(){wheel(62,37,32,74,165,12);burst_(62,37,48,-180,180,12,38,.6)},
 function(){wheel(62,37,32,166,150,9,.15);burst_(62,37,54,-180,180,12,39,.8)},
 function(){shower(66,42,34,30,8,40,.4)},
 // Bambuzazo: media luna de pétalos de la espalda al piso.
 function(){shower(4,2,26,14,5,41)},
 function(){ribbon(orbit(20,34,50,46,-98,-152),growing(4),'pink',0);shower(-8,2,28,18,8,42)},
 function(){ribbon(orbit(28,38,64,62,-172,14),growing(15),'pink');ribbon(orbit(28,38,48,46,-150,10),growing(5),'cane');burst_(88,54,34,-150,30,14,43,.3)},
 function(){ribbon(orbit(28,40,66,60,-84,30),growing(9),'pink',.15);ribbon(orbit(28,40,54,49,-50,26),growing(3),'deep',.1);burst_(84,64,44,-170,10,18,44,.6)},
 function(){shower(74,40,38,36,14,45,.35)});
// Aros: cinta de canto con pétalos que se sueltan. Tres tamaños por 7 cuadros de 96x128.
function ringFrame(row,f){var z=[.5,.75,1][row],t=(f+1)/7,g=1-Math.pow(1-t,2.6),ry=54*z*(.35+.65*g),rx=ry*.36,cx=40+t*10*z,i;
 if(f<6){ribbon(orbit(cx,64,rx,ry,-90,270),function(u){return Math.max(1,(f<3?6:9-f*1.5)*z*(.55+.45*Math.sin(u*TAU*2.5+row)))},'pink',f>3?(f-3)*.28:0,460);if(f<5)ribbon(orbit(cx-3*z,64,rx*.74,ry*.78,60,400),growing(3*z),'cane',f>2?(f-2)*.25:0,300)}
 for(i=0;i<15;i++){if(hash(i,row,9)<(t-.55)*1.6)continue;var a=(i+hash(i,row,2)*.8)/15*TAU,d=1.04+hash(i,row,3)*.34*g;flake(cx+Math.cos(a)*rx*d*1.25+2,64+Math.sin(a)*ry*d+t*t*6,(1.3+hash(i,row,4)*1.7)*(.7+.3*z),hash(i,row,5)*360+f*40,i)}}
// Al correr: pétalos que revolotean y una cinta delgada. 8 cuadros de 64x64 que se repiten.
function runFrame(k){var p=k/8*TAU;
 [[20,.0,'pink'],[38,2.4,'cane']].forEach(function(l){ribbon(function(t){return [6+t*54,l[0]+Math.sin(t*5-p+l[1])*4*(1.15-t)+t*3]},function(t){return 2.2*Math.sin(Math.PI*Math.pow(t,.7))},l[2])});
 for(var i=0;i<9;i++){var q=(k/8+hash(i,1,12))%1;if(q<.9)flake(61-q*(40+hash(i,2,12)*18),10+hash(i,3,12)*46+Math.sin(q*TAU+i)*4+q*3,(1.2+hash(i,4,12)*1.4)*(1-q*.35),q*360+i*50,i)}}
