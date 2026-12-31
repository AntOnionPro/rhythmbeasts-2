// Lo que rodea al Águila en sus combos, en el rizo al correr y en los golpes en el aire (los 41 cuadros de
// eagle_moves.js), los aros de sus combos y lo que deja al correr.
// Cintas que giran alrededor de un eje acostado, de la cola al pico, y se cierran en la punta. Por la cara
// pasan siempre detrás.
function auger(turn,x0,x1,r,w,fade,back){[[TEAL,BLUE],[VIOL,ROSE],[BLUE,TEAL]].forEach(function(C,i){stroke(function(t){var a=(turn+i*120+t*400)*Math.PI/180,R=r*(1.08-.86*Math.pow(t,1.7));return [x0+(x1-x0)*t,34+Math.sin(a)*R,back||t>.64||Math.cos(a)<0]},lens(w),C,fade,i+3,420)})}
// Remolino: vueltas apiladas, angostas abajo y anchas arriba, de "low" a "high" (0 a 1 de su altura).
function storm(turn,low,high,w,fade){var C=[[TEAL,BLUE],[BLUE,VIOL],[VIOL,ROSE],[BLUE,TEAL],[TEAL,VIOL],[ROSE,VIOL],[BLUE,TEAL]];for(var i=0;i<7;i++){var u=i/6;if(u<low||u>high)continue;var r=20+u*31;var o=orbit(31+Math.sin(turn/57+i)*3,64-u*96,r,r*.2,turn+i*67,turn+i*67+285,true);stroke(i==3||i==4?behind(o):o,lens(w*(.75+u*.5)),C[i],fade,i+11,340)}}
function claws(x,y,l,a,w,fade){[-1,0,1].forEach(function(i){var c=Math.cos(a),s=Math.sin(a);stroke(function(t){var d=l*(t-.5),h=i*9.5,e=Math.sin(t*Math.PI)*5;return [x+c*d-s*(h+e),y+s*d+c*(h+e)]},lens(w*(i?1:1.25)),[[SNOW,TEAL,BLUE][i+1],[TEAL,BLUE,VIOL][i+1]],fade,i+31)})}
// Pincelada de un punto a otro, con "h" de curva. Hasta "back" (de 0 a 1) va detrás.
function slash(a,c,h,w,C,fade,s,back){var x=c[0]-a[0],y=c[1]-a[1],l=Math.hypot(x,y);stroke(function(t){var k=Math.sin(t*Math.PI)*h;return [a[0]+x*t+y/l*k,a[1]+y*t-x/l*k,t<(back||0)]},lens(w),C,fade,s,320)}
var AROUND=[
 // Tirabuzón.
 function(){stroke(orbit(20,40,42,26,60,205),growing(4),[TEAL,BLUE],0,1);mist(10,60,26,5,7,1)},
 function(){stroke(function(t){return [-34+t*46,66-t*18-Math.sin(t*3)*5,true]},growing(8),[TEAL,BLUE],0,2);stroke(function(t){return [-26+t*36,46-t*12,true]},growing(4),[VIOL],0,3);splash(2,63,30,-190,-60,11,2,.35)},
 function(){auger(20,-40,66,27,5.5);mist(-22,38,18,22,7,3)},
 function(){auger(110,-42,72,29,7);mist(-26,36,20,24,9,4)},
 function(){auger(200,-42,82,31,8.5);stroke(orbit(66,34,18,30,-88,88),lens(7),[SNOW,TEAL,BLUE],0,5);splash(80,34,34,-85,85,15,5,.35)},
 function(){auger(290,-38,84,33,7,.12);stroke(orbit(70,34,24,42,-86,86),lens(5),[TEAL,BLUE],.2,6);splash(82,34,46,-85,85,17,5,.7)},
 function(){auger(20,-30,70,40,5,.62,true);mist(50,30,46,36,14,7,.2);plumes([[-6,6,18,200],[64,-4,16,-40],[20,-14,15,100]],.15)},
 function(){plumes([[-6,6,18,200],[64,-4,16,-40],[20,-14,15,100]],.8);mist(30,40,50,24,7,8,.4)},
 // Rizo: la pincelada sigue a las garras por toda la vuelta.
 function(){stroke(orbit(31,58,42,10,200,20,true),lens(4),[TEAL,BLUE],0,9);mist(31,62,34,5,7,9)},
 function(){stroke(orbit(22,20,44,48,120,38),growing(9),[TEAL,BLUE],0,10);splash(48,62,28,-140,-20,11,10,.3)},
 function(){stroke(orbit(26,22,54,54,98,-42),growing(17),[VIOL,BLUE,TEAL],0,11);stroke(orbit(26,22,38,39,84,-36),growing(5),[ROSE,VIOL],0,12);splash(70,-6,40,-120,40,17,12,.35)},
 function(){stroke(orbit(26,20,54,54,40,-112),growing(14),[VIOL,BLUE,TEAL],.05,11);stroke(orbit(26,20,38,39,20,-104),growing(4),[ROSE,VIOL],0,12);splash(66,-16,48,-130,30,17,12,.65)},
 function(){stroke(orbit(27,20,53,53,-40,-184),growing(11),[BLUE,TEAL],.15,13);mist(60,-8,36,36,12,13,.2);plumes([[62,2,18,-60],[40,-30,15,30]],.1)},
 function(){stroke(orbit(28,20,51,51,-120,-248),growing(8),[BLUE,VIOL],.3,14);plumes([[62,2,18,-60],[40,-30,15,30],[-20,0,16,150]],.4)},
 function(){stroke(orbit(29,22,49,49,-205,-300),growing(5),[TEAL],.45,15);plumes([[62,2,18,-60],[40,-30,15,30],[-20,0,16,150]],.8)},
 function(){stroke(orbit(31,64,40,6,160,20,true),lens(3),[TEAL,BLUE],.2,16);plumes([[62,2,18,-60],[40,-30,15,30],[-20,0,16,150]],1.25);mist(31,62,38,4,6,16)},
 // Huracán.
 function(){stroke(orbit(31,62,46,8,190,-120,true),lens(3.5),[TEAL,VIOL],0,17);mist(31,58,44,9,9,17)},
 function(){storm(0,0,.2,5);mist(31,50,44,16,10,18)},
 function(){storm(70,0,.55,6.5);mist(31,34,48,30,12,19)},
 function(){storm(150,0,1,8);splash(66,26,46,-80,70,18,20,.35)},
 function(){storm(230,0,1,8.5);splash(68,24,58,-90,80,20,20,.7);plumes([[-14,10,18,220],[70,-10,16,-50]],.1)},
 function(){storm(310,0,1,8);mist(31,8,60,50,16,21);plumes([[-22,2,18,190],[74,2,16,-10],[14,-24,15,90]],.25)},
 function(){storm(390,.16,1,7,.1);mist(31,0,62,46,16,22,.1);plumes([[-18,-12,18,230],[76,-14,16,40],[36,-32,15,120]],.3)},
 function(){storm(480,.5,1,6,.4);mist(31,-10,62,40,16,23,.2);plumes([[-18,-12,18,230],[76,-14,16,40],[36,-32,15,120],[4,-22,13,10]],.55)},
 function(){plumes([[-18,-12,18,230],[76,-14,16,40],[36,-32,15,120],[4,-22,13,10]],1.1);mist(31,20,60,40,9,24,.3)},
 function(){plumes([[-18,-12,18,230],[76,-14,16,40],[36,-32,15,120],[4,-22,13,10]],1.8)}];
// Rizo de avión: la estela sale de la cola y se cierra en círculo.
[-48,-116,-186,-256,-318].forEach(function(a,i){AROUND.push(function(){var g=a+90;stroke(behind(orbit(31,26,37,37,g+185,g+84)),growing(8),[VIOL,BLUE,TEAL],0,40+i);stroke(behind(orbit(31,26,47,47,g+165,g+92)),growing(3),[TEAL],0,46+i);mist(31-Math.cos(g/57)*10,30,42,34,5,40+i);if(i>1)plumes([[2,20,15,160]],(i-2)*.4,true)})});
AROUND.push(
 // Tijera: una pincelada por ala, cruzadas.
 function(){mist(0,10,24,20,5,51)},
 function(){slash([-14,-22],[94,66],16,13,[VIOL,BLUE,TEAL],0,52,.62);slash([4,72],[96,-14],-14,11,[ROSE,VIOL],0,53);splash(74,28,36,-80,80,14,53,.35)},
 function(){slash([16,-10],[98,70],14,9,[BLUE,TEAL],.35,52,.52);slash([26,62],[100,-18],-12,8,[ROSE,VIOL],.35,53);splash(78,28,48,-80,80,15,53,.7)},
 function(){mist(74,32,30,34,9,54,.2);plumes([[70,8,16,-70]],.2)},
 function(){plumes([[70,8,16,-70]],.9)},
 // Picada: tres zarpazos hacia abajo.
 function(){mist(10,54,30,10,5,55)},
 function(){stroke(orbit(20,8,54,40,170,300),growing(5),[TEAL,BLUE],0,56);mist(40,-16,34,14,7,56)},
 function(){claws(66,42,88,1.12,10);splash(78,74,32,-170,-10,13,57,.3)},
 function(){claws(69,48,88,1.12,7.5,.4);splash(78,72,44,-175,-5,15,57,.65)},
 function(){mist(70,54,36,26,9,58,.3);plumes([[66,20,16,60]],.4)});
// Aros: un círculo de un solo trazo, abierto como los de tinta, que gira y se seca. Tres tamaños por 7
// cuadros de 96x128.
function ringFrame(row,f){var z=[.5,.75,1][row],t=(f+1)/7,g=1-Math.pow(1-t,2.6),ry=53*z*(.35+.65*g),rx=ry*.36,cx=40+t*10*z,a0=[-60,70,190][row]+f*13,C=[[TEAL,BLUE],[VIOL,BLUE,TEAL],[ROSE,VIOL,BLUE]][row];
 if(f<6){stroke(orbit(cx,64,rx,ry,a0,a0+322),function(u){return Math.max(1,(f<3?10:13-f*1.9)*z*(.35+.65*Math.pow(u,.7)))},C,f>2?(f-2)*.2:0,60+row,520);if(f<4)stroke(orbit(cx-4*z,64,rx*.72,ry*.74,a0+150,a0+330),lens(3.4*z),[C[0]],f*.12,64+row,300)}
 for(var i=0;i<14;i++){if(hash(i,row,9)<(t-.5)*1.7)continue;var a=(i+hash(i,row,2)*.9)/14*TAU,d=1.06+hash(i,row,3)*.36*g;blot(cx+Math.cos(a)*rx*d*1.25+2,64+Math.sin(a)*ry*d+t*t*7,(.7+hash(i,row,4)*2.3)*(.6+.4*z)*(1.15-t*.5),C[i%C.length])}}
// Al correr: dos plumas que se quedan atrás y pinceladas delgadas. 8 cuadros de 64x64 que se repiten.
function runFrame(k){var p=k/8*TAU;
 [[14,0,[TEAL,BLUE],3.2],[31,2.2,[BLUE,VIOL],4.2],[47,4.1,[TEAL],2.8]].forEach(function(l,i){var c=.5+.5*Math.sin(p+l[1]);stroke(function(t){return [4+(1-c)*10+t*(34+c*12),l[0]+Math.sin(t*4-p+l[1])*3*(1.2-t)]},lens(l[3]*(.45+.55*c)),l[2],.1,70+i)});
 for(var i=0;i<2;i++){var q=(k/8+i*.5)%1;if(q<.94)feather(56-q*46,16+i*25+Math.sin(q*TAU)*5+q*5,17-q*5,170+Math.sin(q*TAU+i)*36,[TEAL,ROSE][i])}
 for(i=0;i<5;i++){q=(k/8+hash(i,1,75))%1;blot(60-q*(36+hash(i,2,75)*18),8+hash(i,3,75)*48+q*4,(1-q)*2.4,PIG_[i])}}
