// Fuego del brasero: 4 cuadros tranquilos y 4 de la llamarada que impulsa.
var F=pal('b8321c ec6a24 ffa63a ffd866 fff6c0');
for(var f=0;f<8;f++){var b=new Buf(),big=f>3,h=big?[60,84,70,44][f-4]:15+[0,2,-1,1][f],w=big?[13,11,10,9][f-4]:10;for(var y=0;y<H;y++)for(var x=0;x<W;x++){var t=(H-1-y)/h;if(t>1)continue;var s=Math.sin(y*.22+f*1.57)*2.4*t*(big?1.4:1),u=(x-23.5-s)/(w*Math.pow(1-t,.7)*(1-.35*Math.pow(1-t,4))+.4),n=noise(x/3.2,(y+f*7)/6,9);if(Math.abs(u)>1-n*.5*t)continue;b.set(x,y,tone(F,(1-Math.abs(u))*.85+(1-t)*.35-t*.35+(n-.5)*.35,x,y,.5))}
 for(var i=0;i<(big?16:5);i++)b.set(24+(hash(i,f,2)-.5)*(big?30:18),H-1-hash(i,f,3)*(big?90:26),F[2+i%3]);spr.layer(0).cel(f).image.putImageData(b.d)}spr.saveAs(OUT,true);
