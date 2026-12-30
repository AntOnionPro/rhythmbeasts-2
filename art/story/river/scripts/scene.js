// El río de noche, vista de lado. El horizonte va en y=112. Cada capa se mueve a su paso.
var NT=pal('0a0e28 101840 1a2856 28407a 3c5c98 6c8cc0'),SH=pal('0a0c20 10142e 181e40 222c54');
// Ruido que se repite cada `n` casillas a lo ancho
function pn(x,y,s,n){var a=Math.floor(x),b=Math.floor(y),u=sm(x-a),v=sm(y-b),h=function(i,j){return hash(((a+i)%n+n)%n,b+j,s)};var p=h(0,0),q=h(1,0),r=h(0,1),t=h(1,1);return p+(q-p)*u+(r-p)*v+(p-q-r+t)*u*v}
draw('cielo',function(b){for(var y=0;y<113;y++)for(var x=0;x<W;x++){b.set(x,y,ton(NT,.06+y/200+(noise(x/46,y/11,3)-.5)*.18,x,y,.6));if(y<104&&hash(x,y,4)>.9955)b.set(x,y,hex(hash(x,y,5)>.55?'fff4dc':'7c94cc'))}
 for(y=-13;y<=13;y++)for(x=-13;x<=13;x++)if(Math.hypot(x,y)<13)b.set(92+x,36+y,hex(Math.hypot(x+2,y+2)<9.5?'fffbe8':Math.hypot(x-5,y-3)<2.6?'c8c4cc':'e4dcd0'))});
// Agua de 480 que se repite: el juego mueve cada franja distinto
draw('agua',function(b){for(var y=0;y<H;y++)for(var x=0;x<W;x++){var d=y/H,c=Math.max(6,Math.round(60-d*44)),n=pn(x/(480/c),y/(1.2+d*3.4),6,c),k=pn(x/(480/(c*2)),y/(.9+d*2),7,c*2);b.set(x,y,ton(NT,.62-d*.42+(n-.5)*.36+(k>.8?.22:0),x,y,.35))}});
// La otra orilla, con el bosque, la playa y el faro
draw('orilla',function(b){var x,y;for(x=0;x<W;x++){var h=10+fbm(x/40,1,8,3)*26+fbm(x/7,2,9,2)*7-(x>430?Math.min(14,(x-430)/5):0);for(y=60-h|0;y<58;y++)b.set(x,y,ton(SH,.62-(y-60+h)/40+(noise(x/3,y/2,10)-.5)*.4,x,y,.4))}
 for(x=400;x<W;x++){h=4+Math.min(3,(x-400)/14)+noise(x/9,1,11)*2;for(y=60-h|0;y<60;y++)b.set(x,y,hex(y<61-h?'4c5478':'343c60'))}
 for(y=0;y<44;y++){var w=5+y/44*4;for(x=-w;x<=w;x++)b.set(492+x,14+y,hex((y/9|0)%2?(x<-w*.3?'5c6490':'3c4470'):(x<-w*.3?'a4a8c8':'787ca4')))}
 b.rect(484,11,17,3,hex('2c3458'));b.rect(487,3,11,8,hex('1c2444'));b.rect(486,1,13,2,hex('2c3458'));for(y=0;y<5;y++)b.rect(489+y*.7,-0+1-y+0,7-y*1.4,1,hex('2c3458'));b.rect(478,56,30,4,hex('2c3458'))});
draw('muelle',function(b){var x,y,i;for(x=0;x<190;x+=1)for(y=0;y<9;y++)b.set(x,30+y,ton(WOOD,.62-y/22-(x%19<1?.35:0)+(noise(x/12,y/1.2,12+(x/19|0))-.5)*.3,x,y,.3));b.rect(0,39,190,2,INK);[14,70,126,178].forEach(function(p,k){post(b,p,40,8,52,30+k);post(b,p,16,6,15,40+k)});b.rect(0,20,184,2,hex('8c7458'));
 b.rect(175,-0+2,2,30,WOOD[1]);for(y=-8;y<=8;y++)for(x=-6;x<=6;x++)if(x*x/40+y*y/66<1)b.set(166+x,14+y,ton(pal('e8a048 fcd070 fff0c0 fffbe4'),.95-Math.hypot(x,y)/12,x+20,y+20,.3));b.rect(162,5,9,2,WOOD[0]);b.rect(162,22,9,2,WOOD[0]);b.rect(166,2,11,2,WOOD[1])});
draw('balsa',function(b){var x,y,i;
 // Cañas largas amarradas; las puntas se ven redondas
 for(i=0;i<3;i++)for(x=6-i*2;x<206+i*2;x++)for(y=0;y<7;y++){var n=(x+i*13)%34;b.set(x,66+i*7+y,n<2?LEAF[0]:ton(LEAF.slice(1),.86-y/8-(i*.1)+(noise(x/9,y,13+i)-.5)*.2,x,y,.3))}
 [30,104,178].forEach(function(p){for(y=64;y<88;y++)for(x=0;x<6;x++)b.set(p+x,y,hex((x+y)%3?'c8a468':'8c6438'))});
 // Farol en la popa y canasto de Bo
 b.rect(12,14,3,52,WOOD[1]);b.rect(12,14,1,52,WOOD[3]);b.rect(12,14,14,2,WOOD[1]);for(y=-8;y<=8;y++)for(x=-6;x<=6;x++)if(x*x/40+y*y/66<1)b.set(25+x,26+y,ton(pal('e8a048 fcd070 fff0c0 fffbe4'),.95-Math.hypot(x,y)/12,x+20,y+20,.3));b.rect(21,17,9,2,WOOD[0]);b.rect(21,34,9,2,WOOD[0]);
 for(y=0;y<15;y++)for(x=-15;x<=15;x++)if(Math.abs(x)<15-y*.3)b.set(136+x,52+y,ton(pal('4c3428 7c5438 a87c4c c8a068'),.6-x/50+(((x+30>>2)+(y>>2))%2?.12:-.14),x+38,y,.2));[[128,49],[136,47],[144,49],[132,43],[140,43]].forEach(function(q){for(var v=-5;v<=5;v++)for(var u=-6;u<=6;u++)if(u*u/36+v*v/22<1)b.set(q[0]+u,q[1]+v,hex(u*u/36+v*v/22>.72?'a08c84':u+v<0?'f4ecdc':'d8c4a8'))})});
draw('juncos',function(b){for(var i=0;i<90;i++){var s=hash(i,1,14)<.5,x=s?hash(i,2,14)*70-6:W-64+hash(i,2,14)*70,l=22+hash(i,3,14)*46;leaf(b,x,H,-1.57+(hash(i,4,14)-.5)*.5,l,hex(['060a1c','0c1228','141c38'][i%3]),3)}});
