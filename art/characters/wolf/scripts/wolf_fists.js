// Puños al rojo vivo: va encima del lobo. El puño es naranja y el color se apaga por el brazo,
// cada vez más transparente, así que sirve para cualquier color de pelo.
var LAYERS='cola brazo-lejano pierna-lejana torso melena pierna-cercana cabeza cara brazo-cercano'.split(' ');
var GLOW=14,STEPS=7,TOP=hex('ffe27a'),HOT=hex('ff9a30'),LOW=hex('f0501c'),COLD=hex('d02818');
F.forEach(function(p,f){var o=render(p),b=new Buf(),owner=new Array(W*H),fists={},i;
 LAYERS.forEach(function(n){var d=o[n].d;for(i=0;i<W*H;i++)if(d[i*4+3])owner[i]=n});
 ['brazo-lejano','brazo-cercano'].forEach(function(n){var d=o[n].d,at=function(i){return [d[i*4],d[i*4+1],d[i*4+2]]},list=[],m=newMask();
  for(i=0;i<W*H;i++)if(d[i*4+3]&&(same(at(i),C.w)||same(at(i),C.v))){list.push([i%W,(i/W)|0]);m[i]=1}
  for(i=0;i<W*H;i++){if(owner[i]!=n)continue;var x=i%W,y=(i/W)|0,c,a;
   if(m[i]){c=same(at(i),C.v)?LOW:M(m,x,y-1)?HOT:TOP;a=1}
   else{var near=1e9;list.forEach(function(q){near=Math.min(near,Math.hypot(q[0]-x,q[1]-y))});if(near>=GLOW)continue;
    var k=Math.ceil((1-near/GLOW)*STEPS)/STEPS;c=k>.6?LOW:COLD;a=.85*k}
   b.set(x,y,c);b.d[i*4+3]=Math.round(a*255)}});
 spr.layer(0).cel(f).image.putImageData(b.d)});
