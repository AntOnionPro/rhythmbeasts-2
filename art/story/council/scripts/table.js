// Mesa baja con el mapa del río y la vela. Va delante de Kim y de Hana.
draw('mesa',function(b){var x,y,P=pal('b48a5c d8b480 f0dcac fff4d0');for(y=0;y<20;y++)for(x=y*-.7+16;x<96+y*.7;x++)b.set(x,8+y,ton(WOOD,.72-y/60+(noise(x/14,y/1.3,3)-.5)*.3,x|0,y,.3));beam(b,2,28,108,6,4,-.1);b.rect(8,34,7,14,WOOD[1]);b.rect(97,34,7,14,WOOD[1]);b.rect(8,34,2,14,WOOD[3]);b.rect(97,34,2,14,WOOD[3]);
 for(y=0;y<14;y++)for(x=28-y*.5;x<82+y*.5;x++)b.set(x,11+y,P[(y<1||y>12)?0:hash(x>>2,y>>1,5)>.8?1:2]);for(x=28;x<82;x++){var v=17+Math.sin(x/6)*2.4;b.rect(x,v,1,3,hex('5c94bc'))}b.rect(70,14,3,3,hex('cc4c50'));b.rect(38,20,3,3,hex('4c9444'));b.line(42,20,68,15,1,hex('8c3c34'));
 b.rect(88,8,9,3,hex('a86424'));b.rect(90,0,5,9,hex('fff4dc'));b.rect(93,0,2,9,hex('d8c4a4'));outline(b,INK)});
