// La casa del consejo de noche. La gente pisa en y=186, encima del cuadro de diálogo.
var FL=160;
draw('sala',function(b){var x,y,i,CR=pal('6c4c40 94705c bc9878 dcc09c f0dcbc'),NT=pal('101838 182450 24386c 38548c 5878ac'),GO=pal('6c3818 a86424 dc9c34 fcd058 fff4a8'),RD=pal('5c1828 983040 cc4c50 f08478');
 for(y=0;y<FL;y++)for(x=0;x<W;x++)b.set(x,y,ton(CR,.6+(noise(x/3,y/3,3)-.5)*.16,x,y,.4));
 // Zócalo y duela en perspectiva
 for(y=124;y<FL;y++)for(x=0;x<W;x++)b.set(x,y,ton(WOOD,.5-(x%26<1?.4:0)+(noise(x/2.5,y/14,4+x/26|0)-.5)*.36,x,y,.3));beam(b,0,121,W,5,5);
 for(y=FL;y<H;y++){var d=(y-FL)/(H-FL),z=1/(1-d*.62);for(x=0;x<W;x++){var X=240+(x-240)/z,L=Math.floor(Math.log(1+d*2.2)*7),E_=Math.abs(Math.log(1+d*2.2)*7-L);b.set(x,y,ton(WOOD,.62-d*.12-(E_<.07?.38:0)+(noise(X/16,L*3.1,7)-.5)*.34-((Math.floor(X+L*53)%120)==0?.35:0),x,y,.3))}}
 beam(b,0,FL-4,W,5,6,-.1);beam(b,0,0,W,12,7,-.1);beam(b,0,26,W,6,8);[0,134,338,470].forEach(function(p,k){post(b,p,12,10,FL-14,20+k)});
 // Ventana redonda: luna, río, la otra orilla y el faro
 for(y=-50;y<=50;y++)for(x=-50;x<=50;x++){var r=Math.hypot(x,y),X=241+x,Y=78+y;if(r>50)continue;if(r>44){b.set(X,Y,ton(WOOD,.62-x/140-y/120-(r>48.6?.4:0),X,Y,.3));continue}
  var c=ton(NT,.12+(y+44)/110+(noise(X/9,Y/4,9)-.5)*.1,X,Y,.6);if(y<8&&hash(X,Y,10)>.985)c=hex(hash(X,Y,11)>.5?'fff4dc':'8ca4d4');if(Math.hypot(x+20,y+22)<8)c=hex(Math.hypot(x+17,y+24)<6?'fff8e0':'dcd8d0');
  if(y>13)c=ton(NT,.3+noise(X/7,Y/1.2,12)*.5-(y-13)/120+(Math.abs(x+20)<5&&noise(X/3,Y,13)>.45?.5:0),X,Y,.4);else if(y>13-4-noise(X/6,1,14)*6)c=hex('0c1230');if(y>31+noise(X/3,2,15)*9)c=hex('0a1022');b.set(X,Y,c)}
 b.rect(262,71,5,18,hex('28345c'));b.rect(263,69,3,3,hex('4c5c8c'));b.rect(261,89,7,2,hex('0c1230'));
 [-15,15].forEach(function(k){for(i=-43;i<=43;i++){if(Math.hypot(k,i)<44&&k<0)b.rect(241+k,78+i,2,1,WOOD[1])}});
 // Estandarte con la pata y estantes de pergaminos
 b.rect(36,40,64,74,RD[1]);b.rect(39,43,58,68,RD[2]);b.rect(32,37,72,4,WOOD[1]);for(i=0;i<8;i++)b.rect(36+i*8,114,8,i%2?3:6,RD[1]);
 function dot(cx,cy,rx,ry){for(var v=-ry;v<=ry;v++)for(var u=-rx;u<=rx;u++)if(u*u/rx/rx+v*v/ry/ry<=1)b.set(cx+u|0,cy+v|0,GO[u+v<-rx*.4?3:2])}
 dot(68,88,13,10);dot(51,74,5,7);dot(62,65,5,7);dot(74,65,5,7);dot(85,74,5,7);
 for(var s=0;s<3;s++){y=52+s*24;for(i=0;i<9;i++){var h=6+hash(i,s,30)*4,q=364+i*11;for(var v=-5;v<=5;v++)for(var u=-5;u<=5;u++)if(u*u+v*v<26)b.set(q+u,y+13+v,u*u+v*v<4?hex('7c4a3c'):u*u+v*v>17?CR[1]:CR[u+v<0?4:3]);if(hash(i,s,31)>.6)b.rect(q-1,y+12,3,3,RD[2])}beam(b,354,y+19,112,5,40+s)}
 post(b,352,44,6,80,44);post(b,462,44,6,80,45);
 // Pila de platos y canasto de bollos, junto a Bo
 function plate(cx,cy,w){for(var k=0;k<3;k++)b.rect(cx-w+k,cy+k,2*w-2*k,1,hex(['f4f0f4','c4c0d4','8c88a8'][k]))}for(i=0;i<5;i++)plate(66,186-i*4,11);
 for(y=0;y<13;y++)for(x=-15;x<=15;x++)if(Math.abs(x)<15-y*.35)b.set(38+x,178+y,ton(pal('6a4428 9c6c3c c89850 e8c478'),.6-x/50+(((x+30>>2)+(y>>2))%2?.12:-.14),x+38,y,.2));[[30,175],[38,173],[46,175],[34,169],[42,169]].forEach(function(q){for(var v=-5;v<=5;v++)for(var u=-6;u<=6;u++)if(u*u/36+v*v/22<1)b.set(q[0]+u,q[1]+v,hex(u*u/36+v*v/22>.72?'a87c5c':u+v<0?'fff8e8':'f0d8b0'))});
 // Luz de noche: cálida junto a los faroles y la vela, azul lejos
 function lamp(X,Y){b.rect(X,12,1,Y-24,INK);for(var j=-13;j<=13;j++)for(var i=-10;i<=10;i++)if(i*i/110+j*j/180<1)LIT.push([X+i,Y+j,j%4==0?hex('e08838'):ton(pal('ecc070 fce098 fff4d0 fffdf0'),.9-Math.hypot(i,j)/20,X+i,Y+j,.3)]);LIT.push([X-5,Y-14,0,11],[X-5,Y+13,0,11])}
 var LIT=[],SRC=[[118,56,120],[362,56,1],[241,166,95],[52,170,62]];SRC[1][2]=120;lamp(118,56);lamp(362,56);
 for(y=0;y<H;y++)for(x=0;x<W;x++){if(Math.hypot(x-241,y-78)<44)continue;var l=.2;SRC.forEach(function(q){l+=Math.pow(Math.max(0,1-Math.hypot(x-q[0],(y-q[1])*1.05)/q[2]/1.35),1.25)*.95});var lv=clamp(Math.floor(l*6+(bay(x,y)-.5)*.9),1,6)/6;i=(y*W+x)*4;var w=(lv-.17)/.83;b.set(x,y,[b.d[i]*(.36+.68*w),b.d[i+1]*(.34+.6*w),b.d[i+2]*(.58+.26*w)].map(function(v){return Math.min(255,Math.round(v))}))}
 LIT.forEach(function(q){if(q[2])b.set(q[0],q[1],q[2]);else b.rect(q[0],q[1],q[3],2,WOOD[1])})});
