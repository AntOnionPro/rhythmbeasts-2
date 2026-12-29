var W=app.activeSprite.width,H=app.activeSprite.height,spr=app.activeSprite;
var B8=[0,32,8,40,2,34,10,42,48,16,56,24,50,18,58,26,12,44,4,36,14,46,6,38,60,28,52,20,62,30,54,22,3,35,11,43,1,33,9,41,51,19,59,27,49,17,57,25,15,47,7,39,13,45,5,37,63,31,55,23,61,29,53,21];
function bay(x,y){return (B8[(y&7)*8+(x&7)]+.5)/64}
function hex(s){return [parseInt(s.substr(0,2),16),parseInt(s.substr(2,2),16),parseInt(s.substr(4,2),16)]}
function pal(s){return s.split(' ').map(hex)}
function hash(x,y,s){var n=Math.imul(x|0,374761393)+Math.imul(y|0,668265263)+Math.imul(s|0,974634777);n=Math.imul(n^(n>>>13),1274126177);return ((n^(n>>>16))>>>0)/4294967296}
function sm(t){return t*t*(3-2*t)}
function noise(x,y,s){var a=Math.floor(x),b=Math.floor(y),u=sm(x-a),v=sm(y-b);var p=hash(a,b,s),q=hash(a+1,b,s),r=hash(a,b+1,s),t=hash(a+1,b+1,s);return p+(q-p)*u+(r-p)*v+(p-q-r+t)*u*v}
function fbm(x,y,s,o){var v=0,a=.5,n=0;for(var i=0;i<(o||4);i++){v+=a*noise(x,y,s+i*17);n+=a;a*=.5;x*=2;y*=2}return v/n}
function rng(seed){var i=0;return function(){return hash(i++,seed,91)}}
function clamp(v,a,b){return v<a?a:v>b?b:v}
function Buf(){this.d=new Uint8Array(W*H*4)}
Buf.prototype.set=function(x,y,c){x|=0;y|=0;if(x<0||y<0||x>=W||y>=H)return;var i=(y*W+x)*4;this.d[i]=c[0];this.d[i+1]=c[1];this.d[i+2]=c[2];this.d[i+3]=255};
Buf.prototype.has=function(x,y){return x>=0&&y>=0&&x<W&&y<H&&this.d[(y*W+x)*4+3]>0};
Buf.prototype.erase=function(x,y){this.d[(y*W+x)*4+3]=0};
Buf.prototype.rect=function(x,y,w,h,c){for(var j=0;j<h;j++)for(var i=0;i<w;i++)this.set(x+i,y+j,c)};
Buf.prototype.line=function(x0,y0,x1,y1,w,c){var n=Math.ceil(Math.max(Math.abs(x1-x0),Math.abs(y1-y0)))+1;for(var i=0;i<=n;i++){var x=x0+(x1-x0)*i/n,y=y0+(y1-y0)*i/n;for(var a=0;a<w;a++)for(var b=0;b<w;b++)this.set(Math.round(x-w/2+a),Math.round(y-w/2+b),c)}};
// tone: v 0..1 to palette with ordered dithering of strength d
function tone(p,v,x,y,d){var t=clamp(v,0,.9999)*p.length+(bay(x,y)-.5)*(d===undefined?1:d);return p[clamp(Math.floor(t),0,p.length-1)]}
function poly(b,pts,f){var y0=1e9,y1=-1e9;pts.forEach(function(p){y0=Math.min(y0,p[1]);y1=Math.max(y1,p[1])});for(var y=Math.ceil(y0);y<=y1;y++){var xs=[];for(var i=0;i<pts.length;i++){var p=pts[i],q=pts[(i+1)%pts.length];if((p[1]<=y)!=(q[1]<=y))xs.push(p[0]+(y-p[1])*(q[0]-p[0])/(q[1]-p[1]))}xs.sort(function(a,b){return a-b});for(i=0;i+1<xs.length;i+=2)for(var x=Math.ceil(xs[i]);x<=xs[i+1];x++){var c=f(x,y);if(c)b.set(x,y,c)}}}
// puffs: list of [cx,cy,r]; lit as spheres, quantized
function puffs(b,L,p,o){o=o||{};var lx=o.lx===undefined?-.55:o.lx,ly=-.65,lz=.5,D=o.dither===undefined?.5:o.dither;
 var z=new Float32Array(W*H),v=new Float32Array(W*H);
 L.forEach(function(c){var r=c[2];for(var y=Math.max(0,Math.floor(c[1]-r));y<=Math.min(H-1,c[1]+r);y++)for(var x=Math.max(0,Math.floor(c[0]-r));x<=Math.min(W-1,c[0]+r);x++){
  var nx=(x-c[0])/r,ny=(y-c[1])/r,q=nx*nx+ny*ny;if(q>1)continue;var nz=Math.sqrt(1-q),h=(c[3]||0)+nz*r+.01;var i=y*W+x;if(h>z[i]){z[i]=h;var o1=nx*lx+ny*ly+nz*lz;if(c[4]){var P=c[4],px=clamp((x-P[0])/P[2],-1,1),py=clamp((y-P[1])/P[2],-1,1),pz=Math.sqrt(Math.max(0,1-px*px-py*py));o1=o1*.3+.7*(px*lx+py*ly+pz*lz)}v[i]=o1}}});
 for(var y=0;y<H;y++)for(var x=0;x<W;x++){var i=y*W+x;if(!z[i])continue;if(o.base&&y>o.base(x))continue;
  var t=.42+.5*v[i];if(o.shade)t+=o.shade(x,y);b.set(x,y,tone(typeof p=='function'?p(x,y):p,t,x,y,D))}}
var PARTE=false; // true si el .ase solo lleva las capas de una escena
function draw(name,f){for(var i=0;i<spr.layerCount;i++)if(spr.layer(i).name==name){var b=new Buf();f(b);spr.layer(i).cel(0).image.putImageData(b.d);console.log('layer '+name);return}if(!PARTE)console.log('NO LAYER '+name)}
