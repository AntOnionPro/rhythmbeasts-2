// El patio del consejo, de noche. Los pies van en y=214. La pagoda la pone el juego detrás del muro.
var NT=pal('0c1230 141c44 1e2c5c 30447c 4c649c'),PL=pal('4c4a6a 77749a a4a2c2 ccc8dc e8e4ec');
draw('cielo',function(b){for(var y=0;y<H;y++)for(var x=0;x<W;x++){b.set(x,y,ton(NT,.1+y/210+(noise(x/40,y/12,3)-.5)*.16,x,y,.6));if(y<120&&hash(x,y,4)>.996)b.set(x,y,hex(hash(x,y,5)>.5?'fff4dc':'7c94cc'))}
 for(y=-15;y<=15;y++)for(x=-15;x<=15;x++)if(Math.hypot(x,y)<15)b.set(332+x,42+y,hex(Math.hypot(x+3,y+3)<11?'fffbe8':Math.hypot(x-5,y-4)<3?'c8c4cc':'e8e0d4'))});
draw('patio',function(b){var x,y,i;
 // Muro blanco con tejas
 for(y=128;y<182;y++)for(x=0;x<W;x++)b.set(x,y,ton(PL,.66-(y-128)/130+(noise(x/3,y/3,6)-.5)*.16-(y<136?.3:0),x,y,.4));
 for(x=0;x<W;x+=96){post(b,x+40,130,8,52,20+x)}
 for(y=112;y<130;y++)for(x=0;x<W;x++){var k=x%12,t=.62-(y-112)/40+(k<2?-.3:k<5?.18:0);b.set(x,y,ton(TILE,t,x,y,.3))}b.rect(0,110,W,3,TILE[1]);b.rect(0,110,W,1,TILE[4]);b.rect(0,129,W,2,INK);
 for(y=172;y<182;y++)for(x=0;x<W;x++){var r=y<177?0:1,u=(x+r*11)%22;b.set(x,y,u<1||y==177?STONE[0]:ton(STONE,.42-(y-172)/50+(hash((x+r*11)/22|0,r,8)-.5)*.2,x,y,.3))}
 // Losas en perspectiva
 for(y=182;y<H;y++){var d=(y-182)/(H-182),z=1/(1-d*.55),L=Math.log(1+d*2)*6,l=Math.floor(L);for(x=0;x<W;x++){var X=240+(x-240)/z,c=Math.floor((X+(l%2)*26)/52),e=Math.abs((X+(l%2)*26)/52-c);b.set(x,y,L-l<.09||e<.025?STONE[0]:ton(STONE,.5-d*.1+(hash(c,l,9)-.5)*.16+(noise(X/5,L*2,10)-.5)*.2,x,y,.35))}}
 // Cerezo a la izquierda
 for(y=70;y<200;y++){var w=6+Math.pow((y-70)/130,3)*9,cx=34+Math.sin(y/26)*5;for(x=-w;x<=w;x++)b.set(cx+x,y,ton(WOOD,.5-x/w*.3+(noise((cx+x)/2,y/9,11)-.5)*.4,cx+x|0,y,.3))}b.line(38,104,84,66,6,WOOD[1]);b.line(30,96,2,70,5,WOOD[1]);
 var Q=[];for(i=0;i<46;i++)Q.push([-12+hash(i,1,12)*136,14+hash(i,2,12)*66,9+hash(i,3,12)*12,i%5]);bloom(b,Q,PINK.slice(0,6),13,7,null);
 for(i=0;i<130;i++){x=hash(i,1,14)*190-10;y=184+hash(i,2,14)*70;b.rect(x|0,y|0,2,1,PINK[3+(i%3)])}
 // Farol de piedra
 function toro(X){b.rect(X-5,170,10,24,STONE[2]);b.rect(X-5,170,3,24,STONE[4]);b.rect(X-10,192,20,5,STONE[1]);b.rect(X-10,166,20,4,STONE[3]);b.rect(X-8,150,16,16,STONE[2]);for(var j=0;j<8;j++)b.rect(X-15+j*1.4,149-j,30-j*2.8,1,STONE[j<1?1:4-(j>>2)]);b.rect(X-2,138,4,4,STONE[4]);LIT.push([X-5,153,10,10])}
 // Montón de bambúes junto a Mei
 var LIT=[];toro(128);toro(292);for(var r=0;r<3;r++)for(i=0;i<5-r;i++){var q=440+i*11+r*5.5,Y=208-r*9;for(var v=-5;v<=5;v++)for(var u=-5;u<=5;u++){var g=u*u+v*v;if(g<30)b.set(q+u|0,Y+v|0,g>21?LEAF[1]:g<5?LEAF[0]:LEAF[u+v<0?5:4])}}
 var SRC=[[128,158,95],[292,158,95],[332,20,300]];
 for(y=0;y<H;y++)for(x=0;x<W;x++)if(b.has(x,y)){var a=.24;SRC.forEach(function(q,n){a+=Math.pow(Math.max(0,1-Math.hypot(x-q[0],y-q[1])/q[2]/1.3),1.3)*(n==2?.42:.8)});var lv=clamp(Math.floor(a*7+(bay(x,y)-.5)*.9),1,7)/7,h=clamp(1-Math.min(Math.hypot(x-128,y-158),Math.hypot(x-292,y-158))/115,0,1);i=(y*W+x)*4;b.set(x,y,[b.d[i]*(.3+.62*lv*(.72+.5*h)),b.d[i+1]*(.33+.6*lv*(.8+.25*h)),b.d[i+2]*(.52+.42*lv*(1-.3*h))].map(function(v){return Math.min(255,Math.round(v))}))}
 LIT.forEach(function(q){for(y=0;y<q[3];y++)for(x=0;x<q[2];x++)b.set(q[0]+x,q[1]+y,hex(Math.hypot(x-4.5,y-5)<3?'fffbe4':'fcd070'))})});
