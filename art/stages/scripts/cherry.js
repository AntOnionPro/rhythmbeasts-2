function hash(x,y,s){var n=Math.imul(x|0,374761393)+Math.imul(y|0,668265263)+Math.imul(s|0,974634777);n=Math.imul(n^(n>>>13),1274126177);return ((n^(n>>>16))>>>0)/4294967296}
function sm(t){return t*t*(3-2*t)}
function noise(x,y,s){var a=Math.floor(x),b=Math.floor(y),u=sm(x-a),v=sm(y-b);var p=hash(a,b,s),q=hash(a+1,b,s),r=hash(a,b+1,s),t=hash(a+1,b+1,s);return p+(q-p)*u+(r-p)*v+(p-q-r+t)*u*v}
function fbm(x,y,s,o){var v=0,a=.5,n=0;for(var i=0;i<(o||4);i++){v+=a*noise(x,y,s+i*17);n+=a;a*=.5;x*=2;y*=2}return v/n}
// Colorea el boceto: cada zona tiene su rampa, y la luz sale del lápiz.
function hx(s){return s.split(' ').map(function(h){return[parseInt(h.substr(0,2),16),parseInt(h.substr(2,2),16),parseInt(h.substr(4,2),16)]})}
var R={sky:hx('4a3f86 8c78c4 d9a8d8 ffd9e0'),hill:hx('4c4a86 7b7cb4 a9a8d8 cfc8ea'),forest:hx('14403c 2d7a56 6cba76 b9e6a0'),bush:hx('123a36 20643f 4aa04c 9cd66a'),pink:hx('7a1f56 d4488c fb93bd ffd9e8'),trunk:hx('2a1624 5e3436 96603f c99160'),
tile:hx('151a3c 26477c 3f7fae 86c9d8'),wood:hx('2c1220 7a3428 b8602f eea85a'),deck:hx('341a20 8a4a2c c98444 f6c878'),inner:hx('3a1a26 a4562e efa84c ffe6a0'),garden:hx('1b4a40 4a9a58 94d078 e2f3b0'),shade:hx('101c2c 1f4038 3f6e48 7ca45c'),fence:hx('2a3018 74802c b8b848 ecec90'),stone:hx('232440 565a7c 8e94ae cdd4de'),ground:hx('2a3a30 5f8a44 9cc05a dcea9a'),path:hx('3c3a58 7a7a98 aeb0c2 e0e2e4'),paper:hx('8a2c1c f0803c ffd070 fff6c8'),pagoda:hx('5a3468 9a5088 cc86a8 f0c0cc')};
var Z=[];// [rampa, polígono, lineas]: con lineas solo se pinta lo oscuro
function z(r,p,l){Z.push([r,p,l||0]);}function box(a,b,c,d){return[[a,b],[c,b],[c,d],[a,d]]}
function two(r,p,l){z(r,p,l);z(r,p.map(function(q){return[1346-q[0],q[1]]}),l)}
z('hill',[[300,300],[420,215],[520,235],[640,250],[760,235],[850,185],[960,175],[1040,215],[1040,330],[300,330]]);
two('forest',[[90,0],[352,0],[362,60],[352,130],[376,190],[372,330],[90,330]]);
z('pagoda',[[1022,95],[1030,125],[1062,150],[1058,205],[985,205],[980,175],[985,150],[1012,125]],1);
two('bush',[[90,165],[190,170],[270,190],[345,250],[340,470],[90,560]]);
z('garden',box(540,295,806,620));z('pink',[[580,340],[640,315],[680,330],[740,310],[770,330],[770,385],[660,392],[585,392]]);
two('shade',box(230,468,540,612));z('garden',box(620,470,728,612));
two('ground',[[90,540],[250,560],[250,620],[673,600],[673,760],[90,760]]);
two('trunk',[[118,372],[150,362],[172,392],[205,366],[226,372],[176,440],[172,478],[190,520],[212,548],[108,552],[140,515],[136,462],[108,412]]);
two('pink',[[98,212],[150,180],[235,195],[290,235],[335,290],[335,345],[300,395],[240,385],[190,352],[150,372],[98,345]]);
two('inner',box(372,322,548,442));two('wood',box(372,322,392,442));two('wood',box(536,285,580,450));
two('wood',[[575,300],[610,300],[580,345],[575,345]],1);two('wood',box(388,395,545,440),1);
two('wood',box(290,330,374,440),1);two('wood',box(228,405,330,450),1);
z('wood',box(495,140,860,275),1);[[492,510],[592,612],[735,755],[838,858]].forEach(function(p){z('wood',box(p[0],148,p[1],275))});z('wood',box(492,138,856,158));z('wood',box(635,150,710,182));
two('wood',box(374,226,602,275),1);z('wood',box(372,272,975,302));
two('tile',[[372,284],[552,284],[552,322],[520,328],[380,326],[322,316],[350,302]]);
z('tile',[[525,45],[822,45],[832,85],[935,105],[928,135],[880,142],[470,142],[415,122],[418,98],[510,88]]);
z('deck',[[232,436],[1112,436],[1125,456],[1122,474],[222,474],[224,456]]);
two('wood',box(222,474,545,492));two('wood',box(246,474,264,606));two('wood',box(345,474,366,600));two('wood',box(512,474,532,606));two('wood',box(262,494,515,515),1);two('wood',[[532,474],[590,474],[540,520],[532,520]],1);
z('wood',box(722,470,775,540),1);z('wood',box(985,450,1022,605),1);
two('fence',box(530,545,620,606));two('fence',box(258,555,345,606),1);
two('stone',[[228,520],[250,545],[240,560],[242,600],[250,625],[205,625],[212,600],[216,560],[205,545]]);
two('stone',[[255,600],[285,580],[318,590],[322,622],[345,625],[340,636],[262,630]]);
z('forest',[[315,495],[350,480],[400,520],[405,600],[350,622],[322,600]]);z('fence',box(925,530,975,612));two('bush',box(110,400,205,520),1);
z('deck',[[428,535],[448,535],[450,605],[466,634],[425,638],[428,600],[414,560],[425,555]]);z('deck',[[476,532],[494,532],[496,590],[502,618],[468,620],[474,590]]);z('deck',[[868,530],[888,530],[890,590],[904,620],[860,626],[868,590]]);
two('wood',box(415,548,460,572),1);
[[236,656,40,13],[300,662,34,10],[362,683,32,10],[432,683,36,10],[496,662,34,12],[556,652,28,9],[604,648,24,8],[640,622,20,8],[735,712,44,15],[806,695,34,12],[868,690,34,14],[918,672,30,12],[976,656,30,11],[1032,656,32,11],[1086,656,22,10],[575,672,20,9]].forEach(function(e){var p=[];for(var i=0;i<14;i++)p.push([e[0]+Math.cos(i/7*Math.PI)*e[2],e[1]+Math.sin(i/7*Math.PI)*e[3]]);z('path',p)});
z('stone',[[1140,618],[1165,605],[1228,640],[1228,700],[1140,640]]);z('stone',[[1040,735],[1100,695],[1170,680],[1228,690],[1228,756],[1030,756]]);z('stone',[[160,640],[205,625],[235,640],[165,665]]);
z('forest',[[98,520],[130,560],[215,640],[230,700],[215,756],[98,756]],1);
[[355,350,9,16],[533,350,9,16],[812,350,9,16],[990,350,9,16],[911,169,8,15],[476,192,5,11],[871,190,5,11]].forEach(function(p){z('paper',box(p[0]-p[2],p[1]-p[3],p[0]+p[2],p[1]+p[3]))});
function PREP(){X0=98;SW=1130;SH=756;var n=OW*OH,id=new Uint8Array(n),soft=new Uint8Array(n),SOFT={hill:1,forest:1,bush:1,pink:1,ground:1,garden:1};
 for(var y=0;y<OH;y++)for(var x=670;x<677;x++){var j=(y*OW+x)*4,a=(y*OW+665)*4,b=(y*OW+681)*4,f=(x-665)/16;for(var q=0;q<3;q++)D[j+q]=D[a+q]*(1-f)+D[b+q]*f}
 Z.forEach(function(q,k){var P=q[1],y0=1e9,y1=0;P.forEach(function(p){y0=Math.min(y0,p[1]);y1=Math.max(y1,p[1])});for(var y=Math.max(0,Math.ceil(y0));y<Math.min(OH,y1);y++){var xs=[];for(var i=0;i<P.length;i++){var a=P[i],b=P[(i+1)%P.length];if((a[1]<=y)!=(b[1]<=y))xs.push(a[0]+(y-a[1])*(b[0]-a[0])/(b[1]-a[1]))}xs.sort(function(a,b){return a-b});for(i=0;i+1<xs.length;i+=2)for(var x=Math.max(0,Math.ceil(xs[i]));x<xs[i+1]&&x<OW;x++){if(q[2]){var j=(y*OW+x)*4;if(D[j+1]>186)continue}(SOFT[q[0]]&&!q[2]?soft:id)[y*OW+x]=k+1;if(SOFT[q[0]]&&!q[2])id[y*OW+x]=0}}});
 var branch=function(x,y){return x>600&&x<1062&&y<195&&!(y>45&&x<830&&false)};
 for(var y=0;y<OH;y++)for(var x=0;x<OW;x++){var i=y*OW+x,j=i*4,r=D[j],g=D[j+1],b=D[j+2],l=Math.max(0,Math.min(1,(r*.3+g*.55+b*.15-50)/182)),k=id[i],p,t;if(!k){var A=y>300&&x>555&&x<795?2:26,u=Math.round(x+(noise(x/9,y/9,3)+noise(x/28,y/28,5)-1)*A*1.5),v=Math.round(y+(noise(x/9,y/9,7)+noise(x/28,y/28,9)-1)*A*1.5);u=Math.max(0,Math.min(OW-1,u));v=Math.max(0,Math.min(OH-1,v));k=soft[v*OW+u]}if(!k&&y>540)k=soft[(y>620?y:640)*OW+673];if(!k&&y>300){var hb=x>540&&x<806?'garden':x>228&&x<1118&&y>474?'shade':'bush';for(var q=0;q<Z.length;q++)if(Z[q][0]==hb){k=q+1;break}}var nm=k?Z[k-1][0]:'';
  l=Math.pow(l,1.25);var rosy=r-g>11&&b>g-7&&r>140&&nm!='paper'&&nm!='pink';
  if(rosy){p=R.pink;t=.45+l*.55}
  else if(branch(x,y)&&l<.42&&(Math.abs(y-(150-(x-600)*.36))<44||x>900&&y<60)&&!k){p=R.trunk;t=l*1.6}
  else if(k){p=R[Z[k-1][0]];t=l;if(Z[k-1][2])t=l*1.25;
   var F=(fbm(x/46,y/34,21,3)-.5);
   if(nm=='forest')t=l*(.42+.22*y/330)+F*.35;else if(nm=='bush')t=l*.66+F*.6;else if(nm=='pink'){var c=x<673?[215,280]:[1130,270];if(x>560&&x<790)t=l*.8+F*.5;else t=l*(.98-.42*Math.max(0,(y-c[1]+60)/150))+F*.55-(1-l)*.25}
   else if(nm=='ground')t=l*(.5+.16*(y-560)/190)+F*.45;else if(nm=='garden')t=l*.74+F*.35;else if(nm=='hill')t=l*.75;else if(nm=='tile')t=l*.86+.02;else if(nm=='shade')t=l*.7;else if(nm=='deck')t=l*.9;else if(nm=='wood')t=l*.95;else if(nm=='trunk')t=l*.62}
  else{p=R.sky;t=Math.min(1,.18+y/330)*(.45+.55*l)}
  t=Math.max(0,Math.min(.9999,t))*(p.length-1);var a=p[Math.floor(t)],c=p[Math.floor(t)+1],f=t-Math.floor(t);for(var q=0;q<3;q++)D[j+q]=a[q]+(c[q]-a[q])*f}}
