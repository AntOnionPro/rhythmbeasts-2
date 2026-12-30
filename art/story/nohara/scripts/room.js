// La casa de Kim por dentro, con los pies en y=216. La puerta corrediza va aparte.
var FL=204;
draw('cuarto',function(b){var P=pal('8a6248 b48a5c d4b078 ecd29c f8e8c0'),x,y,i;
 for(y=0;y<FL;y++)for(x=0;x<W;x++)b.set(x,y,ton(P,.62+(noise(x/3,y/3,3)-.5)*.16-Math.abs(x-150)/900-(y<40?.2:0),x,y,.4));
 // Suelo de tatami en perspectiva
 var T=pal('6a7a48 8c9a58 aab46c c6cc84');for(y=FL;y<H;y++)for(x=0;x<W;x++){var d=(y-FL)/(H-FL),X=240+(x-240)/(1+d*.55);b.set(x,y,ton(T,.62-d*.28+((Math.floor(X/2)%2)?.05:-.05)+(noise(x/9,y,4)-.5)*.2,x,y,.3));if(Math.abs((X%96)-1)<1.4)b.set(x,y,hex('3c4a3c'))}
 beam(b,0,FL-5,W,6,5,-.1);beam(b,0,26,W,9,6);beam(b,0,0,W,8,7,-.2);
 for(y=8;y<26;y++)for(x=0;x<W;x++)b.set(x,y,ton(P,.3+(noise(x/3,y/3,8)-.5)*.2,x,y,.4));
 [0,112,244,330,470].forEach(function(px,k){post(b,px,8,10,FL-10,20+k)});
 // Ventana redonda: el amanecer con cerezos
 var S=pal('6c78b8 9c90c8 d8a4c0 f8c0a8 fce0b0');for(y=-44;y<=44;y++)for(x=-44;x<=44;x++){var r=Math.hypot(x,y);if(r>44)continue;var X=180+x,Y=98+y;if(r>38){b.set(X,Y,ton(WOOD,.6-x/120-y/100+(r>42?-.4:0),X,Y,.3));continue}b.set(X,Y,ton(S,(y+44)/88+(noise(X/9,Y/3,9)-.5)*.12,X,Y,.6));if(y>14+noise(X/7,1,10)*12)b.set(X,Y,hex(y>26?'4c6c80':'7088a4'))}
 var L=[];for(i=0;i<16;i++)L.push([196+hash(i,1,11)*26-6,74+hash(i,2,11)*22,4+hash(i,3,11)*5,i%4]);
 var Q=new Buf();bloom(Q,L,PINK.slice(1,6),12,5,null);for(y=0;y<H;y++)for(x=0;x<W;x++)if(Q.has(x,y)&&Math.hypot(x-180,y-98)<38){i=(y*W+x)*4;b.set(x,y,[Q.d[i],Q.d[i+1],Q.d[i+2]])}
 [-13,13].forEach(function(k){for(y=-36;y<=36;y++)for(i=0;i<2;i++){if(Math.hypot(k,y)<38){b.set(180+k+i,98+y,WOOD[1+i]);b.set(180+y,98+k+i,WOOD[2-i])}}});
 // Pergamino con una hoja de bambú
 b.rect(70,48,28,74,hex('f4e8cc'));b.rect(68,46,32,3,WOOD[1]);b.rect(68,121,32,3,WOOD[1]);b.rect(72,52,24,66,hex('fff8e4'));b.line(84,60,82,112,2,hex('3c5048'));for(i=0;i<6;i++)leaf(b,83,64+i*7,i%2?.6:2.5,10,hex(i%3?'3c5048':'687c6c'),2.6);b.rect(88,108,5,5,hex('c44048'));
 // Repisa con teteras y macetas
 beam(b,262,96,60,5,31);b.rect(266,101,3,7,WOOD[1]);b.rect(315,101,3,7,WOOD[1]);
 function pot(cx,cy,r,c){for(var y=-r;y<=r;y++)for(var x=-r;x<=r;x++)if(x*x+y*y*1.3<r*r)b.set(cx+x,cy+y,c[x+y<-r*.4?2:x>r*.4?0:1])}
 pot(277,89,8,pal('2c5470 4c84a4 8cbcd0'));b.rect(275,80,4,3,hex('2c5470'));b.line(284,88,289,84,2,hex('4c84a4'));pot(299,91,5,pal('8c3c34 c0604c e49878'));pot(311,91,5,pal('8c3c34 c0604c e49878'));
 // Cesto con cañas
 for(i=0;i<5;i++){x=28+i*6;for(y=112+i%3*12;y<184;y++)for(var k=0;k<4;k++)b.set(x+k+Math.round((y-150)*(i-2)*-.05),y,LEAF[(y+i*7)%17<1?1:clamp(5-k,2,5)]);spray(b,x+2-(i-2)*-1.8,114+i%3*12,i+50,3)}
 for(y=164;y<212;y++){var w=22-(y-164)*.1;for(x=-w;x<=w;x++){k=((x+60>>2)+(y>>2))%2;b.set(42+x,y,ton(pal('6a4428 9c6c3c c89850 e8c478'),.6-x/60+(k?.12:-.14),x,y,.2))}}
 // Futón y cojín
 for(y=0;y<17;y++)for(x=0;x<104;x++){if((y<2||y>14)&&(x<3||x>100))continue;b.set(116+x-y*.4,209+y,ton(pal('5c4c84 7c6cac a498cc ccc4e4'),.75-y/22+(noise(x/7,y/3,33)-.5)*.35-(x>76?-.25:0),x,y,.3))}
 // Mesita con taza
 beam(b,262,188,50,6,34);b.rect(267,194,5,20,WOOD[1]);b.rect(302,194,5,20,WOOD[1]);pot(284,183,4,pal('c8c4d4 e8e4ec ffffff'));for(i=0;i<3;i++)b.set(283+i,177-i*3,hex('f8f0e0'));
 // Hueco de la puerta: la luz de afuera
 for(y=60;y<FL;y++)for(x=350;x<450;x++)b.set(x,y,ton(pal('8cc070 b8dc88 fce8c8 fff4e0 fffdf6'),y>176?.12-(y-176)/300+noise(x/4,y/2,35)*.3:.95-(y-60)/240+(noise(x/14,y/9,36)-.5)*.2,x,y,.5));
 Q=new Buf();L=[];for(i=0;i<20;i++)L.push([356+hash(i,1,37)*88,70+hash(i,2,37)*30,6+hash(i,3,37)*7,i%5]);bloom(Q,L,PINK.slice(3,7),38,6,null);for(y=60;y<FL;y++)for(x=350;x<450;x++)if(Q.has(x,y)){i=(y*W+x)*4;b.set(x,y,[Q.d[i],Q.d[i+1],Q.d[i+2]])}
 beam(b,340,52,120,8,39);post(b,340,60,10,FL-58,40);post(b,450,60,10,FL-58,41)
 // La misma cortina azul que se ve desde afuera
 var C=pal('1c3c68 2c5890 4078b4');for(y=0;y<25;y++)for(x=0;x<100;x++){var u=x%25;if(u>22&&y>4)continue;b.set(350+x,60+y,Math.hypot(u-11,y-14)<4.6?hex('f4ecdc'):ton(C,y<3?.1:.75-u/40+(noise(u/4,y/9,60)-.5)*.3,x,y,.2))}});
