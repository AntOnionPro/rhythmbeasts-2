// Signo de interrogacion con volumen y contorno: centro, arriba y tamano.
function question(b,cx,y0,k){var P=pal('3a3058 54487c 7466a0 9a8cc4 c4b8e4'),m={},r=13*k,t=4.6*k,cy=y0+r+t;
 function inside(x,y){var u=x-cx+.5,v=y-cy+.5,d=Math.hypot(u,v),a=Math.atan2(v,u);if(Math.abs(d-r)<=t&&!(a>Math.PI*.5&&a<Math.PI*.98))return 1;var s=cy+r-t;if(Math.abs(u)<=t&&v>=r-t&&y<cy+r+12*k)return 1;return Math.abs(u)<=t*1.1&&y>=cy+r+17*k&&y<cy+r+27*k}
 for(var y=0;y<H;y++)for(var x=Math.floor(cx-26);x<cx+26;x++){if(inside(x,y)){var n=(inside(x,y-1)?0:.28)+(inside(x-1,y)?0:.14)-(inside(x,y+1)?0:.25)-(inside(x+1,y)?0:.14);b.set(x,y,tone(P,.62+n-(y-y0)/(120*k),x,y,.4))}else if(inside(x-1,y)||inside(x+1,y)||inside(x,y-1)||inside(x,y+1))b.set(x,y,hex('0c0916'))}}
