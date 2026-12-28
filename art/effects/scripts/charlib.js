// closed Catmull-Rom outline; a point with a third value 1 is a sharp corner
function curve(P){var o=[],n=P.length;for(var i=0;i<n;i++){var a=P[(i+n-1)%n],b=P[i],c=P[(i+1)%n],d=P[(i+2)%n];if(b[2])a=b;if(c[2])d=c;for(var k=0;k<8;k++){var t=k/8,q=t*t,r=q*t;o.push([0,1].map(function(j){return .5*(2*b[j]+(c[j]-a[j])*t+(2*a[j]-5*b[j]+4*c[j]-d[j])*q+(3*b[j]-a[j]-3*c[j]+d[j])*r)}))}}return o}
var OX=0,OY=0,LINE=hex('1b2440');
function newMask(){return new Uint8Array(W*H)}
function mpoly(m,pts,v){poly({set:function(){}},pts.map(function(p){return [p[0]+OX,p[1]+OY]}),function(x,y){if(x>=0&&y>=0&&x<W&&y<H)m[y*W+x]=v===undefined?1:v;return null});return m}
function shape(P){return mpoly(newMask(),curve(P))}
// chain of tapered capsules: [x,y,r] ...
function limb(C){var m=newMask();for(var i=0;i+1<C.length;i++){var a=C[i],b=C[i+1],n=Math.ceil(Math.hypot(b[0]-a[0],b[1]-a[1])*2)+1;for(var k=0;k<=n;k++){var t=k/n,x=a[0]+(b[0]-a[0])*t+OX,y=a[1]+(b[1]-a[1])*t+OY,r=a[2]+(b[2]-a[2])*t;for(var v=Math.floor(-r);v<=r;v++)for(var u=Math.floor(-r);u<=r;u++)if(u*u+v*v<=r*r+.3){var px=Math.round(x+u),py=Math.round(y+v);if(px>=0&&py>=0&&px<W&&py<H)m[py*W+px]=1}}}return m}
function join(){var m=newMask();for(var a=0;a<arguments.length;a++)for(var i=0;i<m.length;i++)if(arguments[a][i])m[i]=1;return m}
function both(a,b){var m=newMask();for(var i=0;i<m.length;i++)m[i]=a[i]&&b[i]?1:0;return m}
function M(m,x,y){return x>=0&&y>=0&&x<W&&y<H&&m[y*W+x]}
// p: [shadow, base, light]; cel shading from the top left
function paint(b,m,p,o){o=o||{};var s=o.s===undefined?4:o.s,l=o.l===undefined?2:o.l,ref=o.ref||m;for(var y=0;y<H;y++)for(var x=0;x<W;x++)if(M(m,x,y)){var c=p[1];if(!M(ref,x+Math.round(s*.6),y+s)||!M(ref,x+s,y+1))c=p[0];else if(l&&(!M(ref,x-1,y-l)||!M(ref,x-l,y)))c=p[2];b.set(x,y,c)}
 if(o.line!==false)for(y=0;y<H;y++)for(x=0;x<W;x++)if(!M(m,x,y)&&(M(m,x+1,y)||M(m,x-1,y)||M(m,x,y+1)||M(m,x,y-1)))b.set(x,y,o.line||LINE)}
function stroke(b,P,w,c){for(var i=0;i+1<P.length;i++)b.line(P[i][0]+OX,P[i][1]+OY,P[i+1][0]+OX,P[i+1][1]+OY,w,c)}
function dot(b,x,y,c){b.set(x+OX,y+OY,c)}
