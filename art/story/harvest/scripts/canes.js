// Cuatro cañas para cortar: dos normales, una gruesa y una doble. La base queda en y=H.
var CA=pal('14402c 1f6438 34903f 62bc48 a2de5c dcf79a'),LF=pal('17503a 247044 3f9a48 74c252 b4e670'),INK=hex('0d2620');
var CW=48,KINDS=[[[24,4,0]],[[24,4,11]],[[24,6,5]],[[18,3,3],[29,4,17]]];
function leaf(b,x,y,a,l,c,w){for(var i=0;i<l;i+=.5){var k=Math.sin(Math.PI*Math.min(1,(i+1)/l))*w;for(var q=-k/2;q<=k/2;q+=.5)b.set(Math.round(x+Math.cos(a)*i-Math.sin(a)*q),Math.round(y+Math.sin(a)*i+Math.cos(a)*q+i*i*.012),c)}}
draw('canas',function(b){KINDS.forEach(function(C,k){var o=k*CW,B=new Buf();
 C.forEach(function(c,j){var R=c[1],g=27+R;
  for(var y=0;y<H;y++){var q=(H-y+c[2])%g,w=q<2?R+1:R;for(var u=-w;u<=w;u++){var t=.5-u/w*.42+(noise((u+k*9)/1.4,y/8,60+j)-.5)*.22;if(q<1)t=.08;else if(q<2)t=.95-(u+w)/(2*w)*.6;else if(q>g-2)t-=.24;B.set(o+c[0]+u,y,CA[clamp(Math.floor(t*6),0,5)])}}
  // Ramas con hojas: pocas abajo, para que se vea bien dónde se patea
  for(y=6;y<H-88;y+=g){var yy=Math.round(H-(Math.floor((H-y)/g)*g-c[2]));[-1,1].forEach(function(s){if(hash(yy,s+k*5,61+j)<.3)return;var n=3+Math.floor(hash(yy,s,62+k)*2);for(var i=0;i<n;i++){var a=(s>0?0:Math.PI)+s*(-.5+i*.5+hash(yy+i,s,63)*.3);leaf(B,o+c[0]+s*R,yy-2,a,8+hash(yy,i+s,64+k)*7,LF[clamp(1+i+Math.floor(hash(i,yy,65)*2),0,4)],3)}})}
 });
 for(var y=0;y<H;y++)for(var x=o;x<o+CW;x++){if(B.has(x,y)){var i=(y*W+x)*4;b.set(x,y,[B.d[i],B.d[i+1],B.d[i+2]])}else if((x>o&&B.has(x-1,y))||(x<o+CW-1&&B.has(x+1,y))||B.has(x,y-1)||B.has(x,y+1))b.set(x,y,INK)}
})});
