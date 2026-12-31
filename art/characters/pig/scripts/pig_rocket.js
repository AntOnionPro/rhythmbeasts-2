// El puño que sale volando, en un lienzo de 112x40 con el puño en (90,20): dos cuadros al salir, con la
// cola corta, seis de ida, con cola de cometa, y dos de vuelta, casi apagado.
function rocket(b,k,len){var ph=k/6,o=new Buf();fireball(b,92,20,.86,ph,len);arm(o,1,[90-DX,20-DY],0,false);
 for(var y=0;y<H;y++)for(var x=78;x<100;x++)if(o.has(x,y)){var q=(y*W+x)*4,lick=84.5+2.2*Math.sin(y*1.1+k*2.1)+1.2*Math.sin(y*.6-k);if(x>lick)b.set(x,y,[o.d[q],o.d[q+1],o.d[q+2]])}
 // Un arco caliente por delante: el aire que empuja.
 for(var i=-9;i<=9;i++){var X=99.5-i*i*.075+((i+k)%3==0?1:0);b.set(X,20+i,HOT[Math.abs(i)<4?6:Math.abs(i)<7?5:3]);if(Math.abs(i)<6)b.set(X-1,20+i,HOT[4])}}
function back(b,k){for(var i=0;i<14;i++){var t=hash(i,k,3),x=96+t*15,y=20+(hash(i,k,4)-.5)*9*(1-t);b.rect(Math.round(x),Math.round(y),t<.4?2:1,t<.4?2:1,HOT[t<.3?4:t<.6?3:2])}arm(b,1,[90-DX,20-DY],0,false)}
for(var i=0;i<10;i++)(function(i){put(i,function(b){i<2?rocket(b,i,22+i*14):i<8?rocket(b,i-2,82):back(b,i)})})(i);
