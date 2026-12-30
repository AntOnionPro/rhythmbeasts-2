// Lo que distingue a la maestra Sugi: chongo blanco con pasador rojo, cejas blancas pobladas y cinta oscura.
var NIGHT=pal('241c34 443858 6c5c84 9484ac'),PINS=pal('8c2434 d04450 f49088');
function sugi(p){var fx=p.fx;return mix(p,{belt:1,fx:function(b){
 var t=(p.t||0)*Math.PI/180,c=rotp([36,21],t,HIP);c=[c[0]+(p.x||0)+(p.hx||0),c[1]+(p.y||0)+(p.hy||0)];
 var a=t*.35+(p.h||0)*Math.PI/180,Q=function(x,y){return rotp([c[0]+x,c[1]+y],a,c)},q=Q(-4,-14.6);
 solid(b,[sell([q[0],q[1],6,5.2,2])],SNOW,{lift:.5});var l=Q(-12,-15.5),r=Q(4,-13.5);b.line(vx(l[0]),vy(l[1]),vx(r[0]),vy(r[1]),1,PINS[1]);b.rect(Math.round(vx(l[0]))-1,Math.round(vy(l[1]))-1,2,2,PINS[2]);
 [[-3.4,-6.2,.16],[9.6,-6.2,-.16]].forEach(function(e){var w=Q(e[0],e[1]);solid(b,[sell([w[0],w[1],4.6,2,2,a+e[2]])],SNOW,{lift:.7})});
 if(fx)fx(b)}})}
