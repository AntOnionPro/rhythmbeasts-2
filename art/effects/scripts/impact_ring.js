// Aros de aire del último golpe de un combo: tres tamaños, uno por fila, y 7 cuadros de 96x128.
// El golpe va hacia la derecha: el aro se ve de canto, con púas de tinta y pedazos que saltan.
var WHITE=[255,255,255,240],SOFT=[206,226,246,205],DEEP=[150,184,222,150],INK=[34,30,52,215];
function pa(b,x,y,c){x=Math.round(x);y=Math.round(y);if(x<0||y<0||x>=W||y>=H)return;var i=(y*W+x)*4;b.d[i]=c[0];b.d[i+1]=c[1];b.d[i+2]=c[2];b.d[i+3]=c[3]}
[.5,.75,1].forEach(function(z,row){for(var f=0;f<7;f++){var b=new Buf(),t=(f+1)/7,g=1-Math.pow(1-t,2.6),ry=58*z*(.35+.65*g),rx=ry*.36,w=Math.max(0,(f<2?7:8.5-f*1.35)*z),cx=40+t*10*z,cy=64;
 // Púas: más largas arriba y abajo, y se sueltan del aro al final.
 for(var i=0;i<54;i++){var a=hash(i,row,3)*6.283,k=Math.pow(Math.abs(Math.sin(a)),1.6),l=(3+15*hash(i,row,4))*z*k*(f<5?1:.5),o=f<4?0:(f-3)*2;if(hash(i,f,8)<t-.35)continue;for(var j=0;j<l;j++)pa(b,cx+Math.cos(a)*(rx+o)-j*.25,cy+Math.sin(a)*(ry+o+j),INK)}
 for(i=0;i<900;i++){a=i/900*6.283;var gap=f>3&&hash(i>>5,row,9)<(f-3)*.24;if(gap)continue;var th=w*(.45+.55*Math.abs(Math.cos(a*.5-.6)));for(j=0;j<=th;j+=.5){var q=j/(th||1);pa(b,cx+Math.cos(a)*(rx-j*.8),cy+Math.sin(a)*(ry-j),q<.45?WHITE:q<.75?SOFT:DEEP)}}
 for(i=0;i<7;i++){a=hash(i,row,5)*6.283;l=(10+30*hash(i,row,6))*z*(.4+g);var s=Math.max(1,(5.2-f*.7)*z*(.6+.6*hash(i,row,7))),X=cx+8+Math.cos(a)*l*.9,Y=cy+Math.sin(a)*l*1.1+t*t*9;if(f>5)continue;poly({set:function(x,y,c){pa(b,x,y,c)}},[[X-s,Y],[X,Y-s*1.2],[X+s*1.1,Y-s*.2],[X+s*.3,Y+s]],function(x,y){return y<Y?[226,222,236,235]:[138,130,158,235]})}
 spr.layer(0).cel(row*7+f).image.putImageData(b.d)}});
spr.saveAs(OUT,true);
