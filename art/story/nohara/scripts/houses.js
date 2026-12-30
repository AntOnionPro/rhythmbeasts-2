// Las casas de Nohara, vistas desde arriba y un poco de lado: fachada, pared derecha y techo de cuatro aguas.
// Primera fila con la base en y=156: la de Kim, el dojo y una casa. Segunda, en y=316: cuatro casas.
// Un punto a la profundidad Z se dibuja KX*Z a la derecha y KY*Z más arriba. OV es lo que sale el alero.
var KX=.36,KY=.64,OV=9;
var ROOF={a:TILE,v:pal('3a2450 543470 744c94 9870b4 bc98d0 dcc4e8'),g:pal('163c38 20584c 307864 509c7c 80c09c b8e0bc'),r:pal('4c1c28 742c34 a04440 c86850 e49470 f8c4a0'),o:pal('4c3018 70481c 9c6c28 c49440 e0bc68 f4dc9c'),n:pal('24283c 383e58 525a78 747e9c 9ca6c0 c8d0e0')};
// o: d puerta (de -.5 a .5), dw ancho, v ventanas, z ventana redonda, c cortina, ch chimenea, dojo
function house(b,x0,B,w,wall,roofh,P,o){var cx=x0+w/2,T=B-wall,E=pal('9c7450 c89c68 e4c48c f4dcac fdf0cc'),x,y,i;if(o.z)E=pal('8a6248 b48a5c d4b078 ecd29c f8e8c0');
 for(y=T;y<B;y++)for(x=x0+12;x<x0+w-12;x++)b.set(x,y,ton(E,.72-(y-T<9?.4-(y-T)*.03:0)+(noise(x/3,y/3,120+w)-.5)*.16,x,y,.35));
 beam(b,x0+10,B-6,w-20,6,121);var ps=[x0+10,x0+w-16];if(o.z)ps=[x0+10,x0+40,x0+85,x0+w-16];ps.forEach(function(q,k){post(b,q,T,6,wall,122+k)});
 var dw=o.dw||24,dh=37,dx=Math.round(cx+w*(o.d||0));b.rect(dx-dw/2-3,B-dh-4,dw+6,4,WOOD[2]);b.rect(dx-dw/2-3,B-dh-4,dw+6,1,WOOD[4]);
 for(y=B-dh;y<B;y++)for(x=dx-dw/2;x<dx+dw/2;x++){var u=x-dx+dw/2,v=y-B+dh;b.set(x,y,u<2||u>dw-3||v<2||Math.abs(u-dw/2)<1||v%9==0?WOOD[1]:v>dh-10?WOOD[3]:hex(v<11?'ffe6b4':'fff4d8'))}
 (o.v||[]).forEach(function(q){q=Math.round(cx+w*q);b.rect(q-9,B-33,18,15,WOOD[1]);b.rect(q-7,B-31,14,11,hex('ffd88c'));b.rect(q-7,B-31,14,3,hex('fff0b8'));for(i=-4;i<8;i+=4)b.rect(q+i-1,B-31,1,11,WOOD[2])});
 if(o.z){var zx=Math.round(cx+w*o.z),zy=B-27;for(y=-13;y<=13;y++)for(x=-13;x<=13;x++){var r=Math.hypot(x,y);if(r>13.3)continue;b.set(zx+x,zy+y,r>10.6?ton(WOOD,.62-x/40-y/34,zx+x,zy+y,.2):(Math.abs(Math.abs(x)-4)<1||Math.abs(Math.abs(y)-4)<1)?WOOD[2]:hex(y<-3?'fff0b8':'ffd88c'))}}
 if(o.c)for(y=0;y<11;y++)for(x=-dw/2-1;x<=dw/2;x++){if((x+dw/2+1)%9==8&&y>2)continue;var C=pal('1c3c68 2c5890 4078b4');var q=Math.hypot(((x+dw/2+1)%9)-4,y-6);b.set(dx+x,B-dh+y,q<2?hex('f4ecdc'):C[y<2?0:((x+dw/2+1)%9)<3?2:1])}
 var L=x0+12-OV,RR=x0+w-12+OV,D=o.D||60,mid=D/2,run=mid+OV,hip=o.hip||30;
 // Sombra del alero en la fachada
 for(y=T;y<T+16;y++)for(x=x0+12;x<x0+w-12;x++)if(b.has(x,y)&&(y<T+13||(x+y)%2)){i=(y*W+x)*4;b.set(x,y,[b.d[i]*.66,b.d[i+1]*.6,b.d[i+2]*.74])}
 // Pared derecha, en sombra
 for(i=0;i<=KX*D;i++){var Z=i/KX,g=Math.round(B-KY*Z);for(y=g-wall;y<g;y++){v=g-y;var X=x0+w-10+i,win=Math.abs(i-KX*D*.52)<4.5&&v>17&&v<32;b.set(X,y,i<3||i>KX*D-3?ton(WOOD,.3,X,y,.3):v<7?ton(WOOD,v>5?.42:.22,X,y,.3):win?(Math.abs(i-KX*D*.52)<3.4&&v>18&&v<31?hex(i%3?'e0a860':'523032'):WOOD[0]):ton(pal('5c4048 7c5a58 9c7868 b89478'),.72-(v>wall-14?.5:0)+(noise(i/3,y/3,119+w)-.5)*.2,X,y,.3))}}
 // Techo: por cada pixel se avanza hacia el fondo hasta tocar la superficie
 function up(X,Z){var a=(Z+OV)/run,c=(D+OV-Z)/run,e=(X-L)/hip,f=(RR-X)/hip,t=Math.min(a,c,e,f),m=Math.min(e,f),n=Math.min(a,c),co=Math.max(0,1-Math.max(m,n)*2.2);return {t:t,s:t==a?0:t==f?1:t==e?2:3,h:wall+roofh*Math.pow(clamp(t,0,1),1.22)+co*co*7,d:Math.abs(m-n)}}
 for(y=Math.floor(B-wall-roofh-KY*(D+OV)-12);y<B-wall+14;y++)for(x=L-6;x<RR+KX*(D+OV)+2;x++){var hit=null,edge=false;
  for(Z=-OV;Z<=D+OV;Z+=.5){X=x-KX*Z;if(X<L||X>RR)continue;var q=up(X,Z),py=B-q.h-KY*Z;if(py<=y){edge=py<y-1.6&&q.t<.05;if(!(q.t<.05&&py<y-5))hit=q;break}}
  if(!hit)continue;if(edge){b.set(x,y,ton(P,B-hit.h-KY*Z<y-3.4?.04:hit.s==1?.4:.86,x,y,.15));continue}
  var side=hit.s==1||hit.s==2,k=((side?Z:X-cx)+700)%7,row=(hit.t*run*1.25)%8,l=[.62,.27,.84,.44][hit.s]+(hit.t-.5)*.14-(k<1.2?.2:k<3?-.09:k>5?.08:0)-(row<1?.13:0)+(noise(x/8,y/8,124+w)-.5)*.13;
  if(hit.t<.97&&hit.d<.075)l=hit.d<.045?(hit.s==1?.72:.95):.12;
  b.set(x,y,ton(P,l,x,y,.22))}
 // Caballete, con las puntas levantadas
 var r0=L+hip+KX*mid-5,r1=RR-hip+KX*mid+5,R=Math.round(B-wall-roofh-KY*mid);
 for(y=-5;y<4;y++)for(x=Math.round(r0);x<=r1;x++){var s=Math.abs(x-(r0+r1)/2)/((r1-r0)/2);b.set(x,R+y-Math.round(Math.pow(s,6)*4),ton(P,y<-2?.96:y<2?.62:.1,x,y,.2))}
 if(o.dojo){b.rect(cx-24,B-wall+7,48,12,WOOD[0]);b.rect(cx-22,B-wall+9,44,8,WOOD[4]);[-14,-3,8].forEach(function(q){b.rect(cx+q,B-wall+11,5,4,PINK[2]);b.set(cx+q+2,B-wall+12,hex('fff0a8'))});
  [-w*.42,w*.42].forEach(function(q){for(y=0;y<13;y++)for(x=-5;x<=5;x++)if(x*x/25+(y-6)*(y-6)/42<1)b.set(Math.round(cx+q)+x,B-wall+16+y,hex(Math.abs(x)<2?'fff0a8':y%4==0?'d87838':'f8b850'))})}
 if(o.ch){X=Math.round(cx+w*o.ch+KX*mid*.6);var Y=R+10;for(y=-19;y<2;y++){for(i=0;i<8;i++)b.set(X+i,Y+y,ton(WOOD,.66-(y>-1?.3:0)+(((y+20)%5<1||(i+((y+20)/5|0)*4)%8<1)?-.22:0),X+i,y,.2));for(i=0;i<4;i++)b.set(X+8+i,Y+y-Math.round(i*.8),WOOD[y%5?1:0])}
  for(y=0;y<5;y++)for(i=-1;i<10;i++)b.set(X+i+Math.round((4-y)*.8),Y-24+y,y>0&&y<4&&i>1&&i<7?INK:WOOD[4]);b.rect(X-1,Y-19,10,2,WOOD[3]);b.rect(X+9,Y-21,4,3,WOOD[2])}
 if(o.z){// El mismo cesto con cañas que hay adentro
  for(i=0;i<4;i++)for(y=0;y<26;y++)for(k=0;k<2;k++)b.set(x0+22+i*4+k+Math.round((y-20)*(i-1.5)*-.06),B-37+y,LEAF[(y+i*5)%9<1?1:4-k]);for(i=0;i<5;i++)spray(b,x0+21+i*4,B-40+i%2*5,i+70,3);for(y=0;y<13;y++)for(x=-9;x<=9;x++)if(Math.abs(x)<9-y*.15)b.set(x0+28+x,B-12+y,ton(pal('6a4428 9c6c3c c89850 e8c478'),.6-x/26+(((x+20>>1)+(y>>1))%2?.12:-.14),x+20,y,.2))}}
draw('casas',function(b){
 house(b,22,156,152,52,24,ROOF.a,{d:.3,dw:32,z:-.1,c:1,ch:-.22,D:64});
 house(b,222,156,160,56,28,ROOF.r,{dw:38,v:[-.31,.31],dojo:1,D:70,hip:34});
 house(b,434,156,112,48,22,ROOF.v,{d:-.16,v:[.2],ch:.12,D:58});
 house(b,22,316,104,48,21,ROOF.g,{d:.14,v:[-.2],ch:-.16,D:56});
 house(b,174,316,128,50,23,ROOF.o,{d:-.02,v:[-.3,.28],D:62});
 house(b,350,316,96,48,24,ROOF.n,{d:-.12,v:[.2],ch:.08,D:58,hip:27});
 house(b,494,316,108,48,20,ROOF.r,{d:.18,v:[-.12],c:1,D:56});outline(b,INK)});
