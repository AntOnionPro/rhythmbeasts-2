// Marco dorado de los retratos. OX y OY son su esquina dentro de la sala.
var OX=162,OY=236;
var ST=pal('0c0916 151022 1f1830 2c2341 3b3054 50426b 6b5a86'),GD=pal('3a1d22 6e3a26 a8652c dc9a3a f7cc62 fff0b0'),RD=pal('1a0a18 3d0f22 7a1a2a c23a2e f07a34 ffc45a'),BU=pal('0c0f26 14204a 1f3f86 2f74c4 5cb4ea b8ecff');
function fill(b,x0,y0,x1,y1,f){for(var y=y0;y<y1;y++)for(var x=x0;x<x1;x++){var c=f(x,y);if(c)b.set(x,y,c)}}
function moved(b){return {set:function(x,y,c){b.set(x-OX,y-OY,c)}}}
draw('marco',function(B){var b=moved(B),x0=170,y0=252,x1=470,y1=324;fill(b,x0,y0,x1,y1,function(x,y){var e=Math.min(x-x0,x1-1-x,y-y0,y1-1-y),c=Math.min(x-x0,x1-1-x)+Math.min(y-y0,y1-1-y);if(c<8)return;var d=Math.min(e,(c-8)*.7);if(d<1)return ST[0];if(d<5){var v=.75-d*.07+(x+y<580?.12:-.12)+(noise(x/3,y/3,3)-.5)*.3;return tone(GD,v,x,y,.4)}if(d<6)return GD[0];return tone(ST,.12+(noise(x/4,y/4,7)-.5)*.1,x,y,.4)});
 [[x0+9,y0+9],[x1-10,y0+9],[x0+9,y1-10],[x1-10,y1-10]].forEach(function(p){for(var y=-3;y<=3;y++)for(var x=-3;x<=3;x++)if(x*x+y*y<=10)b.set(p[0]+x,p[1]+y,tone(GD,.8-(x+y)*.1,p[0]+x,p[1]+y,.3))});
 // Huella sobre el marco.
 var c=GD,o=function(cx,cy,rx,ry){for(var y=-ry-1;y<=ry+1;y++)for(var x=-rx-1;x<=rx+1;x++){var d=x*x/rx/rx+y*y/ry/ry;if(d<=1.45)b.set(320+cx+x,250+cy+y,d<=1?tone(c,.85-(x+y)*.06,320+x,250+y,.3):ST[0])}};o(0,0,8,6);o(-9,-7,3,4);o(-3,-11,3,4);o(4,-11,3,4);o(10,-7,3,4)});
spr.saveAs(OUT,true);
