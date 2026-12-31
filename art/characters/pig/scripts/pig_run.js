// Lo que deja al correr: llamas chicas en el piso y brasas que suben. 8 cuadros de 64x64 que se repiten,
// con sus talones en la esquina de abajo a la derecha.
FX=0;FY=0;LIMIT=62;
for(var k=0;k<8;k++){BACK=field();FRONT=BACK;SPARKS=[];
 [0,.25,.5,.75].forEach(function(o,i){var q=(k/8+o)%1,s=Math.sin(Math.PI*Math.min(1,q*1.5+.18));if(q>.86)return;tongue(60-q*46,62,3.4*(1-q*.6)*s+.5,(13-i%2*4)*(1-q*.65)*s+1,-5-q*4,1.15-q*.55,i*2+k)});
 var b=cook(FRONT,k*3+1);
 for(var i=0;i<11;i++){var q=(k/8+hash(i,1,8))%1,x=62-q*(34+hash(i,2,8)*26),y=58-hash(i,3,8)*30-q*(8+hash(i,4,8)*16)+Math.sin(q*7+i)*2;if(q<.88)b.rect(Math.round(x),Math.round(y),q<.3?2:1,q<.42?2:1,HOT[q<.3?5:q<.55?4:q<.75?3:2])}
 spr.layer(0).cel(k).image.putImageData(b.d)}
