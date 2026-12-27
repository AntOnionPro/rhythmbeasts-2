// Dado dorado del aleatorio, visto desde una esquina: centro y largo de la arista.
function die(b,cx,cy,s){var P=pal('3a1d22 6e3a26 a8652c dc9a3a f7cc62 fff0b0'),k=.87*s,h=s/2,m={},
 F=[[cx,cy-s,k,h,-k,h,.86,[[.5,.5],[.24,.24],[.76,.76],[.24,.76],[.76,.24]]],[cx-k,cy-h,k,h,0,s,.62,[[.26,.26],[.5,.5],[.74,.74]]],[cx,cy,k,-h,0,s,.38,[[.3,.7],[.7,.3]]]];
 function face(x,y){for(var i=0;i<3;i++){var f=F[i],u=x-f[0],v=y-f[1],d=f[2]*f[5]-f[3]*f[4],p=(u*f[5]-v*f[4])/d,q=(v*f[2]-u*f[3])/d;if(p>=0&&p<1&&q>=0&&q<1)return [f,p,q]}}
 for(var y=Math.floor(cy-s-2);y<=cy+s+2;y++)for(var x=Math.floor(cx-k-2);x<=cx+k+2;x++){var g=face(x,y);if(!g){if(face(x-1,y)||face(x+1,y)||face(x,y-1)||face(x,y+1))b.set(x,y,hex('0c0916'));continue}
  var dot=g[0][7].some(function(o){return Math.hypot(g[1]-o[0],g[2]-o[1])<.125}),e=Math.min(g[1],g[2])*s<1.4?.16:0;b.set(x,y,dot?hex('241226'):tone(P,g[0][6]+e-(g[1]+g[2]-1)*.08,x,y,.5))}}
