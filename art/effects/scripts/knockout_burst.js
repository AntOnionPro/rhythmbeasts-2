// Estallido donde el derrotado sale del escenario: 8 cuadros de 96x96.
var P=pal('c23a2e f07a34 ffc45a fff3b0 ffffff');
for(var f=0;f<8;f++){var b=new Buf(),t=(f+1)/8,R=46*(1-Math.pow(1-t,2.4)),r=f<2?0:46*Math.pow((f-1)/7,1.3);for(var y=0;y<96;y++)for(var x=0;x<96;x++){var u=x-47.5,v=y-47.5,d=Math.hypot(u,v),a=Math.atan2(v,u),k=.55+.45*Math.pow(Math.abs(Math.cos(a*5+.3)),3)+.12*Math.cos(a*3),o=R*k;if(d>o||d<r*k*.96)continue;var q=1-(d-r*k)/(o-r*k+.01);b.set(x,y,tone(P,q*.9+(1-t)*.35,x,y,.6))}
 for(var i=0;i<22;i++){var h=hash(i,3,5)*6.283,l=(14+hash(i,4,5)*34)*Math.pow(t,.6),z=f<5?2:1;if(hash(i,f,6)>t*.8)b.rect(Math.round(47+Math.cos(h)*l),Math.round(47+Math.sin(h)*l),z,z,P[i%3+1])}
 spr.layer(0).cel(f).image.putImageData(b.d)}
spr.saveAs(OUT,true);
