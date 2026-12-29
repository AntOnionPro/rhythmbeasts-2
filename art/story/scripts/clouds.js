// Nubes de 1400x360 que tapan cada cambio. Opacas al centro y cada vez más tenues hacia los lados.
function nivel(x,y){var wx=x+(fbm(x/80,y/60,201,4)-.5)*110,wy=y+(fbm(x/80,y/60,202,4)-.5)*80;return [wx,wy]}
draw('clouds',function(b){var p=pal('a9c2e4 bdd2ee d0e0f5 e1ecfa eff6fd fbfdff');for(var y=0;y<H;y++)for(var x=0;x<W;x++){var w=nivel(x,y),n=fbm(w[0]/95,w[1]/58,203,4),up=fbm((w[0]-9)/95,(w[1]-13)/58,203,4),
 t=clamp(.66+(n-.5)*.8+(n-up)*1.7,0,.999)*(p.length-1),k=Math.floor(t),f=Math.floor((t-k)*4+bay(x,y)*.9)/4,c=p[k],d=p[Math.min(k+1,p.length-1)];
 var side=Math.min(x,W-1-x)/330+(fbm(w[0]/70,w[1]/46,205,5)-.5)*1.15,a=sm(clamp((side-.12)/.8,0,1));a=Math.max(a,sm(clamp((Math.min(x,W-1-x)-190)/155,0,1)));a*=sm(clamp(Math.min(x,W-1-x)/60,0,1));a=Math.floor(a*16+bay(x,y)*.9)/16;if(a<=0)continue;
 b.set(x,y,c.map(function(v,i){return Math.round(v+(d[i]-v)*clamp(f,0,1))}));b.d[(y*W+x)*4+3]=Math.round(clamp(a,0,1)*255)}});
spr.saveAs(OUT,true);console.log('listo');
