// Puesto del mercado (0-96), farol de piedra (96-128), torii (128-224), cerca (224-272), carreta de bambú (272-320). Base en y=92.
draw('cosas',function(b){var x,y,i;
 post(b,6,34,4,58,141);post(b,86,34,4,58,142);beam(b,4,60,88,7,143,.1);for(y=67;y<92;y++)for(x=6;x<90;x++)b.set(x,y,ton(WOOD,.42+((x%12)<1?-.3:0)+(noise(x/2,y/8,144)-.5)*.3,x,y,.3));
 for(y=0;y<26;y++)for(x=0;x<96;x++){var hw=34+y*.55;if(Math.abs(x-48)>hw)continue;var s=Math.floor((x-48)/(hw/4)+20)%2,c=s?pal('b03848 d85860 f08888'):pal('d8c8c0 f4ece0 ffffff');var sc=y>20?Math.sin((x-48)/hw*12.6)*2.5:0;if(y>22+sc)continue;b.set(x,12+y,ton(c,.8-y/40,x,y,.3))}
 [[14,'e86848','f8a078'],[26,'78b848','b0e070'],[38,'f0b840','ffe088'],[56,'e88cb0','ffc8d8'],[70,'78b848','b0e070'],[80,'e86848','f8a078']].forEach(function(q,k){b.rect(q[0]-6,55,13,6,WOOD[1+k%2]);for(i=0;i<5;i++){var X=q[0]-5+i*2.4,Y=51+(i%2)*2;b.rect(X,Y,4,4,hex(q[1]));b.rect(X,Y,2,2,hex(q[2]))}});
 // Farol
 function st(x,y,w,h,k){for(var j=0;j<h;j++)for(var i=0;i<w;i++)b.set(x+i,y+j,ton(STONE,.72-i/w*.4+(noise((x+i)/2,(y+j)/2,145)-.5)*.3+(k||0),x+i,y+j,.3))}
 st(103,86,18,6);st(108,68,8,18);st(104,64,16,4);st(106,52,12,12,-.1);b.rect(109,54,6,8,hex('ffd878'));b.rect(110,55,4,4,hex('fff4b8'));st(102,47,20,5,.1);st(106,44,12,3);st(110,40,4,4);
 // Torii
 var R=pal('7c1c28 b03034 dc5044 f48464');function rd(x,y,w,h){for(var j=0;j<h;j++)for(var i=0;i<w;i++)b.set(x+i,y+j,ton(R,.8-(w>h?j/h:i/w)*.6,x+i,y+j,.25))}
 rd(142,18,8,74);rd(202,18,8,74);b.rect(141,84,10,8,INK);b.rect(201,84,10,8,INK);rd(134,28,84,6);for(x=130;x<222;x++){var u=Math.round(Math.pow(Math.abs(x-176)/46,3)*5);for(i=0;i<9;i++)b.set(x,12-u+i,i<3?ton(pal('1c1828 34304a 5c5878'),.8-i*.3,x,i,.2):ton(R,.95-(i-3)*.12,x,i,.2))}rd(172,18,8,12);
 // Cerca de bambú
 for(i=0;i<8;i++)for(y=68+(i%2)*2;y<92;y++)for(x=0;x<4;x++)b.set(225+i*6+x,y,ton(LEAF,(y+i*3)%11<1?.1:.92-x*.2,x,y,.2));[73,83].forEach(function(q){for(x=224;x<272;x++)for(y=0;y<3;y++)b.set(x,q+y,ton(WOOD,.75-y*.2,x,y,.2))});
 // Carreta con cañas
 for(i=0;i<7;i++)for(x=276;x<318;x++)for(y=0;y<3;y++)b.set(x,58+i*3-Math.abs(i-3)+y,ton(LEAF,(x+i*5)%13<1?.1:.95-y*.22,x,y,.2));beam(b,274,78,44,5,146);for(y=-8;y<=8;y++)for(x=-8;x<=8;x++){var d=Math.hypot(x,y);if(d<8.2&&(d>5.6||Math.abs(x)<1||Math.abs(y)<1||d<2))b.set(296+x,84+y,ton(WOOD,.6-x/20,x+8,y+8,.2))}
 outline(b,INK)});
