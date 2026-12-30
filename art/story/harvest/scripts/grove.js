// Fondo del bosque de bambú, que se repite a los lados: claro abajo, donde se abre la bruma.
var A=pal('1b4f58 2a6a68 418776 66a684 97c596 c9e0ac f0f3c8'),L=pal('163f4a 1f5454 2f6c5e 4a8a68');
function wn(x,y,s,p){var i=Math.floor(x),f=sm(x-i),j=Math.floor(y),g=sm(y-j);function h(a,b){return hash(((a%p)+p)%p,b,s)}return (h(i,j)*(1-f)+h(i+1,j)*f)*(1-g)+(h(i,j+1)*(1-f)+h(i+1,j+1)*f)*g}
draw('bosque',function(b){for(var y=0;y<H;y++)for(var x=0;x<W;x++){var h=y/H,g=1-Math.abs(h-.8)/.8,n=wn(x/16,y/12,71,W/16)*.6+wn(x/8,y/6,72,W/8)*.4;b.set(x,y,tone(A,.12+Math.pow(Math.max(0,g),1.7)*.8+(n-.5)*.34,x,y,.55))}
 // Cerezos lejanos
 var P=pal('b4709c d894b4 f0b8cc fadbe0');for(var k=0;k<46;k++){var cx=hash(k,1,73)*W,cy=H*(.64+hash(k,2,73)*.1),r=5+hash(k,3,73)*8;if((cx/W*3.1)%1>.55)continue;for(y=Math.floor(cy-r);y<cy+r*.8;y++)for(x=Math.floor(cx-r);x<=cx+r;x++){var u=(x-cx)/r,v=(y-cy)/r;if(u*u+v*v<.7+hash(x>>1,y>>1,74)*.4)b.set((x+W)%W,y,tone(P,.55-u*.2-v*.4+(hash(x>>1,y,75)-.5)*.3,x,y,.4))}}
 // Cañas en tres distancias
 [[30,1,4,.7],[20,2,3,.35],[11,4,1,0]].forEach(function(q,z){for(var k=0;k<q[0];k++){var x0=Math.floor((k+hash(k,z,76)*.8)/q[0]*W),g=15+z*7+Math.floor(hash(k,z,77)*6),of=Math.floor(hash(k,z,78)*g),lean=(hash(k,z,79)-.5)*14;for(var y=0;y<H;y++){var X=Math.round(x0+lean*(1-y/H)),d=(y+of)%g;for(var i=0;i<q[1];i++){var c=z==0?A[3-(d==0?1:0)-(y<H*.3?1:0)]:z==1?A[d==0?1:i?1:2]:L[d==0?0:clamp(3-i,0,3)];b.set((X+i+W*2)%W,y,c)}}}});
 // Follaje arriba
 for(k=0;k<900;k++){var yy=Math.pow(hash(k,1,80),1.5)*H*.42,xx=hash(k,2,80)*W,a=.3+hash(k,3,80)*2.5,l=4+hash(k,4,80)*8,c=k<500?L[Math.floor(hash(k,5,80)*3)]:A[Math.floor(hash(k,5,80)*3)+(hash(k,6,80)>.85?2:0)];for(var i=0;i<l;i+=.5){var w=Math.sin(Math.PI*(i+.5)/l)>.5?2:1;for(var q=0;q<w;q++)b.set((Math.round(xx+Math.cos(a)*i)+W*2)%W,Math.round(yy+Math.sin(a)*i)+q,c)}}
});
