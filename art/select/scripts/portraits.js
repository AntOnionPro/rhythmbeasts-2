// Cuatro retratos de 52x52: el Lobo y las siluetas de los que faltan.
var N=52,BG=[['3d0f22 7a1a2a c23a2e f07a34'],['3a2552 6a3a7a b0609a eaa0c0'],['3a2a1a 7a4a1c c08028 f0c050'],['16264a 285a8c 4e9dbd a0dce8']].map(function(p){return pal(p[0])}),SH=hex('120d1f'),SI=hex('241c38'),RM=hex('6b5a86');
function el(m,ox,cx,cy,rx,ry){for(var y=0;y<N;y++)for(var x=0;x<N;x++){var u=(x-cx)/rx,v=(y-cy)/ry;if(u*u+v*v<=1)m[y*N+x]=1}}
function tri(m,p){poly({set:function(){}},p,function(x,y){if(x>=0&&y>=0&&x<N&&y<N)m[y*N+x]=1;return null})}
var S=[null,function(m){el(m,0,13,13,7,7);el(m,0,39,13,7,7);el(m,0,26,26,19,17);el(m,0,26,54,24,14)},
 function(m){tri(m,[[8,4],[21,12],[11,23]]);tri(m,[[44,4],[31,12],[41,23]]);el(m,0,26,26,17,16);el(m,0,26,54,23,14)},
 function(m){el(m,0,24,22,14,14);tri(m,[[34,14],[50,24],[45,31],[43,27],[34,29]]);tri(m,[[12,12],[2,8],[8,16],[1,18],[9,22],[2,28],[13,28]]);tri(m,[[14,28],[34,28],[46,52],[4,52]])}];
draw('fondo',function(b){for(var k=0;k<4;k++)for(var y=0;y<N;y++)for(var x=0;x<N;x++){var d=Math.hypot((x-26)/34,(y-30)/36);b.set(k*N+x,y,tone(BG[k],(k?.6:.95)-d*.75+(((x+y*2)>>3)%2?.05:0),x,y,.8))}});
draw('figura',function(b){for(var i=0;i<WOLF.length;i++)if(WOLF[i])b.set(i%N,(i/N)|0,hex(WOLF[i]));
 for(var k=1;k<4;k++){var m=new Uint8Array(N*N);S[k](m);for(var y=0;y<N;y++)for(var x=0;x<N;x++)if(m[y*N+x]){var e=!(y&&m[(y-1)*N+x])||!(x&&m[y*N+x-1]);b.set(k*N+x,y,e?RM:y>34?SH:SI)}
  ['.wwww.','ww..ww','....ww','...ww.','..ww..','..ww..','......','..ww..','..ww..'].forEach(function(r,j){for(var i=0;i<6;i++)if(r[i]=='w')for(var q=0;q<4;q++)b.set(k*N+20+i*2+(q&1),18+j*2+(q>>1),k==3?hex('8a7aa8'):hex('8a7aa8'))})}});
spr.saveAs(OUT,true);
