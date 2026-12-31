// Aros de fuego del último golpe de sus combos: tres tamaños, uno por fila, y 7 cuadros de 96x128. El
// golpe va hacia la derecha: el aro se ve de canto, echa lenguas hacia afuera y se rompe en brasas.
FX=0;FY=0;
[.5,.75,1].forEach(function(z,row){for(var f=0;f<7;f++){var t=(f+1)/7,g=1-Math.pow(1-t,2.6),ry=48*z*(.35+.65*g),rx=ry*.36,cx=40+t*10*z,cy=64,hot=1.25-f*.13,i;
 BACK=field();FRONT=BACK;SPARKS=[];
 if(f<6)flame(function(u){var a=u*Math.PI*2;return [cx+Math.cos(a)*rx,cy+Math.sin(a)*ry]},function(u){return (f<3?3.4:4.6-f*.6)*z*(.7+.3*Math.sin(u*25+f))+.6},function(u){return hot*(.8+.35*Math.sin(u*19+f*1.3)-(f>3&&hash(Math.floor(u*18),row,f)<(f-3)*.3?.9:0))},500);
 for(i=0;i<16;i++){var a=(i+hash(i,row,2)*.7)/16*Math.PI*2,k=Math.pow(Math.abs(Math.sin(a)),1.3),l=(4+17*hash(i,row,3))*z*k*(f<5?.5+g*.7:.4);if(f>5||hash(i,f,4)<t-.45)continue;
  (function(a,l,k){flame(function(u){return [cx+Math.cos(a)*rx-l*.5*u*u-Math.sin(u*4+i)*1.2*u,cy+Math.sin(a)*(ry+l*u)]},function(u){return (.9+2.7*k)*z*Math.pow(1-u,.8)+.3},function(u){return hot*(1-u*.66)},50)})(a,l,k)}
 for(i=0;i<9+f*2;i++){a=hash(i,row,5)*Math.PI*2;var d=1.1+hash(i,row,6)*.55*(.4+g);SPARKS.push([cx+Math.cos(a)*rx*d*1.5+4*t,cy+Math.sin(a)*ry*d-t*t*7,hash(i,row,7)*.8+t*.45])}
 var b=cook(FRONT,row*9+f);SPARKS.forEach(function(s){if(s[2]<1.12)b.rect(s[0],s[1],s[2]<.35?2:1,s[2]<.5?2:1,HOT[s[2]<.35?5:s[2]<.65?4:s[2]<.9?3:2])});
 spr.layer(0).cel(row*7+f).image.putImageData(b.d)}});
