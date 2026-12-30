// Las dos pagodas de Nohara, en casillas de 230 px con la base en y=290: la alta del centro y la baja de la orilla.
var WA=pal('9c7450 c89c68 e4c48c f4dcac fdf0cc');
function eave(b,cx,y0,h,top,bot,s){for(var y=y0;y<y0+h+10;y++)for(var x=cx-bot-14;x<=cx+bot+14;x++){var a=Math.abs(x-cx),lift=Math.pow(clamp(a/(bot+10),0,1),5)*13,yy=y+lift,v=(yy-y0)/h;if(v<0||v>1.16)continue;var hw=top+(bot-top)*Math.pow(clamp(v,0,1),1.5)+(v>.9?5:0);if(a>hw)continue;
  if(v>1){b.set(x,y,v>1.08?INK:ton(WOOD,.5-(x-cx)/hw*.2,x,y,.2));continue}
  var u=(x-cx)/hw,k=((u*bot+700)%8+8)%8,l=.66-u*.3+(v<.12?.25:0)-(k<1.3?.24:k<3?-.1:k>6?.1:0)-((v*h)%7<1?.14:0)+(noise(x/7,y/7,s)-.5)*.14;if(v>.93)l=.9-u*.3;b.set(x,y,ton(TILE,l,x,y,.22))}}
function wall(b,cx,y0,h,hw,s,door){var x,y;for(y=y0;y<y0+h;y++)for(x=cx-hw;x<=cx+hw;x++)b.set(x,y,ton(WA,.8-(x-cx)/hw*.18-(y-y0<8?.42:0)+(noise(x/3,y/3,s)-.5)*.14,x,y,.3));
 var n=Math.max(2,Math.round(hw/15));for(var i=0;i<=n;i++)post(b,Math.round(cx-hw+(hw*2-5)*i/n),y0,6,h,s+i);beam(b,cx-hw,y0+h-5,hw*2+1,5,s);
 for(i=0;i<n;i++){var m=Math.round(cx-hw+(hw*2-5)*(i+.5)/n)+3;if(door&&Math.abs(m-cx)<16)continue;b.rect(m-6,y0+11,12,h-22,WOOD[1]);b.rect(m-5,y0+12,10,h-24,hex('ffd88c'));b.rect(m-5,y0+12,10,3,hex('fff0b8'));b.rect(m-1,y0+12,1,h-24,WOOD[2]);b.rect(m-5,y0+(h>>1),10,1,WOOD[2])}
 if(door){b.rect(cx-17,y0+h-36,34,36,WOOD[1]);for(y=y0+h-33;y<y0+h;y++)for(x=cx-14;x<cx+14;x++){var g=(x-cx+14)%7==0||(y-y0)%8==0||Math.abs(x-cx)<1;b.set(x,y,g?WOOD[2]:hex(y<y0+h-22?'ffe6b4':'fff4d8'))}}}
function rail(b,cx,y,hw,s){beam(b,cx-hw,y,hw*2,3,s);for(var x=cx-hw;x<=cx+hw;x+=9)b.rect(x,y,2,9,WOOD[1]);beam(b,cx-hw,y+8,hw*2,3,s+1,-.1)}
function base(b,cx,hw){for(var y=276;y<290;y++)for(var x=cx-hw;x<=cx+hw;x++)b.set(x,y,ton(STONE,(y<279?.95:.6)-(x-cx)/hw*.2-(((x+((y>>3)&1)*8)%16<1||y%7==0)?.25:0)+(noise(x/4,y/3,401)-.5)*.2,x,y,.3));for(y=0;y<14;y++)for(x=cx-18;x<cx+18;x++)b.set(x,276+y,STONE[y%5<1?STONE.length-1:y%5>3?1:STONE.length-2])}
function spire(b,cx,y,h){for(var j=0;j<h;j++){b.rect(cx-1,y-j,3,1,hex('c88830'));b.set(cx-1,y-j,hex('ffe088'))}for(j=5;j<h-6;j+=6){b.rect(cx-5,y-j,11,2,hex('e8b048'));b.rect(cx-5,y-j,5,1,hex('fff0a8'))}b.rect(cx-3,y-h-3,7,5,hex('ffd868'));b.rect(cx-2,y-h-2,2,2,hex('fffce0'))}
draw('pagodas',function(b){
 var c=115;base(b,c,88);spire(b,c,50,34);wall(b,c,228,48,72,410,1);wall(b,c,152,40,54,420);wall(b,c,86,34,37,430);
 eave(b,c,48,38,5,58,440);eave(b,c,116,36,37,76,441);rail(b,c,143,56,450);eave(b,c,190,38,54,94,442);
 c=345;base(b,c,88);spire(b,c,120,28);wall(b,c,228,48,74,460,1);wall(b,c,158,36,52,470);eave(b,c,116,42,8,76,480);eave(b,c,190,40,52,98,481);
 // Las crestas de cada techo
 outline(b,INK)});
