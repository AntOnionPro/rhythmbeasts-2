// Animación completa. El orden de los cuadros es el de las etiquetas de go.sh.
var F=[],CALM=['calm','open'],RAGE=['rage','open'],T2=Math.PI*2;
function add(p){F.push(p)}
var i,a;
// En guardia: respira una vez cada cuatro beats y los puños flotan a destiempo.
[[0,0,0],[1,1,-1],[1,2,0],[0,1,1]].forEach(function(q){add({sq:q[0],nh:[18,47+q[1]],fh:[55,40-q[2]],c:q[0]})});
add({nh:[18,47],fh:[55,40],face:['calm','blink']});
// Gestos: se ríe agarrándose la panza; se ajusta los puños; juega con una llamita.
add({t:-3,h:-4,nh:[24,46],fh:[50,46],face:['up','joy']});add({t:-6,h:-8,y:-1,nh:[25,45],fh:[49,45],face:['up','joy'],c:-1});add({t:-4,h:-5,sq:1,nh:[24,47],fh:[50,47],face:['up','joy'],c:1});
add({t:2,nh:[44,45],fh:[57,43],face:['focus','half']});add({t:3,x:1,nh:[47,44],fh:[56,43],face:['rage','half'],flop:1});
add({h:3,nh:[18,48],fh:[57,33],face:['up','open','calm'],fx:['ball',58,22,.34,0]});add({h:3,sq:1,nh:[18,49],fh:[57,34],face:['up','wide'],fx:['ball',58,22,.42,.5]});
// Caminar y correr: las patas son bloques que se levantan; los puños van al revés.
function step(i,s,l,b){var p=i/8*T2,F2=function(q){return Math.max(0,Math.sin(q))*l};return {n:[25+Math.cos(p)*s,62-F2(p)],f:[38+Math.cos(p+Math.PI)*s,62-F2(p+Math.PI)],y:-Math.abs(Math.sin(p))*b,c:Math.cos(p),s:Math.sin(p)}}
for(i=0;i<8;i++){a=step(i,6,4,2);add({t:3,y:a.y,nf:a.n,ff:a.f,nh:[19-a.c*6,46+a.y],fh:[54+a.c*5,41+a.y],c:Math.round(a.s),flop:a.s>.5?1:0})}
for(i=0;i<8;i++){a=step(i,11,7,4);add({t:16,h:-8,y:a.y-1,nf:[a.n[0]-1,a.n[1]],ff:a.f,nh:[20-a.c*12,43+a.y+a.c*3],fh:[56+a.c*10,40+a.y-a.c*3],face:['focus','open'],c:Math.round(a.s*2),flop:a.s>0?-1:1})}
// Salto: sube, arriba y cae.
add({t:-4,y:-3,sq:-2,nf:[24,62],ff:[39,61],nh:[14,38],fh:[57,30],face:['up','open'],flop:2,c:2});add({t:2,y:-4,sq:1,nf:[24,57],ff:[41,57],nh:[13,40],fh:[59,38],c:0});add({t:6,y:-3,nf:[23,60],ff:[41,61],nh:[10,30],fh:[60,28],face:['worry','open'],flop:-2,c:-2});
// Golpe 1 (J), patada: prepara, pega, sostiene y recoge.
add({x:-3,t:6,sq:2,nh:[14,45],fh:[54,38],nf:[25,62],ff:[37,60],face:['focus','open']});add({x:1,t:-16,h:9,nh:[9,42],fh:[52,30],ff:[70,42,-62],nf:[27,62],face:RAGE,c:2,arc:1});add({x:0,t:-14,h:8,nh:[10,42],fh:[53,31],ff:[66,43,-62],nf:[27,62],face:RAGE,c:1});add({x:-1,t:-4,nh:[15,45],fh:[54,37],ff:[46,58],nf:[25,62],face:['rage','half']});
// Golpe 2 (I), puñetazo: carga atrás, sale disparado y vuelve.
add({x:-4,t:-9,nh:[7,41],fh:[44,40],ff:[42,62],nf:[21,62],face:['focus','open']});add({x:-5,t:-12,sq:1,nh:[4,40],fh:[36,38],ff:[42,62],nf:[21,62],face:['rage','half'],c:-1});add({x:8,t:14,h:-8,nh:[15,45],fh:[79,35],ff:[51,62],nf:[26,62],face:RAGE,big:1,speed:1,c:2});add({x:7,t:12,h:-6,nh:[16,46],fh:[77,36],ff:[50,62],nf:[26,62],face:RAGE,c:1});add({x:3,t:5,nh:[17,46],fh:[64,38],ff:[45,62],nf:[24,62],face:['rage','half']});
// Se cubre con los dos puños.
add({x:-2,t:-4,h:4,sq:1,nh:[46,33],fh:[55,27],nf:[20,62],ff:[43,62],face:['focus','squint']});add({x:-2,t:-4,h:4,sq:2,nh:[46,35],fh:[55,29],nf:[20,62],ff:[43,62],face:['focus','squint']});
// Recibe un golpe y se recupera; sale lanzado.
add({x:-5,t:-18,h:-8,nh:[2,36],fh:[58,28],nf:[21,62],ff:[43,61],face:['worry','shut'],flop:-2,c:2});add({x:-2,t:-8,nh:[10,42],fh:[56,36],nf:[21,62],ff:[43,62],face:['worry','half'],c:1});
add({x:-3,y:-2,t:-24,h:-6,nh:[2,28],fh:[57,20],nf:[33,60],ff:[48,56],face:['worry','wide'],flop:-2,c:-1});add({x:-3,y:-2,t:-28,h:-8,nh:[0,32],fh:[60,24],nf:[34,58],ff:[49,58],face:['worry','wide'],flop:2,c:1});
// KO: ocho giros.
for(i=0;i<8;i++)add({t:-10,nh:[6,36],fh:[58,30],nf:[24,61],ff:[41,61],face:['worry','shut'],spin:-i*45});
// Especial (O y K): junta el fuego entre los puños, lo lanza y queda cansado.
add({x:-2,t:-4,nh:[17,46],fh:[54,46],nf:[20,62],ff:[43,62],face:['rage','shut'],fx:['ball',36,46,.32,0]});add({x:-2,t:-6,sq:1,nh:[14,46],fh:[56,46],nf:[20,62],ff:[43,62],face:['rage','half'],fx:['ball',36,46,.58,.3]});add({x:-3,t:-8,sq:1,nh:[11,45],fh:[57,46],nf:[19,62],ff:[43,62],face:RAGE,fx:['ball',35,46,.86,.6]});add({x:-3,t:-8,sq:2,nh:[10,46],fh:[58,46],nf:[19,62],ff:[43,62],face:RAGE,fx:['ball',35,46,.95,.1]});
add({x:6,t:11,h:-5,nh:[63,45],fh:[66,34],nf:[24,62],ff:[49,62],face:RAGE,fx:['flash',76,39],c:2});add({x:4,t:7,h:-3,nh:[57,46],fh:[61,35],nf:[24,62],ff:[47,62],face:RAGE,c:1});add({t:6,h:6,sq:3,nh:[18,53],fh:[53,52],face:['sad','half'],flop:1});
// Combo de su canción: se agacha, levanta los puños y las llamas le obedecen.
add({t:8,sq:4,nh:[15,54],fh:[55,54],face:['rage','shut'],nf:[21,62],ff:[42,62]});add({y:-2,sq:-1,t:-5,h:-8,nh:[7,11],fh:[60,9],nf:[20,62],ff:[43,62],face:RAGE,c:-1,fx:['fists',1,1,0]});add({y:-1,t:-5,h:-9,nh:[7,13],fh:[60,11],nf:[20,62],ff:[43,62],face:RAGE,c:1,fx:['fists',1,1,1]});add({sq:1,nh:[14,38],fh:[57,34],nf:[21,62],ff:[42,62],face:['focus','open']});
// Lodo: se lanza de cabeza y se hunde; asoma, sale de un salto y se sacude.
add({t:4,sq:4,nh:[12,40],fh:[58,38],face:['up','open']});add({y:-6,sq:-2,t:4,nf:[25,55],ff:[39,55],nh:[14,22],fh:[58,20],face:['up','joy'],mud:1});add({down:22,nh:[12,26],fh:[60,24],face:['up','shut'],mud:3});add({down:42,nh:[13,17],fh:[59,15],face:['up','shut'],mud:4});add({down:70,mud:2});
add({down:44,nh:[13,70],fh:[59,70],face:['up','open'],mud:2});add({down:30,nh:[12,34],fh:[60,32],face:RAGE,mud:4});add({y:-9,sq:-3,t:-4,nf:[24,56],ff:[40,55],nh:[9,14],fh:[60,10],face:RAGE,mud:4,drops:1,flop:-2});add({sq:3,t:4,nh:[12,48],fh:[58,46],face:['focus','open'],mud:1,drops:1});add({h:-6,t:-3,nh:[17,44],fh:[56,38],face:['up','joy'],drops:1,flop:2});
// Transformaciones de una capa ya dibujada: giro completo y hundimiento en el charco.
function spin(b,g){var o=new Buf(),t=-g*Math.PI/180,s=Math.sin(t),k=Math.cos(t),cx=DX+33,cy=DY+36;for(var y=0;y<H;y++)for(var x=0;x<W;x++){var u=x-cx,v=y-cy+6,X=Math.round(cx+u*k-v*s),Y=Math.round(cy+u*s+v*k);if(b.has(X,Y)){var n=(Y*W+X)*4;o.set(x,y,[b.d[n],b.d[n+1],b.d[n+2]])}}return o}
function sink(b,d){var o=new Buf();for(var y=0;y<DY+62;y++)for(var x=0;x<W;x++)if(b.has(x,y-d)){var n=((y-d)*W+x)*4;o.set(x,y,[b.d[n],b.d[n+1],b.d[n+2]])}return o}
function mud(b,n){for(var x=-22;x<=22;x++){var h=Math.sqrt(1-x*x/529)*3;for(var y=-1;y<h;y++)b.set(DX+33+x,DY+60+y,MUD[y<0?3:y>h-1.3?0:1])}
 for(var i=0;i<n*7;i++){var a=(hash(i,n,5)-.5)*2.6,d=6+hash(i,n,6)*(6+n*5),X=DX+33+a*15,Y=DY+58-d*(1-Math.abs(a)*.45),r=hash(i,n,8)<.35?3:2;b.rect(Math.round(X),Math.round(Y),r,r,MUD[1+i%3]);b.set(Math.round(X),Math.round(Y),MUD[4])}
 if(n>2)for(i=-1;i<2;i+=2)for(y=0;y<12;y++)for(x=0;x<6-y/2.4;x++)b.set(DX+33+i*(17+y*.55)+x*i,DY+59-y,MUD[x>3-y/4?3:1])}
function drops(b,over){for(var i=0;i<16;i++){var X=DX+16+hash(i,1,9)*36|0,Y=DY+8+hash(i,2,9)*44|0;if(over(X,Y)){b.rect(X,Y,2,i%3?2:3,MUD[1+i%2]);b.set(X,Y,MUD[3])}}}
function effects(p,o){var b=o.efectos=new Buf(),q=p.fx,i;
 if(p.speed)[[31,65,6],[35,63,9],[39,65,6]].forEach(function(l,n){b.rect(DX+l[1],DY+l[0],l[2],n==1?2:1,NOSE[3])});
 if(p.arc)for(i=0;i<60;i++){var a=.4-i/60*.8,R=43;b.rect(Math.round(DX+30+Math.cos(a)*R),Math.round(DY+50+Math.sin(a)*R*.62),i>22?2:1,i>22?2:1,i>40?NOSE[3]:NOSE[1])}
 if(!q)return;if(q[0]=='ball')fireball(b,DX+q[1],DY+q[2],q[3],q[4],16);
 if(q[0]=='flash')for(i=0;i<12;i++)for(var d=0;d<(i%2?10:6);d++)b.rect(Math.round(DX+q[1]-4+Math.cos(i*T2/12)*d),Math.round(DY+q[2]+Math.sin(i*T2/12)*d),2,2,HOT[d<4?6:d<7?5:3]);
 if(q[0]=='fists')[p.nh,p.fh].forEach(function(h,n){if(q[1+n])fistFire(b,DX+h[0],DY+h[1],q[3]*3+n,function(x,y){return o['brazo-cercano'].has(x,y)||o['brazo-lejano'].has(x,y)},function(x,y){return o.cabeza.has(x,y)||o.cara.has(x,y)},q[4])})}
// Puño en llamas: el fuego nace detrás, lo rodea por abajo y sube en punta. Por delante solo pasan
// unas lenguas de distinto largo, para que no termine en una línea recta.
function fistFire(b,cx,cy,k,fist,head,z){z=z||1;for(var j=Math.round(-24*z);j<11*z;j++)for(var i=Math.round(-12*z);i<13*z;i++){var x=Math.round(cx+i),y=Math.round(cy+j),X=i/z,Y=j/z;if(head(x,y))continue;
 var up=clamp(-Y/22,0,1),s=Math.sin(up*4+k)*2.8*up,w=Y>0?10*Math.sqrt(Math.max(0,1-Y*Y/90)):10*(1-Math.pow(up,1.25))+.3,d=Math.abs(X-s)/(w+.01);if(d>1)continue;
 var n=(hash(X,Y,k)-.5)*.3,v=1.2-up*.75-d*.55+n-(Y>0?Y*.05:0);
 if(fist(x,y)){var lick=-3.6+1.9*Math.sin(X*.95+k*1.7)+1.1*Math.sin(X*.5+k);if(Y>lick)continue;v+=.12}
 heat(b,x,y,v,[.2,.36,.54,.76,.98,1.2])}}
function frame(p){var o=render(p),n;if(p.spin)for(n in o)o[n]=spin(o[n],p.spin);if(p.down)for(n in o)o[n]=sink(o[n],p.down);effects(p,o);var l=o.lodo=new Buf();if(p.mud)mud(l,p.mud);if(p.drops)drops(l,function(x,y){for(var n in o)if(n!='lodo'&&o[n].has(x,y)&&o[n].has(x+2,y+2))return true;return false});return o}
