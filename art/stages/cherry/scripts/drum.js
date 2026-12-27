var R,BK=pal('24121f 3b1d2c 5a2f3b 7f4a4c a56a5e'),BL=pal('7c1f5c a8327a cf4f97 ea78b2 f9a5cb ffcfe0 fff0f4'),G=pal('1b4a45 27664a 3f8f4c 6cba50 a5de5c ddf58e'),WD=pal('4a2236 7d3440 b0503f dc7c4c f8b06c ffd9a0'),WR=pal('1f3f73 285a8c 3479a5 4e9dbd 7cc0d2 b5e0e4'),PK=pal('b2558f d983b4 f5b3d3');
function wood(b,x0,y0,x1,y1,w0,w1,bend,p){p=p||BK;var n=Math.ceil(Math.hypot(x1-x0,y1-y0)*2);for(var i=0;i<=n;i++){var t=i/n,x=x0+(x1-x0)*t+Math.sin(t*Math.PI)*bend,y=y0+(y1-y0)*t,w=w0+(w1-w0)*t;for(var a=-w;a<=w;a+=.5)b.set(x+a,y,tone(p,.55-a/w*.5+(noise((x+a)/2,y/6,7)-.5)*.5,Math.round(x+a),Math.round(y),.5))}}
// Tambor: quieto, golpeado y rebotando.
function taiko(b,cx,by,g){var cy=by-18;[[-13,1],[13,-1]].forEach(function(p){wood(b,cx+p[0],by,cx+p[0]*.5,by-16,2.5,2.5,0,WD.slice(0,4))});b.rect(cx-17,by-2,34,3,WD[1]);b.rect(cx-17,by-2,34,1,WD[3]);
 for(var y=-18;y<=18;y++)for(var x=-18;x<=18;x++){var r=Math.hypot(x,y*1.06)-g;if(r>15.6)continue;var c;if(r>14.6)c=hex('4a1030');else if(r>11.4)c=tone(pal('8f1a30 c4304a e8586a ff8a8a'),.6-x/40-y/34,x+20,y+20,.4);else if(r>10.6)c=hex('7d3440');else{c=tone(pal('e6cfc0 fbe9d2 fffaf0'),.7-x/40-y/30,x+20,y+20,.4)}b.set(cx+x,cy+y,c)}
 for(var i=0;i<12;i++){var a=i*Math.PI/6;b.set(cx+Math.cos(a)*13,cy+Math.sin(a)*12.3,hex('ffd25a'))}
 // Flor de cerezo en el parche.
 for(i=0;i<5;i++){a=-Math.PI/2+i*Math.PI*.4;var fx=cx+Math.cos(a)*4.6,fy=cy+Math.sin(a)*4.6;for(y=-2;y<=2;y++)for(x=-2;x<=2;x++)if(x*x+y*y<=5)b.set(Math.round(fx+x),Math.round(fy+y),y<0?BL[4]:BL[3])}b.rect(cx-1,cy-1,3,3,hex('ffd25a'))}
[0,2,-1].forEach(function(g,f){var b=new Buf();taiko(b,24,40,g);spr.layer(0).cel(f).image.putImageData(b.d)});spr.saveAs(OUT,true);
