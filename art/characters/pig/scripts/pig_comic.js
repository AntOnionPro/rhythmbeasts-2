// Dibujos del Cerdo para las viñetas: golpe y rival en tres tonos, que el juego pinta con el color
// de cada jugador, y la risa de la victoria con sus colores.
var WIN={y:-1,t:-6,h:-10,nh:[8,14],fh:[59,12],nf:[19,62],ff:[43,62],face:['up','joy'],c:-1,fx:['fists',1,1,0]};
var INKED=hex('160c22'),CREAM=hex('fff3d0');
function flatten(p){var o=frame(p),b=new Buf();['cola','brazo-lejano','pierna-lejana','torso','pierna-cercana','cabeza','cara','brazo-cercano','efectos'].forEach(function(n){var d=o[n].d;for(var j=0;j<d.length;j+=4)if(d[j+3])b.set((j/4)%W,Math.floor(j/4/W),[d[j],d[j+1],d[j+2]])});return b}
function outlined(s,c,map){var b=new Buf();for(var y=0;y<H;y++)for(var x=0;x<W;x++){if(s.has(x,y)){var i=(y*W+x)*4;b.set(x,y,map([s.d[i],s.d[i+1],s.d[i+2]]))}
 else if(s.has(x-1,y)||s.has(x+1,y)||s.has(x,y-1)||s.has(x,y+1))b.set(x,y,c)}return b}
function tones(c){var l=(c[0]*.3+c[1]*.59+c[2]*.11)/255;return l<.32?INKED:l<.56?[80,80,80]:l<.72?[160,160,160]:[255,255,255]}
[[F[37],INKED,tones],[F[44],INKED,tones],[WIN,CREAM,function(c){return c}]].forEach(function(o,f){spr.layer(0).cel(f).image.putImageData(outlined(flatten(o[0]),o[1],o[2]).d)});
