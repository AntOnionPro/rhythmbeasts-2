// Puerta de papel, con el papel algo transparente para que se vea la sombra de quien toca.
draw('puerta',function(b){for(var y=0;y<H;y++)for(var x=0;x<W;x++){var e=x<4||x>W-5||y<4||y>H-34,g=(x-4)%23<2||(y-4)%26<2;if(y>H-34||e||g)b.set(x,y,ton(WOOD,.5+(noise(x/6,y/2,51)-.5)*.35+(y>H-34&&y<H-31?.2:0)-(g&&!e?.05:0),x,y,.25));else{b.set(x,y,hex('fff2d4'));b.d[(y*W+x)*4+3]=165}}
 b.rect(8,66,3,12,INK)});
