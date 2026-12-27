// Pasa un diseño a la cuadrícula del juego: promedia, realza bordes y limita la paleta.
var o=app.activeSprite,oi=o.layer(0).cel(0).image,OW=o.width,OH=o.height,D=oi.getImageData();
var X0=0,Y0=0,SW=OW,SH=OH;if(typeof PREP=='function')PREP();
var W=640,H=360,N=W*H,sx=SW/W,sy=SH/H,A=new Float32Array(N*3);
for(var y=0;y<H;y++)for(var x=0;x<W;x++){var r=0,g=0,b=0,w=0,x0=X0+x*sx,x1=x0+sx,y0=Y0+y*sy,y1=y0+sy;
 for(var v=Math.floor(y0);v<y1&&v<OH;v++){var wy=Math.min(v+1,y1)-Math.max(v,y0);for(var u=Math.floor(x0);u<x1&&u<OW;u++){var k=wy*(Math.min(u+1,x1)-Math.max(u,x0)),i=(v*OW+u)*4;r+=D[i]*k;g+=D[i+1]*k;b+=D[i+2]*k;w+=k}}
 var j=(y*W+x)*3;A[j]=r/w;A[j+1]=g/w;A[j+2]=b/w}
var B=new Float32Array(N*3);for(var y=0;y<H;y++)for(var x=0;x<W;x++)for(var c=0;c<3;c++){var s=0,n=0;for(var v=-1;v<2;v++)for(var u=-1;u<2;u++){var X=x+u,Y=y+v;if(X<0||Y<0||X>=W||Y>=H)continue;s+=A[(Y*W+X)*3+c];n++}var j=(y*W+x)*3+c;B[j]=Math.max(0,Math.min(255,((A[j]+(A[j]-s/n)*SHARP)-128)*CON+128))}
for(var i=0;i<N;i++){var j=i*3,m=B[j]*.3+B[j+1]*.55+B[j+2]*.15;for(var c=0;c<3;c++)B[j+c]=Math.max(0,Math.min(255,m+(B[j+c]-m)*SAT))}
if(typeof POST=='function')POST(B,W,H);
var pts=[];for(var i=0;i<N;i+=37)pts.push([B[i*3],B[i*3+1],B[i*3+2]]);
var C=[pts[0]],dm=pts.map(function(){return 1e9});function dist(p,q){var a=p[0]-q[0],b=p[1]-q[1],c=p[2]-q[2];var e=a-b,f=b-c;return a*a*.8+b*b*1.3+c*c*.6+(e*e+f*f)*.8}
while(C.length<K){var l=C[C.length-1],bi=0,bd=-1;for(var i=0;i<pts.length;i++){var d=dist(pts[i],l);if(d<dm[i])dm[i]=d;var q=dm[i]*(.3+.7*((i*7919%101)/101));if(q>bd){bd=q;bi=i}}C.push(pts[bi].slice())}
for(var it=0;it<7;it++){var s=C.map(function(){return[0,0,0,0]});for(var i=0;i<pts.length;i++){var b=0,bd=1e9;for(var k=0;k<K;k++){var d=dist(pts[i],C[k]);if(d<bd){bd=d;b=k}}var t=s[b];t[0]+=pts[i][0];t[1]+=pts[i][1];t[2]+=pts[i][2];t[3]++}for(var k=0;k<K;k++)if(s[k][3])C[k]=[s[k][0]/s[k][3],s[k][1]/s[k][3],s[k][2]/s[k][3]]}
var BY=[0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5],cache={},out=new Uint8Array(N*4);
for(var i=0;i<N;i++){var x=i%W,y=i/W|0,t=(BY[(y&3)*4+(x&3)]/16-.47)*DITH,p=[B[i*3]+t,B[i*3+1]+t,B[i*3+2]+t],key=(p[0]>>2)*4096+(p[1]>>2)*64+(p[2]>>2),b=cache[key];if(b===undefined){var bd=1e9;for(var k=0;k<K;k++){var d=dist(p,C[k]);if(d<bd){bd=d;b=k}}cache[key]=b}out[i*4]=Math.round(C[b][0]);out[i*4+1]=Math.round(C[b][1]);out[i*4+2]=Math.round(C[b][2]);out[i*4+3]=255}
app.open(TPL);var spr=app.activeSprite;spr.layer(0).cel(0).image.putImageData(out);spr.saveAs(OUT,true);
if(typeof FIN=="function")FIN(function(c){var bd=1e9,b=0;for(var k=0;k<K;k++){var d=dist(c,C[k]);if(d<bd){bd=d;b=k}}return C[b].map(Math.round)});
