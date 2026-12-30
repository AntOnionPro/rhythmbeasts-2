// Lo que reciben, en grande: el bastón y los dos abanicos. Casillas de 130x130.
var Z=1.75,CX=0;ux=function(x){return (x-CX)/Z};uy=function(y){return y/Z};vx=function(x){return x*Z+CX};vy=function(y){return y*Z};
draw('objetos',function(b){staff(b,[37,38,-52,70]);CX=130;fan(b,33,50,29,-122,.9);fan(b,43,54,29,-66,.9);[[33,50],[43,54]].forEach(function(q){solid(b,[sell([q[0],q[1],3,3,2])],pal('a86424 dc9c34 fcd058'))})});
