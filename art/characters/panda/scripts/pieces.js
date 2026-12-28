// Piezas comunes: cuerpos con contorno, áreas y dibujos por filas.
// K es el tamaño: se dibuja en las medidas de siempre y cada píxel se calcula ya reducido.
var DX=24,DY=24,K=.87,LN=hex('171326');
function ux(x){return (x-DX-31)/K+31}
function uy(y){return (y-DY-62)/K+62}
function vx(x){return (x-31)*K+31+DX}
function vy(y){return (y-62)*K+62+DY}
function mask(){return new Uint8Array(W*H)}
function at(m,x,y){return x>=0&&y>=0&&x<W&&y<H&&m[y*W+x]}
function rotp(p,a,c){var s=Math.sin(a),k=Math.cos(a),x=p[0]-c[0],y=p[1]-c[1];return [c[0]+x*k-y*s,c[1]+x*s+y*k]}
// Cuerpos: superelipse [cx,cy,rx,ry,exponente,giro].
function boxed(f,x0,y0,x1,y1){f.box=[x0,y0,x1,y1];return f}
function sell(p){var R=Math.hypot(p[2],p[3])+1;return boxed(function(x,y){var q=rotp([x,y],-(p[5]||0),p),u=(q[0]-p[0])/p[2],v=(q[1]-p[1])/p[3],n=p[4]||2,d=Math.pow(Math.abs(u),n)+Math.pow(Math.abs(v),n);return d>1?null:[u,v,Math.sqrt(Math.max(0,1-u*u*.8-v*v*.8))*Math.min(p[2],p[3])]},p[0]-R,p[1]-R,p[0]+R,p[1]+R)}
// Pinta varios cuerpos unidos con un solo contorno. Los tonos van por zonas, sin tramado.
function solid(b,L,p,o){o=o||{};var m=mask(),X0=W,Y0=H,X1=0,Y1=0;L.forEach(function(f){var q=f.box;X0=Math.min(X0,vx(q[0]));Y0=Math.min(Y0,vy(q[1]));X1=Math.max(X1,vx(q[2]));Y1=Math.max(Y1,vy(q[3]))});X0=Math.max(0,Math.floor(X0));Y0=Math.max(0,Math.floor(Y0));X1=Math.min(W-1,X1);Y1=Math.min(H-1,Y1);for(var y=Y0;y<=Y1;y++)for(var x=X0;x<=X1;x++){var best=null;for(var j=0;j<L.length;j++){var h=L[j](ux(x),uy(y));if(h&&(!best||h[2]>best[2]))best=h}if(!best)continue;m[y*W+x]=1;
  var l=-best[0]*.3-best[1]*.78+.12+(o.lift||0),n=p.length,i=n==5?(l>.74?4:l>.38?3:l>-.22?2:l>-.62?1:0):n==4?(l>.6?3:l>.05?2:l>-.45?1:0):(l>.4?2:l>-.2?1:0);b.set(x,y,p[i])}
 nubs(b,m);if(o.line!==0)rim(b,m,o.over);return m}
// Quita los píxeles sueltos que dejan los círculos en sus extremos.
function nubs(b,m){for(var y=1;y<H-1;y++)for(var x=1;x<W-1;x++)if(at(m,x,y)&&at(m,x+1,y)+at(m,x-1,y)+at(m,x,y+1)+at(m,x,y-1)<2){m[y*W+x]=0;b.erase(x,y)}}
function rim(b,m,over){for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(!at(m,x,y)&&(at(m,x+1,y)||at(m,x-1,y)||at(m,x,y+1)||at(m,x,y-1))&&!(over&&at(over,x,y)))b.set(x,y,LN)}
function area(b,pts,c,line){var m=mask(),P=pts.map(function(p){return [vx(p[0]),vy(p[1])]});poly({set:function(x,y){if(x>=0&&y>=0&&x<W&&y<H)m[y*W+x]=1}},P,function(){return 1});for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(m[y*W+x])b.set(x,y,typeof c=='function'?c(ux(x),uy(y)):c);if(line!==0)rim(b,m);return m}
function px(b,x,y,rows,C,flip){rows.forEach(function(r,j){for(var i=0;i<r.length;i++){var c=C[r[i]];if(c)b.set(Math.round(vx(x))+(flip?r.length-1-i:i),Math.round(vy(y))+j,c)}})}
