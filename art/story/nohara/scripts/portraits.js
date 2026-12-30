// Retratos para los diálogos: vecina, anciano, vendedora, niño, Kim, Sugi, Hana, Bo y Mei. Se recortan de cuerpo entero.
F=[];var REST=mix(STAND,{st:null,fo:0,nh:[10,46],fh:[53,46]});
function deco(k){return function(b){var e=function(m,c){for(var y=0;y<H;y++)for(var x=0;x<W;x++){var q=m(ux(x),uy(y));if(q)b.set(x,y,c(x,y,q))}};
 if(k==0){[[33,4],[43,4]].forEach(function(q){solid(b,[sell([q[0]+4,q[1]+1,5,4.4,2])],PINK)});solid(b,[sell([42,5.5,2.4,2.6,2])],PINK,{lift:.5})}
 if(k==1){[[33,10],[47,10]].forEach(function(q){solid(b,[sell([q[0],q[1],4.6,2,2,.1])],SNOW,{lift:.7})});solid(b,[sell([43,38,6,9,1.7])],SNOW,{lift:.6});[40,43,46].forEach(function(x){b.line(vx(x),vy(33),vx(x),vy(42),1,SNOW[1])})}
 if(k==2){var f=sell([35,18.5,16.4,13.6,2.5]),C=pal('28568c 4080b8 7cb4dc');e(function(x,y){return f(x,y)&&y<13.5+.012*Math.pow(x-37,2)},function(x,y){return C[(x+y*2)%9<2?2:uy(y)>11.6?0:1]});solid(b,[sell([19,14,4,3,2,.6])],C)}}}
F.push(mix(REST,{mouth:'open',fx:deco(0)}));F.push(mix(REST,{face:['worry','shut'],fx:deco(1)}));F.push(mix(REST,{face:['worry','wide'],mouth:'open',fx:deco(2)}));F.push(mix(REST,{hy:3,face:['calm','wide'],mouth:'open'}));F.push(REST);F.push(sugi(mix(REST,{nh:[29,47],fh:[42,47],face:['calm','shut'],mouth:'smile'})));
F.push(mix(REST,{dress:hana,nh:[29,47],fh:[42,47]}));F.push(mix(REST,{dress:bo,wide:1.15,fh:[49,36],face:JOY,mouth:'chew',fx:bun(49,33,5)}));F.push(mix(REST,{dress:mei,nh:[46,45],fh:[24,43],fo:1,face:['rage','open'],mouth:'firm'}));
var PETAL=PINK;
F.forEach(function(p,f){PINK=f==5?NIGHT:PETAL;var o=put(p);for(var i=0;i<spr.layerCount;i++)spr.layer(i).cel(f).image.putImageData(o[spr.layer(i).name].d)});
