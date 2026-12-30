// El bambú que lanza Mei: entero, y sus dos mitades. Casillas de 40x20.
var CX=0;ux=function(x){return x-CX};uy=vy=function(y){return y};vx=function(x){return x+CX};
draw('caña',function(b){staff(b,[20,10,0,32,0]);CX=40;staff(b,[20,10,0,16,0]);CX=80;staff(b,[20,10,0,14,0])});
