// Dibujos del Lobo para las vinetas: golpe y rival en tres tonos, que el juego pinta con el
// color de cada jugador, y el aullido de la victoria con sus colores.
// La lengua no usa el rojo de los ojos, que cambia en el segundo jugador.
C.t=hex('d83058');
P.howl=face([[37,25,'kk'],[39,26,'kkkk'],[47,25,'kkk'],[41,33,'kkkkkkkk'],[41,34,'kttttttk'],[42,35,'kttttk'],[43,36,'kkkk']]);
var HOWL={y:-2,t:-12,h:-32,hx:1,hy:-4,c:-6,nh:[12,16],ns:1,fh:[58,16],fs:1,face:'howl'};
var EDGE={ink:hex('160c22'),cream:hex('fff3d0')};
function flatten(p){var o=render(p),b=new Buf();for(var i=0;i<LAYERS.length;i++){var d=o[LAYERS[i]].d;for(var j=0;j<d.length;j+=4)if(d[j+3])b.set((j/4)%W,Math.floor(j/4/W),[d[j],d[j+1],d[j+2]])}return b}
var LAYERS=['cola','brazo-lejano','pierna-lejana','torso','melena','pierna-cercana','cabeza','cara','brazo-cercano'];
function outlined(s,c,map){var b=new Buf();for(var y=0;y<H;y++)for(var x=0;x<W;x++){if(s.has(x,y)){var i=(y*W+x)*4;b.set(x,y,map([s.d[i],s.d[i+1],s.d[i+2]]))}
 else if(s.has(x-1,y)||s.has(x+1,y)||s.has(x,y-1)||s.has(x,y+1))b.set(x,y,c)}return b}
function tones(c){if(c[0]>c[1]*2&&c[0]>150)return [255,255,255];var l=(c[0]*.3+c[1]*.59+c[2]*.11)/255;return l<.3?EDGE.ink:l<.48?[80,80,80]:l<.72?[160,160,160]:[255,255,255]}
function same_color(c){return c}
[[F[37],EDGE.ink,tones],[F[44],EDGE.ink,tones],[HOWL,EDGE.cream,same_color]].forEach(function(o,f){spr.layer(0).cel(f).image.putImageData(outlined(flatten(o[0]),o[1],o[2]).d)});
