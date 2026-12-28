// Erupción del combo: la columna sube, se abre en una nube redonda y se deshace en pedazos.
(function(){var LAVA=pal('5e0f2c 8f1a30 bf2f2c e2502a f57a2a fda23a ffd25a fff3b0'),N=16,CX=W/2,FLOOR=H-1,R=rng(23),PUFFS=[],DROPS=[],i;
function out(t){t=clamp(t,0,1);return 1-Math.pow(1-t,3)}
// Bolas de la nube: ángulo, distancia, tamaño y giro propio.
for(i=0;i<17;i++){var a=Math.PI*2*(i/17)+R()*.4;PUFFS.push([a,.55+R()*.5,.75+R()*.5,R()*6])}
for(i=0;i<34;i++)DROPS.push([(R()*2-1),.6+R()*.5,R()*.25,R()]);
function balls(t){var L=[],up=out(t/.3),end=clamp((t-.5)/.5,0,1),top=FLOOR-66*up-7*end,grow=out((t-.06)/.38),k;
 // Columna: ancha abajo y arriba, estrecha en medio. Al final adelgaza desde el piso.
 for(k=0;k<=30;k++){var q=k/30,y=FLOOR-(FLOOR-top)*q,w=6.5+6*Math.pow(1-q,5)+5*Math.pow(q,4),s=Math.sin(q*9-t*26)*1.7;w*=1-end*(1.15-q*.55);if(w>1)L.push([CX+s,y,w,1-end*.35])}
 // Nube: crece desde la punta, se aplana y sus bolas se separan.
 PUFFS.forEach(function(p){var d=p[1]*grow,x=CX+Math.cos(p[0])*(24+9*end)*d,y=top-3+Math.sin(p[0])*(11+4*end)*d-Math.cos(p[3]+t*7)*1.5,r=(5+7*grow)*p[2]*(1-Math.pow(end,1.6)*1.02);if(r>1)L.push([x,y,r,1-end*.55])});
 L.push([CX,top-1,(8+7*grow)*(1-Math.pow(end,1.3)),1-end*.4]);
 // Lava que salta donde sale.
 for(k=0;k<7;k++){var u=(k-3)/3,r=(5.5-Math.abs(u)*2.5)*(1-end)*out(t/.12)+Math.sin(k*2+t*30);if(r>1)L.push([CX+u*17*out(t/.2),FLOOR-1,r,1])}
 return L}
function draw(b,f){var t=(f+.6)/N,L=balls(t),end=clamp((t-.55)/.45,0,1);
 for(var y=0;y<H;y++)for(var x=0;x<W;x++){var z=-1,heat=0,rim=1;L.forEach(function(p){var u=(x-p[0])/p[2],v=(y-p[1])/p[2],q=u*u+v*v;if(q<=1){var n=Math.sqrt(1-q),h=n*p[2];if(h>z){z=h;heat=p[3];rim=n*.72-v*.22}}});
  if(z<0)continue;
  var n=fbm(x/7,(y+t*70)/9,31,3);
  // Los huecos crecen con el tiempo hasta deshacerla.
  if(end&&n<.2+end*.42)continue;
  b.set(x,y,tone(LAVA,heat*(.2+.78*rim)+(n-.5)*.85,x,y,.45))}
 // Borde oscuro, como en las cascadas.
 var e=[];for(y=0;y<H;y++)for(x=0;x<W;x++)if(b.has(x,y)&&(!b.has(x-1,y)||!b.has(x+1,y)||!b.has(x,y-1)))e.push([x,y]);e.forEach(function(p){b.set(p[0],p[1],LAVA[end>.5?1:2])});
 DROPS.forEach(function(d){var s=(t-.1-d[2])/.75;if(s<0||s>1)return;var x=CX+d[0]*56*s,y=FLOOR-40-(150*d[1]*s-165*s*s)*.62;if(y>FLOOR)return;var c=LAVA[s<.35?7:s<.6?6:s<.8?4:2];b.set(x,y,c);b.set(x+1,y,c);if(d[3]>.4){b.set(x,y+1,c);b.set(x+1,y+1,c)}})}
for(var f=0;f<N;f++){var b=new Buf();draw(b,f);spr.layer(0).cel(f).image.putImageData(b.d)}
spr.saveAs(OUT,true)})();
