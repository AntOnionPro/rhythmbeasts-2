// Mercado y adornos. Primera fila, puestos de 112x104 con la base en y=100: fruta, té, fideos, telas y flores.
// Segunda fila, con la base en y=164: fuente de bambú, bonsái, barriles, caja de fruta, cuatro cultivos y farol de papel. Abajo a la derecha, la llave.
var KD=.36,JB=pal('28468c 3c70b4 6ca4d8 a8d0f0'),CL={r:pal('8c2434 c8404c ec7468 fcb090'),w:pal('b8a090 dcccb8 f4ecdc ffffff'),b:JB,g:pal('1c5444 2c8060 54ac80 98d8a8'),p:pal('583080 8450b0 b084d8 dcbcf4'),o:pal('8c5420 c8843c ecb464 fcdca0')};
function bx(b,x,y,w,h,d,P,s){var i,j;for(j=0;j<h;j++)for(i=0;i<w;i++)b.set(x+i,y-h+j,ton(P,.62-i/w*.16-(j>h-3?.2:0)-(i%11<1?.22:0)+(noise((x+i)/3,(y+j)/9,s)-.5)*.3,x+i,y+j,.3));
 for(i=0;i<d;i++)for(j=0;j<h;j++)b.set(x+w+i,y-h+j-Math.round(i*.7),ton(P,.26-(j>h-3?.12:0)+(noise(i/2,(y+j)/5,s+1)-.5)*.2,x+w+i,y+j,.3));
 for(j=0;j<d*.7;j++)for(i=0;i<w;i++)b.set(x+i+Math.round(j/.7),y-h-1-j,ton(P,.88-(j<1?-.1:0)-(i%11<1?.12:0),x+i,j,.2))}
function orb(b,x,y,r,P){for(var j=-r;j<=r;j++)for(var i=-r;i<=r;i++)if(i*i+j*j<=r*r+.6)b.set(x+i,y+j,P[clamp(Math.floor((.62-(i+j*1.3)/r*.24)*P.length),0,P.length-1)])}
function awning(b,x0,y,w,A,B,scal){var d=26;for(var j=0;j<d;j++)for(var i=0;i<w;i++){var t=j/d,x=Math.round(x0+i+(1-t)*10),k=Math.floor(i/(w/8))%2,P=k?A:B;b.set(x,y+j,ton(P,.92-t*.42+Math.sin(i/w*12.5)*.05,x,y+j,.2))}
 for(i=0;i<w;i++){var h=5+Math.round(Math.abs(Math.sin((i/(w/8))*3.14159))*(scal?3:0));for(j=0;j<h;j++)b.set(x0+i,y+d+j,ton(Math.floor(i/(w/8))%2?A:B,.42-j*.05,x0+i,y+d+j,.2))}
 for(j=0;j<d+4;j++)for(i=0;i<10*(1-Math.min(j,d)/d)+1&&i<10;i++);}
function stall(b,n,A,B,goods,sign){var o=n*112,y=100;post(b,o+20,30,4,58,601);post(b,o+92,30,4,58,602);
 for(var j=58;j<76;j++)for(var i=24;i<92;i++)b.set(o+i,j,ton(WOOD,.14,o+i,j,.2));
 bx(b,o+10,y,78,22,14,WOOD,610+n);post(b,o+8,40,4,60,603);post(b,o+86,40,4,60,604);goods(b,o);awning(b,o+3,20,92,A,B,1);
 if(sign){b.rect(o+34,53,30,13,WOOD[1]);b.rect(o+35,54,28,11,WOOD[4]);sign(b,o+49,59)}
 [[4],[96]].forEach(function(q,k){if(k)return;b.rect(o+q[0]+1,52,1,4,INK);orb(b,o+q[0]+1,60,4,pal('a83028 e85838 fca060 ffe0a0'));b.rect(o+q[0]-1,64,5,2,WOOD[3])})}
draw('mercado',function(b){var x,y,i,k;
 stall(b,0,CL.r,CL.w,function(b,o){[['c83838 f07058 ffb098'],['e89028 fcc048 ffe898'],['50a040 88cc58 c8f090'],['8c50b0 b880d8 e4c0f8'],['e87098 fca0b8 ffd8e0']].forEach(function(c,i){bx(b,o+12+i*15,82,13,5,6,pal('6a4428 9c6c3c c89850 e8c478'),620+i);for(k=0;k<6;k++)orb(b,o+16+i*15+k%3*4,75-(k/3|0)*3,2,pal(c[0]))})});
 stall(b,1,CL.g,CL.w,function(b,o){[[18,'7cb0a8 b0dcd0 e4fcf0'],[36,'b86040 e08c60 fcc098'],[54,'5878b0 88a8dc c8dcfc'],[72,'c8b890 e8dcb8 fffbe8']].forEach(function(q){var P=pal(q[1]);orb(b,o+q[0]+2,73,5,P);b.rect(o+q[0]+7,71,3,2,P[1]);b.rect(o+q[0],67,5,1,P[2]);b.rect(o+q[0]+2,66,1,1,P[0])});for(k=0;k<3;k++)b.rect(o+26+k*18,75,4,3,CL.w[2])},function(b,x,y){orb(b,x-1,y,3,CL.g);b.rect(x+3,y-1,2,2,CL.g[1])});
 stall(b,2,CL.b,CL.w,function(b,o){[20,42,64].forEach(function(q,i){for(y=0;y<7;y++)for(x=-8+y*.6;x<=8-y*.6;x++)b.set(Math.round(o+q+x),70+y,ton(CL.r,.75-x/22-y*.05,x+9|0,y,.2));for(x=-6;x<=6;x++){b.set(o+q+x,70,hex('fce8a8'));b.set(o+q+x,69,hex(x%3?'f4cc78':'fff4c8'))}b.rect(o+q-3,68,3,2,hex('78b848'));b.rect(o+q+2,68,3,2,hex('f49ac0'));b.line(o+q+3,69,o+q+9,62,1,WOOD[4])})},function(b,x,y){for(i=0;i<3;i++)for(k=-7;k<8;k++)b.set(x+k,y-3+i*3+Math.round(Math.sin(k)*1),WOOD[1])});
 stall(b,3,CL.p,CL.o,function(b,o){['r','b','g','o','p','w'].forEach(function(c,i){for(k=0;k<2;k++){for(x=0;x<11;x++)for(y=0;y<4;y++)b.set(o+13+i*12+x+k*2,74-k*5+y,ton(CL[k?['b','o','p','r','w','g'][i]:c],.85-y*.2-x*.02,x,y,.15))}})});
 stall(b,4,CL.w,CL.r,function(b,o){[0,1,2,3,4].forEach(function(q){var X=o+19+q*15;for(y=0;y<7;y++)b.rect(X-4+(y>>2),71+y,9-(y>>2)*2,1,y<1?hex('e09468'):hex('b05c3c'));for(k=0;k<9;k++){var u=X+Math.round((hash(k,q,630)-.5)*13),v=69-Math.round(hash(k,q,631)*9);b.rect(u,v,1,71-v>0?71-v:1,LEAF[2])}for(k=0;k<9;k++){u=X+Math.round((hash(k,q,630)-.5)*13);v=69-Math.round(hash(k,q,631)*9);orb(b,u,v,1,[pal('f06890 ffb0c8'),pal('f8c040 fff0a0'),pal('a870e0 dcb8fc'),pal('f8f4e8 ffffff'),pal('e84848 fc9880')][q])}})});
 // Fuente de bambú (0-56)
 for(y=0;y<14;y++)for(x=-17;x<=17;x++){var q=x*x/289+(y-7)*(y-7)/60;if(y<7?q<1:Math.abs(x)<17-(y-7)*.4)b.set(24+x,146+y+4,ton(STONE,.62-x/50-(y>6?.12:0)+(noise(x/3,y/3,640)-.5)*.25,x+20,y,.3));if(x*x/200+(y-6)*(y-6)/18<1)b.set(24+x,149+y,ton(pal('28608c 3c80a8 58a4c0 a0dcec'),.5+(noise(x/4,y,641)-.5)*.6,x+20,y,.3))}
 for(y=118;y<164;y++)for(x=0;x<5;x++)b.set(44+x,y,ton(LEAF,(y%12<1)?.1:.92-x*.16,x,y,.2));for(i=0;i<26;i++)for(k=0;k<5;k++)b.set(46-i,126+Math.round(i*.5)+k,ton(LEAF,(i%9<1)?.1:.98-k*.18,i,k,.2));b.rect(19,139,3,4,LEAF[1]);
 for(i=0;i<7;i++)orb(b,[6,12,20,31,38,44,50][i],162-(i%2),2+i%2,STONE);
 // Bonsái (60-116)
 bx(b,68,164,34,4,8,WOOD,650);for(y=0;y<9;y++)for(x=-13+y*.4;x<=13-y*.4;x++)b.set(Math.round(88+x),151+y,ton(CL.g,.7-x/40-y*.05+(y<2?.2:0),x+20|0,y,.2));b.rect(77,150,23,2,hex('4c8c3c'));b.line(88,150,84,140,4,WOOD[2]);b.line(84,140,92,130,3,WOOD[3]);b.line(85,141,75,136,2,WOOD[2]);b.line(91,132,102,134,2,WOOD[2]);
 puffs(b,[[90,124,8,3],[82,127,6,2],[98,127,6,2],[73,134,6,1],[79,135,5,1],[103,133,6,1],[109,135,4,0]],pal('0c3034 164c40 24704c 3c9458 68b868'),{dither:.3,shade:function(x,y){return (noise(x/1.6,y/1.6,651)-.5)*.4}});
 // Barriles (120-164) y caja de fruta (168-210)
 [[131,164],[150,160]].forEach(function(q){for(y=0;y<22;y++){var r=8+Math.sin(y/22*3.14)*2;for(x=-r;x<=r;x++)b.set(Math.round(q[0]+x),q[1]-22+y,y==4||y==16?STONE[2]:ton(WOOD,.62-x/r*.34-((x+20|0)%4<1?.15:0),x+20|0,y,.2))}for(y=-3;y<=3;y++)for(x=-8;x<=8;x++)if(x*x/64+y*y/9<1)b.set(q[0]+x,q[1]-22+y,WOOD[y<0?4:3])});
 bx(b,170,164,26,12,10,pal('6a4428 9c6c3c c89850 e8c478'),660);for(k=0;k<14;k++)orb(b,176+k%5*5+(k/5|0)*2,150-(k/5|0)*3,2,pal('d86030 f49048 ffcc88'));
 // Cultivos (216-280): zanahoria, col, maíz y tomate
 function lf(x,y,a,l,c){leaf(b,x,y,a,l,LEAF[c],2)}
 b.rect(221,160,5,3,hex('f08030'));b.rect(222,159,3,1,hex('ffb060'));[-2.4,-1.9,-1.5,-1.1,-.6].forEach(function(a,i){lf(223,160,a,9,2+i%3)});
 puffs(b,[[239,157,6,0],[236,155,4,2],[242,155,4,2],[239,153,4,3]],pal('2c7048 48a058 84cc68 c4f098'),{dither:.3});
 b.rect(255,144,2,20,LEAF[2]);[-2.6,-.5,-2.2,-.9].forEach(function(a,i){lf(256,160-i*4,a,10,2+i%3)});b.rect(258,147,3,7,hex('fcd048'));b.rect(258,147,1,7,hex('fff0a0'));
 b.rect(271,147,1,17,WOOD[3]);puffs(b,[[271,156,6,0],[269,151,4,1],[273,150,4,1]],pal('1c5c3c 2c8040 48a448 78c858'),{dither:.3});[[268,154],[273,157],[272,150]].forEach(function(q){orb(b,q[0],q[1],1,pal('d03030 ff8060'))});
 // Farol de papel en poste (288-312)
 post(b,298,122,3,42,670);b.rect(298,121,12,2,WOOD[3]);b.rect(307,123,1,3,INK);for(y=-6;y<=6;y++)for(x=-5;x<=5;x++)if(x*x/25+y*y/42<1)b.set(307+x,132+y,y%3==0?hex('e88838'):hex(x<-1?'fff0a8':'fcc858'));b.rect(305,125,5,1,INK);b.rect(305,139,5,1,INK);
 // Llave (330-350)
 var GO=pal('6c3818 a86424 dc9c34 fcd058 fff4a8');for(y=-5;y<=5;y++)for(x=-5;x<=5;x++){var d=Math.hypot(x,y);if(d<5.3&&d>2.2)b.set(340+x,146+y,ton(GO,.72-(x+y)/16,x+9,y+9,.1))}b.rect(339,151,3,11,GO[3]);b.rect(341,151,1,11,GO[1]);b.rect(342,156,3,2,GO[2]);b.rect(342,160,4,2,GO[2]);
 outline(b,INK)});
