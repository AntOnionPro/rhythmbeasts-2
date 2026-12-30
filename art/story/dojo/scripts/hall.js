// El dojo por dentro. La pared del fondo, vista de lado.
var CR=pal('8a6248 b48a5c d8b480 eed2a0 faeccc'),GLOW=pal('c89868 ecc488 fce4b0 fff6d8 fffef0'),GOLD=pal('6c3818 a86424 dc9c34 fcd058 fff4a8'),RED=pal('5c1828 983040 cc4c50 f08478');
function plaster(b,y0,y1,s){for(var y=y0;y<y1;y++)for(var x=0;x<W;x++)b.set(x,y,ton(CR,.6+(noise(x/3,y/3,s)-.5)*.14-Math.abs(x-256)/1100-(y-y0<14?.22:0),x,y,.35))}
function shoji(b,x0,y0,w,h,s){for(var y=0;y<h;y++)for(var x=0;x<w;x++)b.set(x0+x,y0+y,ton(GLOW,.86-y/h*.3+(noise(x/12,y/9,s)-.5)*.16,x0+x,y0+y,.3));
 // Sombra de una rama de cerezo detrás del papel
 for(var i=0;i<9;i++){var u=hash(i,1,s)*w,v=hash(i,2,s)*h*.5,r=4+hash(i,3,s)*6;for(y=-r;y<=r;y++)for(x=-r;x<=r;x++)if(x*x+y*y<r*r&&u+x>=0&&u+x<w&&v+y>=0&&v+y<h&&(x+y&1))b.set(x0+u+x|0,y0+v+y|0,GLOW[1])}
 for(x=0;x<=w;x+=Math.round(w/3))b.rect(x0+Math.min(x,w-2),y0,2,h,WOOD[2]);for(y=0;y<=h;y+=Math.round(h/5))b.rect(x0,y0+Math.min(y,h-2),w,2,WOOD[2]);
 beam(b,x0-4,y0-5,w+8,5,s+1);beam(b,x0-4,y0+h,w+8,5,s+2,-.1);post(b,x0-5,y0-5,5,h+10,s+3);post(b,x0+w,y0-5,5,h+10,s+4,-.1)}
function skirt(b,y0,y1,s){for(var y=y0;y<y1;y++)for(var x=0;x<W;x++){var k=x%32;b.set(x,y,ton(WOOD,.56-(k<1?.4:k<2?-.14:0)+(noise(x/2.5,y/16,s+(x>>5))-.5)*.36-(y>y1-5?.25:0),x,y,.3))}beam(b,0,y0-3,W,5,s+9,.05)}
function lantern(b,x,y){b.rect(x,y-20,1,12,INK);for(var j=-11;j<=11;j++)for(var i=-8;i<=8;i++)if(i*i/72+j*j/130<1)b.set(x+i,y+j,j%4==0?hex('e08838'):ton(GLOW,.86-i/20-Math.abs(j)/40,x+i+9,y+j,.2));b.rect(x-4,y-12,9,3,WOOD[1]);b.rect(x-4,y+10,9,3,WOOD[1]);b.rect(x,y+13,1,6,RED[2])}
function staffs(b,x0,y0){beam(b,x0,y0,66,5,61);beam(b,x0,y0+46,66,5,62);for(var i=0;i<6;i++){var x=x0+6+i*10;for(var y=y0-18;y<y0+62;y++)for(var k=0;k<4;k++)b.set(x+k,y,(y+i*5)%15<1?LEAF[1]:LEAF[clamp(5-k,2,5)])}outlineRect(b,x0,y0,66,5)}
function outlineRect(b,x,y,w,h){b.rect(x,y+h,w,1,INK)}
draw('sala',function(b){var x,y,i;
 plaster(b,0,160,70);skirt(b,160,216,71);
 // Techo: viga gruesa, y otra más fina
 beam(b,0,0,W,13,72,-.12);beam(b,0,36,W,7,73);
 shoji(b,40,56,84,92,80);shoji(b,388,56,84,92,90);
 // Nicho del centro: una rueda con pata de panda, entre dos lienzos
 for(y=48;y<158;y++)for(x=176;x<336;x++)b.set(x,y,ton(CR,.34+(noise(x/3,y/3,75)-.5)*.14-Math.abs(x-256)/420,x,y,.35));
 post(b,168,43,9,117,76);post(b,335,43,9,117,77,-.08);
 for(y=-42;y<=42;y++)for(x=-42;x<=42;x++){var r=Math.hypot(x,y);if(r<42)b.set(256+x,100+y,r>38?ton(GOLD,.62-(x+y)/130,x+50,y+50,.2):ton(CR,.92-r/190,x+50,y+50,.2))}
 function dot(cx,cy,rx,ry){for(var v=-ry;v<=ry;v++)for(var u=-rx;u<=rx;u++)if(u*u/rx/rx+v*v/ry/ry<=1)b.set(cx+u|0,cy+v|0,hex(u+v<-rx*.7?'3c3450':'241c34'))}
 dot(256,111,16,13);dot(236,96,6,8);dot(249,85,6,8);dot(263,85,6,8);dot(276,96,6,8);
 [[190],[306]].forEach(function(q){b.rect(q[0],54,18,86,RED[1]);b.rect(q[0]+2,56,14,82,RED[2]);b.rect(q[0]-2,52,22,4,WOOD[1]);b.rect(q[0]-2,139,22,4,WOOD[1]);for(i=0;i<4;i++){b.rect(q[0]+7,64+i*18,4,9,GOLD[3]);b.rect(q[0]+5,67+i*18,8,3,GOLD[3])}});
 beam(b,176,150,160,9,78);
 lantern(b,146,74);lantern(b,365,74);});
