// Sala de eleccion, tranquila para que destaquen los personajes. Es mas ancha y alta que la
// pantalla, para las ventanas de otra forma: OX es donde empieza la pantalla de 640x360.
var OX=110,ST=pal('0c0916 120e1c 19142a 221b36 2c2443 382f52 463c62 584c78'),GD=pal('3a1d22 6e3a26 a8652c dc9a3a f7cc62 fff0b0'),RD=pal('1a0a18 3d0f22 7a1a2a c23a2e f07a34 ffc45a'),BU=pal('0c0f26 14204a 1f3f86 2f74c4 5cb4ea b8ecff');
function fill(b,x0,y0,x1,y1,f){for(var y=y0;y<y1;y++)for(var x=x0;x<x1;x++){var c=f(x,y);if(c)b.set(x+OX,y,c)}}
var L=-OX,R=W-OX;
// Piedra v con una luz suave: roja a la izquierda y azul a la derecha.
function lit(x,y,v,k){var a=clamp(1-Math.hypot((x-110)/170,(y-200)/210),0,1),b=clamp(1-Math.hypot((x-530)/170,(y-200)/210),0,1),g=Math.max(a,b)*(k||1),t=clamp(Math.floor(g*9+bay(x,y)),0,8)/8,c=tone(ST,v,x,y,.5),h=a>b?[150,34,48]:[38,88,176];return [0,1,2].map(function(i){return Math.round(c[i]+(h[i]-c[i])*t*(.2+v*.55))})}
draw('muro',function(b){fill(b,L,0,R,300,function(x,y){var row=Math.floor(y/20),q=x+400+(row%2?20:0),u=q%40,v=y%20,f=.27+(fbm(x/22,y/14,4,3)-.5)*.2+(hash(Math.floor(q/40),row,6)-.5)*.1-y/2600;if(u==0||v==0)f-=.12;return lit(x,y,clamp(f,.02,1))})});
draw('arcos',function(b){
 // Nicho del centro, con un resplandor tenue abajo.
 fill(b,190,0,450,297,function(x,y){var u=(x-320)/116,v=(297-y)/286,d=Math.pow(Math.abs(u),2.8)+Math.pow(Math.max(0,v),3.2);if(d>1.14)return;if(d>1)return tone(ST,.52-(d-1)*1.2+(noise(x/4,y/4,8)-.5)*.14,x,y,.5);var g=clamp(.86-(297-y)/250-u*u*.3+(fbm(x/40,y/26,12,3)-.5)*.35,0,1);return tone(pal('0c0916 110b1c 190e24 26122c 361833 4a2038'),g,x,y,1)});
 [-64,30,610,704].forEach(function(cx,i){fill(b,cx-14,0,cx+14,300,function(x,y){var u=(x-cx)/14,e=y<18||y>278?1:.8;if(Math.abs(u)>e)return;var f=.5-u*(cx<320?-.16:.16)-Math.abs(u)*.24+(fbm(x/6,y/12,20+i,3)-.5)*.16;if(y%60==0||y==18||y==277)f-=.18;return lit(x,y,clamp(f,0,1),.8)})})});
draw('piso',function(b){fill(b,L,297,R,H,function(x,y){var q=(y-290)/70,X=(x-320)/(.45+q),gx=((X%80)+80)%80,f=.3-q*.07+(fbm(x/26,y/5,30,3)-.5)*.2;if(y==297)return ST[6];if(y==298)return ST[1];if(gx<1.4)f-=.14;return lit(x,Math.max(200,560-y),clamp(f,.02,1),.7)});
 [[110,RD],[530,BU]].forEach(function(p){for(var y=-16;y<=34;y++)for(var x=-104;x<=104;x++){var X=p[0]+x,top=x*x/10816+y*y/256,low=x*x/10816+(y-16)*(y-16)/256;if(top<=1)b.set(X+OX,316+y,top>.93?GD[3]:top>.86?GD[1]:tone(p[1],.5-top*.32+(noise(x/5,y/3,5)-.5)*.12,X,316+y,.7));else if(y>0&&(low<=1||y<16&&Math.abs(x)<104))b.set(X+OX,316+y,tone(ST,.62-Math.abs(x)/220-(y/34)*.25,X,316+y,.5))}})});
spr.saveAs(OUT,true);
