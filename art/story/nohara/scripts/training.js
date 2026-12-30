// Pandas que practican un arte marcial. Casillas de 56x52, con los pies en y=47. Primera fila: alumno, con cinta roja; segunda: la maestra Sugi.
// Posturas: guardia, puño derecho, puño izquierdo, agachada, patada derecha, patada izquierda, brazos en alto y saludo.
var RD=pal('7c1c28 c03038 ec6458'),NG=pal('241c34 443858 6c5c84'),CW=56;DX=0;DY=0;K=1;
// py: cuánto baja el cuerpo; hd y ha: manos derecha e izquierda; ld y la: pies
var PS=[{py:2,hd:[8,3],ha:[-8,3],ld:[8,0],la:[-8,0]},{py:2,hd:[19,-3],ha:[-8,3],ld:[9,0],la:[-8,0],tx:2},{py:2,hd:[8,3],ha:[-19,-3],ld:[8,0],la:[-9,0],tx:-2},{py:6,hd:[10,-2],ha:[-10,-2],ld:[11,0],la:[-11,0]},
 {py:0,hd:[6,-4],ha:[-11,0],ld:[19,-12],la:[-3,0],tx:-3},{py:0,hd:[11,0],ha:[-6,-4],ld:[3,0],la:[-19,-12],tx:3},{py:0,hd:[9,-22],ha:[-9,-22],ld:[6,0],la:[-6,0]},{py:4,hd:[2,-1],ha:[-2,-1],ld:[5,0],la:[-5,0],bow:3}];
draw('entrenan',function(B){for(var m=0;m<2;m++)PS.forEach(function(p,f){var b=new Buf(),cx=f*CW+28,by=m*52+47,t=p.tx||0;ux=uy=vx=vy=function(v){return v};
 var S=function(x,y,rx,ry,n,a){return sell([cx+x,by+y,rx,ry,n||2.1,a||0])},py=p.py;
 function limb(x0,y0,x1,y1,r){for(var i=0;i<=5;i++){var k=i/5;solid(b,[S(x0+(x1-x0)*k,y0+(y1-y0)*k,r,r)],FUR)}}
 [[-1],[1]].forEach(function(q){solid(b,[S(t+q[0]*7.6,-28+py+(p.bow||0),3.2,3.2)],FUR)});
 limb(4,-7+py*.6,p.ld[0],-3+p.ld[1],3.3);limb(-4,-7+py*.6,p.la[0],-3+p.la[1],3.3);
 solid(b,[S(t*.6,-10+py,9,7.4,2.3)],SNOW,{lift:.25});recolor(b,SNOW,FUR,function(x,y){return y<by-12+py&&y>by-20+py&&Math.abs(x-cx-t*.6)<10});
 var C=m?NG:RD;for(var x=-8;x<=8;x++)for(var y=0;y<2;y++)if(b.has(Math.round(cx+t*.6+x),by-7+py+y))b.set(Math.round(cx+t*.6+x),by-7+py+y,C[y?0:1]);b.rect(Math.round(cx+t*.6)-1,by-6+py,2,4,C[1]);
 if(p.hd[1]>-20){limb(6+t*.6,-14+py,p.hd[0],-11+py+p.hd[1],2.7);limb(-6+t*.6,-14+py,p.ha[0],-11+py+p.ha[1],2.7)}
 var hy=-22+py+(p.bow||0);solid(b,[S(t,hy,10,8,2.4)],SNOW,{lift:.34});
 if(p.hd[1]<=-20){limb(8,-15+py,p.hd[0]+1,-11+p.hd[1],2.7);limb(-8,-15+py,p.ha[0]-1,-11+p.ha[1],2.7)}
 var o=Math.round(cx+t),e=Math.round(by+hy);[-4,4].forEach(function(q){for(var y=-2;y<=2;y++)for(var x=-2;x<=2;x++)if(Math.abs(x)+Math.abs(y)<4)b.set(o+q+x,e+y,FUR[1]);if(m||p.bow){b.rect(o+q-1,e,3,1,IVORY)}else{b.set(o+q,e-1,IVORY);b.set(o+q,e,INKK)}});
 b.rect(o-1,e+3,3,1,INKK);b.set(o,e+4,INKK);b.rect(o-8,e+3,2,1,BLUSH);b.rect(o+7,e+3,2,1,BLUSH);
 if(!m){for(x=-9;x<=9;x++)for(y=0;y<2;y++)if(b.has(o+x,e-5+y))b.set(o+x,e-5+y,RD[y?0:1]);b.rect(o+9,e-5,4,2,RD[1]);b.rect(o+10,e-3,2,3,RD[0])}
 else{b.rect(o-6,e-4,4,2,IVORY);b.rect(o+3,e-4,4,2,IVORY);solid(b,[S(t,hy-9,3.4,3)],SNOW,{lift:.5});b.rect(o-1,e-8,3,1,RD[1])}
 for(var i=0;i<b.d.length;i+=4)if(b.d[i+3]){B.d[i]=b.d[i];B.d[i+1]=b.d[i+1];B.d[i+2]=b.d[i+2];B.d[i+3]=255}})});
