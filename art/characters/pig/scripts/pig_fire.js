// Fuego grande de los combos y de los golpes en el aire del Cerdo. Lienzo de 176x144 con el centro
// del cuerpo en x=88 y el piso en y=120. "atras" va detrás del cuerpo y "frente" encima.
var FF=[
 // Puño cohete: el calor se junta en el puño, sale el disparo y se deshace la estela.
 function(){flame(arc(4,46,17,15,120,330),tail(1.6),warm(.1,.75));sparks(4,42,20,20,9,1)},
 function(){flame(arc(-3,41,19,18,-60,200),tail(2.2),warm(.1,.95));flame(arc(-3,41,13,12,100,330),tail(1.5),warm(.1,.8));sparks(-3,36,24,24,14,2)},
 function(){flame(function(t){return [34+t*50,43-t*3+Math.sin(t*7)*2]},tail(5),warm(.15,1.35));flame(arc(75,40,5,18,80,-80),function(){return 2.1},function(t){return 1.15-Math.abs(t-.5)*.9});sparks(58,40,34,18,16,3)},
 function(){flame(function(t){return [30+t*56,43-t*3+Math.sin(t*8+1)*3.6]},tail(4),warm(.05,.78));flame(arc(80,40,7,24,75,-75),function(){return 1.3},function(t){return .8-Math.abs(t-.5)*.8});sparks(60,38,36,24,16,4,.25)},
 function(){sparks(62,36,34,22,12,5,.45)},
 function(){flame(arc(20,36,15,14,-200,60),tail(1.4),warm(.05,.7));sparks(20,34,20,16,10,6,.2)},
 function(){sparks(17,38,16,14,5,7,.5)},
 // Llamarada: el piso se enciende, sube una espiral y la columna se deshace desde abajo.
 function(){floorTongues([[8,5,11,-3],[20,4,8,0],[44,4,8,1],[57,5,11,3]],.95,1);sparks(33,50,30,10,8,11)},
 function(){floorTongues([[2,6,16,-4],[13,6,19,-2],[25,5,13,0],[41,5,13,1],[54,6,19,3],[65,6,16,5]],1.15,2);flame(arc(33,60,34,6,160,-190,true),function(){return 2},function(){return 1});sparks(33,42,34,20,14,12)},
 function(){column(64,0,24,0,1);floorTongues([[6,6,15,-6],[20,6,24,-3],[48,6,24,4],[62,6,15,7]],1.05,3,10);sparks(34,20,30,44,18,13)},
 function(){column(76,-46,27,120,1.08);sparks(34,4,32,50,24,14)},
 function(){column(76,-52,26,230,1);sparks(34,2,34,54,24,15,.1)},
 function(){column(66,-54,23,340,.86);sparks(34,-4,34,50,24,16,.2)},
 function(){column(40,-54,19,450,.7,.7);sparks(34,-14,32,44,22,17,.3)},
 function(){column(-4,-50,15,560,.62,0);sparks(34,-14,30,46,16,18,.45)},
 function(){flame(arc(33,60,30,4,170,10,true),function(){return 1.2},function(){return .5});sparks(33,30,30,30,9,19,.5)},
 // Meteoro: el fuego crece con cada vuelta y al caer abre dos olas.
 function(){sparks(32,54,26,8,6,21,.3)},
 function(){flame(function(t){return [30+Math.sin(t*5)*3,72-t*12]},function(t){return 5*(1-t*.5)},function(t){return .3+t*.35});sparks(32,64,14,18,12,22,.2)}
];
[[45,1.6,.55,0],[117,2.4,.75,0],[189,3.2,.95,8],[261,3.8,1.1,26],[333,4.2,1.2,46]].forEach(function(m,i){FF.push(function(){
 flame(arc(33,36,24,23,m[0]-235,m[0]-20),tail(m[1]),warm(.05,m[2]));flame(arc(33,36,21,20,m[0]-55,m[0]+130),tail(m[1]*.8),warm(.05,m[2]*.9));
 if(m[3]){halo(m[2]*.62,19);[[-13,.8],[0,1],[12,.75]].forEach(function(l,j){tongue(33+l[0],30,8,m[3]*l[1]+12,-m[3]*.22,m[2]*.85,i+j*2,true)})}
 sparks(33,30-m[3]*.4,28,26+m[3]*.5,8+i*4,23+i)})});
FF.push(function(){halo(.95,22);[[-15,.75],[-6,1],[5,.95],[15,.7]].forEach(function(l,j){tongue(32+l[0],26,9,70*l[1],-22,1.2,j*2+1,true)});
  flame(arc(35,38,27,26,-35,140),function(t){return 3.4*Math.sin(t*Math.PI)+.6},function(t){return .5+.85*Math.sin(t*Math.PI)});sparks(22,-2,30,40,26,28)},
 function(){wave(24,30,1.35,1);flame(arc(35,60,46,6,-180,180,true),function(){return 2.6},function(){return 1.3});sparks(35,34,52,26,26,29)},
 function(){wave(38,42,1.12,2);flame(arc(35,60,56,7,-180,180,true),function(){return 1.8},function(){return .85});sparks(35,22,56,34,30,30,.1)},
 function(){wave(47,24,.72,3);sparks(35,16,58,38,26,31,.3)},
 function(){sparks(35,14,56,38,16,32,.5)},
 // Patada con brasas.
 function(){flame(arc(44,54,13,11,60,280),tail(1.5),warm(.1,.8));sparks(44,50,16,12,6,33)},
 function(){flame(function(t){return [4+t*66,60-t*15-Math.sin(t*3.1)*7]},tail(6),warm(.1,1.3));flame(function(t){return [14+t*50,44-t*4-Math.sin(t*3)*5]},tail(3),warm(.05,.85));flame(arc(66,48,10,14,120,-70),function(t){return 2.6*Math.sin(t*3.1)+.6},function(){return 1.15});sparks(48,46,34,18,14,34)},
 function(){flame(function(t){return [18+t*50,59-t*11-Math.sin(t*3.1)*8]},tail(4),warm(.05,.9));flame(arc(64,49,12,16,110,-70),function(t){return 1.6*Math.sin(t*3.1)+.5},function(){return .8});sparks(50,44,34,22,15,35,.2)},
 function(){sparks(48,46,30,20,9,36,.45)},
 // Mazazo: los dos puños dejan una media luna de fuego.
 function(){sparks(20,2,22,12,7,37)},
 function(){flame(arc(26,34,40,40,-60,-118),tail(2.6),warm(.05,.85));sparks(14,-2,24,16,12,38)},
 function(){flame(arc(30,34,43,42,-168,2),tail(8.5),warm(.05,1.4));flame(arc(30,34,33,32,-140,-6),tail(3),warm(.05,.9));sparks(56,14,30,34,20,39)},
 function(){flame(arc(30,35,45,43,-96,34),tail(6),warm(.02,1));flame(function(t){return [60+t*7,20+t*46]},tail(3.4),warm(.05,.95));sparks(62,24,26,38,20,40,.15)},
 function(){flame(arc(30,36,47,44,-30,46),tail(2.2),warm(0,.55));sparks(62,30,26,36,12,41,.4)});
// "low" es cuánto ha subido él: el piso se queda abajo.
function floorTongues(L,v,k,low){low=low||0;L.forEach(function(l,i){tongue(l[0],61+low,l[1],l[2],l[3],v,k*2+i*1.7,i%2==1)});flame(function(t){return [L[0][0]+(L[L.length-1][0]-L[0][0])*t,61.5+low]},function(){return 2.4},function(t){return v*(.55+.3*Math.sin(t*3.1))})}
// Dos cintas que suben dando vueltas y un corazón de lenguas por dentro.
function column(y0,y1,r,turn,v,core){[0,180].forEach(function(o){flame(function(t){var a=(turn+o+t*560)*R,w=r*(1.12-.55*t);return [34+Math.cos(a)*w,y0+(y1-y0)*t+Math.sin(a)*w*.2,Math.sin(a)<0]},function(t){return 4.6*Math.sin(Math.PI*Math.min(1,t*1.05+.08))+.6},function(t){return v*(1.12-.62*t)},420)});
 if(core===0)return;core=core||1;
 // Por dentro cada lengua también se afina abajo: la columna cuelga en el aire mientras él sube.
 var h=y0-y1;[[-8,.8,7],[1,1,0],[9,.72,10]].forEach(function(l,i){var X=34+l[0],k=turn*R+i*2;flame(function(t){return [X+Math.sin(t*4.6+k)*4*t,y0-l[2]*.6-h*l[1]*.86*t,true]},function(t){return 8*core*Math.pow(1-t,.75)*Math.min(1,.12+t*5)+.4},function(t){return v*.98*(1-t*.72)*Math.min(1,.45+t*4)},110)})}
function halo(v,r){dot(BACK,33+FX,36+FY,r+8,v)}
// Olas que se abren a los lados: las lenguas de afuera son más bajas y se inclinan más.
function wave(d,h,v,k){[-1,1].forEach(function(s){for(var i=0;i<4;i++){var q=i/3,x=35+s*(d*.35+d*.95*q);tongue(x,61,7.5-q*1.5,h*(.55+.75*Math.sin((q*.75+.2)*Math.PI)),s*(6+q*9),v*(1-q*.12),k*3+i*2+s,i%2==0)}
  flame(function(t){return [35+s*(d*.2+d*1.2*t),61.5]},function(t){return 3.2*(1-t*.5)},function(t){return v*(.95-t*.35)})})}
FF.forEach(function(f,i){BACK=field();FRONT=field();SPARKS=[];LIMIT=(i<9||i==15||i==16||i>23&&i<28)?121:999;f();
 for(var l=0;l<spr.layerCount;l++){var is=spr.layer(l).name=='atras',b=cook(is?BACK:FRONT,i*5+3);
  // Chispas sueltas: las jóvenes son grandes y claras.
  if(!is)SPARKS.forEach(function(s){var a=s[2];if(a>1.25||s[1]>LIMIT-1)return;b.rect(s[0],s[1],a<.3?2:1,a<.45?2:1,HOT[a<.3?5:a<.6?4:a<.9?3:2])});
  spr.layer(l).cel(i).image.putImageData(b.d)}});
