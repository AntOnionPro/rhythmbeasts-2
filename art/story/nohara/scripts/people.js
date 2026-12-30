// Los pandas de Nohara vistos desde arriba y de frente. Tres filas por personaje: abajo, arriba y de lado.
var LG=pal('2c6238 4c9444 84c458 c6ec8c'),CWD=40,CHT=48,WHO=[{},{apron:pal('b8506c e07c94 f8b4c4'),bow:1},{old:1},{scarf:pal('28568c 4080b8 7cb4dc'),apron:pal('9a6a34 cc9848 f0cc80')},{kid:1},{hat:1,apron:pal('4c7048 6c9860 98c080')}];
DX=0;DY=0;K=1;
draw('gente',function(B){WHO.forEach(function(w,n){for(var d=0;d<3;d++)for(var f=0;f<4;f++)one(B,w,d,f,f*CWD,(n*3+d)*CHT)});for(var f=0;f<4;f++)one(B,WHO[5],0,f,f*CWD,18*CHT,1)});
function one(B,w,d,f,ox,oy,sow){var bend=sow?[0,3,7,7][f]:0;if(sow)f=0;var s=w.kid?.6:.8,b=new Buf(),X=function(x){return ox+20+(x-20)*s},Y=function(y){return oy+45+(y-45)*s};ux=uy=vx=vy=function(v){return v};
 var st=f==1?1:f==3?-1:0,up=(f%2?-1:0)+bend,S=function(x,y,rx,ry,n,a){return sell([X(x),Y(y),rx*s,ry*s,n||2.1,a||0])};
 var ol=w.old?1:0;
 function ears(){solid(b,[S(d==2?13:10.5,9+up+ol,4,4)],FUR);solid(b,[S(d==2?26:29.5,9+up+ol,4,4)],FUR)}
 function legs(){if(d==2){solid(b,[S(16-st*4,42-(st>0?0:Math.abs(st)),4.4,3.6)],FURF);solid(b,[S(24+st*4,42-(st>0?Math.abs(st):0),4.4,3.6)],FUR)}
  else{solid(b,[S(14.5,42-(st>0?2:0),4.6,3.8)],FUR);solid(b,[S(25.5,42-(st<0?2:0),4.6,3.8)],FUR)}}
 function body(){solid(b,[S(20,33+up,d==2?10.5:11.5,9.5,2.3)],SNOW,{lift:.25});recolor(b,SNOW,FUR,function(x,y){return y<Y(30.5+up)&&y>Y(22)});
  if(w.apron&&d!=1)for(var y=Y(32+up);y<Y(41+up);y++)for(var x=X(d==2?17:13.5);x<=X(d==2?29:26.5);x++)if(b.has(x,y))b.set(x,y,w.apron[y<Y(34+up)?2:x>X(23)?0:1])}
 function arms(){if(d==2)solid(b,[S(19-st*4,33+up,3.6,5.4,2.1,st*.5)],FUR);else{solid(b,[S(8.8,33+up+st*1.6,3.5,5.6,2.1,.25)],FUR);solid(b,[S(31.2,33+up-st*1.6,3.5,5.6,2.1,-.25)],FUR)}}
 function head(){var hx=d==2?21:20,hy=18+up+ol;solid(b,[S(hx,hy,12.6,10,2.4)],SNOW,{lift:.34});if(d==1){if(w.scarf)cloth(hx,hy);return}
  var E=d==2?[[22,-1],[30,-1]]:[[14.6,-.6],[25.4,-.6]];E.forEach(function(q,i){var ex=Math.round(X(q[0])),ey=Math.round(Y(18+q[1]+up+ol)),r=w.kid?2:3;for(var y=-r;y<=r;y++)for(var x=-2;x<=2;x++)if(Math.abs(x)+Math.abs(y)<r+1)b.set(ex+x+(d==2?0:i?(y>1?1:0):(y>1?-1:0)),ey+y,FUR[1]);
   if(ol){b.set(ex-1,ey+1,IVORY);b.set(ex,ey,IVORY);b.set(ex+1,ey+1,IVORY)}else{b.set(ex,ey-1,IVORY);b.set(ex+(d==2?1:0),ey,IVORY);b.set(ex,ey,INKK)}});
  var nx=Math.round(X(d==2?28:20)),ny=Math.round(Y(21.5+up+ol));b.rect(nx-1,ny,3,1,INKK);b.set(nx,ny+1,INKK);b.set(nx-1,ny+2,INKK);b.set(nx+1,ny+2,INKK);
  b.rect(Math.round(X(d==2?18:11)),ny,2,1,BLUSH);if(d!=2)b.rect(Math.round(X(28)),ny,2,1,BLUSH);
  if(ol){[[d==2?21:13,0],[d==2?30:26,0]].forEach(function(q){var c=Math.round(X(q[0]));b.rect(c-1,ny-9,4,1,SNOW[1]);b.rect(c-2,ny-8,6,2,IVORY);b.rect(c-2,ny-6,6,1,SNOW[0])});for(var j=0;j<9;j++){var h=Math.round((9-j)*.4);b.rect(nx-h,ny+3+j,h*2+1,1,j%3==1?SNOW[1]:IVORY)}}
  if(w.bow){var q=[Math.round(X(d==2?14:29)),Math.round(Y(9+up))];b.rect(q[0]-3,q[1]-1,3,4,PINK[1]);b.rect(q[0]+1,q[1]-1,3,4,PINK[1]);b.rect(q[0]-2,q[1],2,2,PINK[2]);b.rect(q[0]+2,q[1],2,2,PINK[2]);b.rect(q[0],q[1],1,2,PINK[3])}
  if(w.scarf)cloth(hx,hy)}
 function cloth(hx,hy){var f=S(hx,hy,12.8,10.2,2.4);for(var y=Math.floor(Y(4));y<Y(d==1?20:13.4)+up;y++)for(var x=ox;x<ox+CWD;x++)if(f(x,y))b.set(x,y,w.scarf[(x+y*2)%7==0?2:y>Y(d==1?18:11.6)+up?0:1])}
 if(ol&&d!=1)for(var y=24;y<45;y++){b.set(ox+(d==2?34:35),oy+y,STRAW[1]);b.set(ox+(d==2?35:36),oy+y,STRAW[2]);if(y<27)b.set(ox+(d==2?33:34),oy+y,STRAW[2])}
 function hat(){var hx=X(d==2?21:20),top=Y(1+up),bot=Y(13+up);for(var y=Math.floor(top);y<=bot;y++){var t=(y-top)/(bot-top),h=1+t*13.5*s;for(var x=-h;x<=h;x++)b.set(Math.round(hx+x),y,y>bot-1?STRAW[1]:STRAW[clamp(Math.floor((.75-x/h*.4+((y+x)&1)*.08)*4),1,4)])}for(x=-14*s;x<=14*s;x++)b.set(Math.round(hx+x),Math.round(bot)+1,INKK)}
 ears();legs();if(d==1){arms();body();head()}else{body();arms();head();if(w.hat)hat()}
 if(sow){var hx=Math.round(X(20)),hy=Math.round(Y(bend>5?45:36+bend));b.rect(hx,hy-4,1,5,LG[1]);b.rect(hx-2,hy-5,2,2,LG[2]);b.rect(hx+1,hy-6,2,2,LG[3])}
 for(var i=0;i<b.d.length;i+=4)if(b.d[i+3]){B.d[i]=b.d[i];B.d[i+1]=b.d[i+1];B.d[i+2]=b.d[i+2];B.d[i+3]=255}}
