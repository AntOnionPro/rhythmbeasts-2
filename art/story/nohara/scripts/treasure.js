// Cofre en 4 cuadros de 48x48 (cerrado, se abre, abierto con luz, abierto con monedas, vacío), con la base en y=44.
// Abajo: moneda en 6 cuadros de 14, rubí en 14, y letrero de 40x44. Al final, el cofre con llave.
var RE=pal('4c1428 7c2034 b03440 dc5848 f49068'),GO=pal('6c3818 a86424 dc9c34 fcd058 fff4a8');
var MO=pal('28184c 44287c 6840ac 9068d8 c4a4f8'),SI=pal('343850 5c6480 9098b0 c8d0e0 ffffff');
// alto: qué tan abajo va; los cerrados con llave son morados con metal
function box(b,x0,open,oy,RE,GO){oy=oy||0;var R=b,b={set:function(x,y,c){R.set(x,y+oy,c)},rect:function(x,y,w,h,c){R.rect(x,y+oy,w,h,c)}};var x,y,l=x0+11,B=44,w=26;
 function gold(x,y,w,h){for(var j=0;j<h;j++)for(var i=0;i<w;i++)b.set(x+i,y+j,ton(GO,.85-j/h*.35-i/w*.25,x+i,y+j,.2))}
 for(y=30;y<B;y++)for(x=l;x<l+w;x++)b.set(x,y,ton(RE,.66-(x-l)/w*.3-((y-30)%5<1?.22:0)-(y<32?.2:0)+(noise(x/5,y/1.5,501)-.5)*.3,x,y,.25));
 gold(l,30,3,14);gold(l+w-3,30,3,14);gold(l,B-3,w,3);
 if(!open){for(y=19;y<31;y++)for(x=l-1;x<l+w+1;x++){var k=(y-19)/12,r=Math.round(3*Math.pow(1-k,3));if(x<l-1+r||x>l+w-r)continue;b.set(x,y,ton(RE,.98-k*.5-(x-l)/w*.25-((y-19)%4<1?.16:0)+(noise(x/5,y/1.5,502)-.5)*.25,x,y,.25))}gold(l-1,21,4,9);gold(l+w-3,21,4,9);gold(l-1,29,w+2,2);gold(l+10,26,6,8);b.rect(l+12,29,2,3,INK)}
 else{var t=open==1?14:11;for(y=t;y<25;y++)for(x=l-1;x<l+w+1;x++)b.set(x,y,ton(RE,.32-(y-t)/40+((x-l)%9<1?-.12:0),x,y,.2));gold(l-1,t,w+2,3);gold(l-1,t,3,26-t);gold(l+w-2,t,3,26-t);b.rect(l+1,25,w-2,6,INK);
  if(open==2||open==3){for(x=l+2;x<l+w-2;x++)for(y=0;y<6;y++){var h=3+Math.sin((x-l)/w*3.14)*4;if(6-y<h)b.set(x,25+y,GO[hash(x>>1,y>>1,503)>.45?3:hash(x>>1,y>>1,504)>.5?4:2])}}
  gold(l,30,w,2)}}
draw('tesoro',function(b){var i,x,y;for(i=0;i<4;i++){box(b,i*48,[0,1,2,4][i],0,RE,GO);box(b,i*48,[0,1,2,4][i],96,MO,SI)}
 for(i=0;i<6;i++){var hw=[5,4,2,.6,2,4][i],cx=7+i*14;for(y=-5;y<=5;y++)for(x=-hw;x<=hw;x++)if(x*x/(hw*hw+.3)+y*y/30<=1)b.set(Math.round(cx+x-.5),58+y,Math.abs(y)<3&&Math.abs(x)<hw*.45&&hw>2?GO[2]:ton(GO,.86-x/12-y/14,cx+x|0,58+y,.15))}
 for(y=0;y<10;y++){var r=y<3?3+y:Math.max(0,5.4-(y-3)*.85);for(x=-r;x<=r;x++)b.set(Math.round(92+x),54+y,ton(pal('7c1030 c02048 f04868 ff94a0 ffe0e0'),.8-x/14-y/16+(y<3&&x<0?.2:0)-(y==3?.2:0),92+x|0,54+y,.1))}
 post(b,126,66,5,26,510);beam(b,110,52,37,18,511,.12);b.rect(110,52,37,1,WOOD[5]);b.rect(110,69,37,1,WOOD[0]);[57,61,65].forEach(function(q,k){b.rect(115,q,k==2?16:27,1,WOOD[0])});
 outline(b,INK)});
