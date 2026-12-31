// Llamas sobre quien queda encendido: 64x72, con los pies en (32,68). Son lenguas sueltas que nacen en
// distintas partes del cuerpo y cada una vive a su propio paso, para que se siga viendo quién es.
var SPOTS=[[16,58,3.6,17,-3,0],[23,40,3.2,15,-3,3],[26,22,3.4,16,-2,6],[35,14,4,18,1,1],[43,27,3.2,15,3,4],[47,46,3.4,16,3,7],[40,62,3.8,16,2,2],[29,64,3.6,13,-1,5]];
for(var k=0;k<8;k++)(function(k){put(k,function(b){var f=new Float32Array(W*H);
 SPOTS.forEach(function(s,i){var life=((k+s[5])%8)/8,g=Math.sin(Math.PI*Math.min(1,life*1.15+.05)),h=s[3]*(.35+.75*g),rise=life*6;
  for(var n=0;n<=60;n++){var t=n/60,x=s[0]+s[4]*t*t+Math.sin(t*4+k*Math.PI/4+i)*1.5*t,y=s[1]-rise-h*t,r=(s[2]*(.45+.6*g))*Math.pow(1-t,.7)*Math.min(1,.3+t*4)+.4,v=1.25*(.5+.55*g)*(1-t*.7);
   for(var Y=Math.floor(y-r);Y<=y+r;Y++)for(var X=Math.floor(x-r);X<=x+r;X++){var d=Math.hypot(X-x,Y-y)/r;if(d>1||X<0||Y<0||X>=W||Y>68)continue;var q=v*(1-.6*d*d);if(q>f[Y*W+X])f[Y*W+X]=q}}});
 for(var y=0;y<H;y++)for(var x=0;x<W;x++){var v=f[y*W+x];if(v>0)heat(b,x,y,v+(noise(x/2.2,(y+k*3)/2.6,5)-.5)*.45,[.24,.38,.54,.74,.96,1.2])}
 for(var i=0;i<9;i++){var t=((k/8+hash(i,1,6))%1),X=14+hash(i,2,6)*36+Math.sin(t*6+i)*2,Y=52-hash(i,3,6)*22-t*30;if(t<.85)b.rect(Math.round(X),Math.round(Y),t<.3?2:1,t<.3?2:1,HOT[t<.35?5:t<.6?4:3])}})})(k);
spr.saveAs(OUT,true);
