// Espacio de 960x360: solo la luna. El cielo lo hace night.py.
draw('luna',function(b){var p=pal('14141c 2c2c3c 54546c 8c8c9c c4c0c4 f0ece4');for(var y=-26;y<=26;y++)for(var x=-26;x<=26;x++){var q=(x*x+y*y)/676;if(q>1)continue;var z=Math.sqrt(1-q),t=(-x/26*.7-y/26*.4+z*.35)*.9+.18+(fbm(x/7,y/7,3,3)-.5)*.5;[[-8,-6,7],[6,4,5],[-2,12,4],[10,-12,4],[-15,6,3]].forEach(function(c){var d=Math.hypot(x-c[0],y-c[1]);if(d<c[2])t-=.16;else if(d<c[2]+1.4)t+=.12});b.set(480+x,180+y,tone(p,t,x,y,.5))}});
spr.saveAs(OUT,true);console.log('listo');
