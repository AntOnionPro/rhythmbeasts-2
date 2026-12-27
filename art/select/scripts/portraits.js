// Cinco retratos de 52x52: el Lobo, el Cerdo, la misma foto para los que faltan y, en el centro,
// el dado del aleatorio.
var N=52,WO=pal('3d0f22 7a1a2a c23a2e f07a34'),NO=pal('120d1f 1a142a 241c38 30264a'),RA=pal('1a1020 341a2c 5a2a34 8a4638'),PI=pal('10283a 1c4a5a 2f7a7c 63b8a0');
// Solo lo que cabe en su cuadro.
function pig(b,left){var o=PIG(left-9,-3,{nh:[16,47],fh:[52,42],face:['rage','open']});for(var n in o)for(var y=0;y<N;y++)for(var x=left;x<left+N;x++)if(o[n].has(x,y)){var i=(y*W+x)*4;b.set(x,y,[o[n].d[i],o[n].d[i+1],o[n].d[i+2]])}}
draw('fondo',function(b){for(var k=0;k<5;k++)for(var y=0;y<N;y++)for(var x=0;x<N;x++){var d=Math.hypot((x-26)/34,(y-(k?26:30))/36);b.set(k*N+x,y,tone(k==2?RA:k==3?PI:k?NO:WO,.95-d*.75+(k%3==0&&((x+y*2)>>3)%2?.05:0),x,y,.8))}});
draw('figura',function(b){for(var i=0;i<WOLF.length;i++)if(WOLF[i])b.set(i%N,(i/N)|0,hex(WOLF[i]));
 for(var k=1;k<5;k++)if(k==2)die(b,k*N+26,26,18);else if(k==3)pig(b,k*N);else question(b,k*N+26,8,.62)});
spr.saveAs(OUT,true);
