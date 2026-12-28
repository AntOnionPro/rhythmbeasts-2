// Funciones comunes de los fondos. SX,SY: de dónde viene la luz.
function ton(p,t){return p[clamp(Math.floor(clamp(t,0,.999)*p.length),0,p.length-1)]}
function mask(P){var m=new Uint8Array(W*H);poly({set:function(){}},P,function(x,y){if(x>=0&&y>=0&&x<W&&y<H)m[y*W+x]=1;return null});return m}
function join(a,b){for(var i=0;i<a.length;i++)if(b[i])a[i]=1;return a}
function at(m,x,y){x=Math.round(x);y=Math.round(y);return x<0||y<0||x>=W||y>=H||m[y*W+x]>0}
function prof(P,x){for(var i=0;i+1<P.length;i++)if(x>=P[i][0]&&x<P[i+1][0])return P[i][1]+(P[i+1][1]-P[i][1])*(x-P[i][0])/(P[i+1][0]-P[i][0]);return 999}
// Borde irregular: mueve los puntos de una línea con ruido.
function rough(P,s,a){var o=[];for(var i=0;i<P.length;i++){var p=P[i],q=P[(i+1)%P.length],n=Math.max(1,Math.round(Math.hypot(q[0]-p[0],q[1]-p[1])/5));for(var k=0;k<n;k++){var x=p[0]+(q[0]-p[0])*k/n,y=p[1]+(q[1]-p[1])*k/n;o.push([x+(noise(x/6,y/6,s)-.5)*a*2,y+(noise(x/6,y/6,s+3)-.5)*a*2])}}return o}
// Quita puntos sueltos: cada mancha de color queda como hecha a mano.
function clean(b,times){for(var k=0;k<(times||1);k++){var src=new Uint8Array(b.d);for(var y=0;y<H;y++)for(var x=0;x<W;x++){var i=(y*W+x)*4;if(!src[i+3])continue;var c=(src[i]<<16)|(src[i+1]<<8)|src[i+2],same=0,cnt={},best=-1,bn=0;
 for(var v=-1;v<2;v++)for(var u=-1;u<2;u++){if(!u&&!v)continue;var X=x+u,Y=y+v;if(X<0||Y<0||X>=W||Y>=H)continue;var j=(Y*W+X)*4;if(!src[j+3])continue;var q=(src[j]<<16)|(src[j+1]<<8)|src[j+2];if(q==c)same++;else{cnt[q]=(cnt[q]||0)+1;if(cnt[q]>bn){bn=cnt[q];best=q}}}
 if(same<2&&bn>2)b.set(x,y,[best>>16&255,best>>8&255,best&255])}}}

// Cada torre de nubes tiene su propia luz, además de la de cada copo.
function towers(b,D,s,p,rmin,rmax){var z=new Float32Array(W*H),t=new Float32Array(W*H),dir=function(x,y){var ax=SX-x,ay=SY-26-y,l=Math.hypot(ax,ay)||1;return [ax/l,ay/l]};
 D.forEach(function(d,k){var cx=d[0],top=d[1],w=d[2],h=HOR-top,n=Math.round(w*h/(rmax*4.2)),dd=dir(cx,HOR-h*.4);for(var i=0;i<n;i++){var a=(hash(i,1,s+k)*2-1),f=Math.sqrt(1-a*a),yy=hash(i,2,s+k),px=cx+a*w,py=HOR-yy*yy*h*f*.98,R=(rmin+(rmax-rmin)*hash(i,3,s+k))*(1.15-yy*.45);
  for(var y=Math.max(0,Math.floor(py-R));y<=Math.min(HOR-1,py+R);y++)for(var x=Math.max(0,Math.floor(px-R));x<=Math.min(W-1,px+R);x++){var jx=x+(noise(x/2.5,y/2.5,s)-.5)*3.4,jy=y+(noise(x/2.5,y/2.5,s+1)-.5)*3.4,u=(jx-px)/R,v=(jy-py)/R,q=u*u+v*v;if(q>1)continue;var j=y*W+x,hh=k*40+(yy<.5?py:HOR+top-py)*.4+Math.sqrt(1-q)*R;if(hh>z[j]){z[j]=hh;
   var mx=(x-cx)/w,my=(y-(HOR-h*.45))/(h*.6);t[j]=.36+(u*dd[0]+v*dd[1])*.17+(mx*dd[0]+my*-.75)*.34}}}});
 for(var y=0;y<HOR;y++)for(var x=0;x<W;x++){var i=y*W+x;if(!z[i])continue;var near=clamp(1-Math.abs(x-SX)/340,0,1),sd=x<SX?1:-1,e=!z[i-W]||!z[i+sd]?.42:!z[i-2*W]||!z[i+2*sd]?.2:0;
  b.set(x,y,ton(p,t[i]*(.7+near*.4)+e*(.3+near*.8)+(fbm(x/6,y/4,s+5,3)-.5)*.24-clamp((y-HOR+16)/16,0,1)*.12))}clean(b,2)}
// Roca en vetas; se enciende por el lado que mira a la luz.
function rock(b,m,p,s,o){o=o||{};var lx=o.lx||SX,ly=o.ly||SY,sx=o.sx||4,sy=o.sy||13,D=o.depth||9;for(var y=0;y<H;y++)for(var x=0;x<W;x++){if(!m[y*W+x])continue;
  var ax=lx-x,ay=ly-y,al=Math.hypot(ax,ay)||1;ax/=al;ay/=al;var d=D;for(var k=1;k<D;k++)if(!at(m,x+ax*k,y+ay*k)){d=k;break}
  var w=(noise(x/11,y/11,s+4)-.5)*9,n=fbm((x+w+y*(o.lean||0))/sx,(y+w*.6)/sy,s,3),t=(o.base===undefined?.16:o.base)+(n-.5)*(o.amp||.75);
  var g=(1-(d-1)/(D-1))*(.35+n*.95)*(o.rim===undefined?.75:o.rim)*(o.fall?o.fall(x,y):1);if(Math.abs(n-.5)<.018)t-=.16;
  b.set(x,y,ton(p,t+(d<D?g:0)))}
 clean(b,1)}
function runs(x,s){var i=Math.floor(x),f=sm(x-i);return hash(i,s,21)*(1-f)+hash(i+1,s,21)*f}
