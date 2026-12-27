// Cinco retratos de 52x52: el Lobo, el Panda, el dado del aleatorio, el Cerdo y el Águila.
var N=52,WO=pal('3d0f22 7a1a2a c23a2e f07a34'),RA=pal('1a1020 341a2c 5a2a34 8a4638'),PI=pal('10283a 1c4a5a 2f7a7c 63b8a0'),PA=pal('2c1840 5c2c68 a84c88 f0a0b8'),EA=pal('3a1c10 7a3c18 c47a2c f4c868');
// Solo lo que cabe en su cuadro.
function inside(b,left,o){for(var n in o)if(o[n].d)for(var y=0;y<N;y++)for(var x=left;x<left+N;x++)if(o[n].has(x,y)){var i=(y*W+x)*4;b.set(x,y,[o[n].d[i],o[n].d[i+1],o[n].d[i+2]])}}
function pig(b,left){inside(b,left,PIG(left-9,-3,{nh:[16,47],fh:[52,42],face:['rage','open']}))}
function panda(b,left){inside(b,left,PANDA(left-7,-3,{y:0,nf:[22,62],ff:[41,62],nh:[8,50],fh:[56,46],fs:-1,fo:1,st:[57,29,-84,68],face:['rage','open'],mouth:'smile'}))}
function eagle(b,left){inside(b,left,EAGLE(left-10,0,{y:0,h:-2,nf:[23,62],ff:[36,62],crest:1,face:['firm','calm'],nw:{c:[2,29],w:[8,46],b:72,a:100,l:30,L:16},fw:{c:[57,29],w:[54,45],b:106,a:80,l:27,L:15}}))}
draw('fondo',function(b){for(var k=0;k<5;k++)for(var y=0;y<N;y++)for(var x=0;x<N;x++){var d=Math.hypot((x-26)/34,(y-(k?26:30))/36);b.set(k*N+x,y,tone(k==2?RA:k==3?PI:k==1?PA:k?EA:WO,.95-d*.75+(k%3==0&&((x+y*2)>>3)%2?.05:0),x,y,.8))}});
draw('figura',function(b){for(var i=0;i<WOLF.length;i++)if(WOLF[i])b.set(i%N,(i/N)|0,hex(WOLF[i]));
 for(var k=1;k<5;k++)if(k==2)die(b,k*N+26,26,18);else if(k==3)pig(b,k*N);else if(k==1)panda(b,k*N);else eagle(b,k*N)});
spr.saveAs(OUT,true);
