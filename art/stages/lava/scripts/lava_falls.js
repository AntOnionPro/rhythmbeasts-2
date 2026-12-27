// Una cascada en 8 cuadros que se repiten. X0..X1: ancho del chorro dentro del lienzo.
var LAVA=pal('5e0f2c 8f1a30 bf2f2c e2502a f57a2a fda23a ffd25a fff3b0'),N=8,LOOP=48;
function flow(x,y,s,k,ox,oy,o){var d=k/N,a=fbm(x/ox,(y-LOOP*d)/oy,s,o),c=fbm(x/ox,(y-LOOP*d+LOOP)/oy,s,o);return .5+((a-.5)*(1-d)+(c-.5)*d)/Math.sqrt((1-d)*(1-d)+d*d)}
function stream(b,k,s){var w=X1-X0,cx=(X0+X1)/2;for(var y=0;y<H;y++)for(var x=0;x<W;x++){var l=X0+(flow(0,y,s,k,1,9,2)-.5)*4,r=X1+(flow(0,y,s+5,k,1,9,2)-.5)*4;
 if(x<l||x>r){var d=x<l?l-x:x-r;if(d<9&&bay(x,y)>.35+d/9)b.set(x,y,LAVA[1]);continue}
 var u=Math.abs((x-cx)/(w/2)),n=flow(x,y,s+9,k,2.6,24,3);b.set(x,y,x-l<1||r-x<1?LAVA[1]:tone(LAVA,.84-u*u*.38+(n-.5)*1.05,x,y,.4))}}
function splash(b,k,s){var w=X1-X0,cx=(X0+X1)/2,R=rng(s),L=[],i;for(i=0;i<20;i++){var u=R()*2-1,q=Math.sin(Math.PI*2*(k/N+R()));L.push([cx+u*w*.72,H-1-(1.5+q*1.2)*(1-Math.abs(u)),2.5+(1.7+q*1.1)*(1-Math.abs(u)*.6)])}
 puffs(b,L,LAVA.slice(3),{dither:.4,base:function(){return H-1},shade:function(){return .12}});
 for(i=0;i<22;i++){var t=(k/N+R())%1,v=(R()*2-1)*w*.9,x=cx+v*(.3+.7*t),y=H-4-(14+R()*16)*4*t*(1-t);b.set(x,y,LAVA[t<.5?7:5]);if(R()>.6)b.set(x,y+1,LAVA[4])}}
for(var f=0;f<N;f++)[stream,splash].forEach(function(g,i){var b=new Buf();g(b,f,SEED);spr.layer(i).cel(f).image.putImageData(b.d)});
spr.saveAs(OUT,true);
