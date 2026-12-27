// Charco de lodo hundido en el piso, con burbujas.
var MU=pal('46242c 6a3a38 8c5444 b07a58 d4a47c fce0b8');
for(var f=0;f<4;f++){var b=new Buf();for(var x=0;x<W;x++){var u=(x-W/2+.5)/(W/2),dp=3+11*Math.pow(1-Math.pow(Math.abs(u),2.6),.6)+(noise(x/3,1,4)-.5)*2,top=5-(Math.sin(x*.3+f*1.57)*(1-u*u)>.45?1:0);for(var y=top;y<5+dp&&y<H;y++){var n=fbm((x+Math.sin(y+f*1.57))/9,y/2.4,8,3),t=.5+(n-.5)*.8-(y-top)*.03;b.set(x,y,y==top?MU[5]:y==top+1?MU[4]:y>3+dp?MU[0]:tone(MU.slice(0,5),t,x,y,.4))}}
 [[14,0],[31,1],[45,2],[58,3],[24,2]].forEach(function(p){var k=(f+p[1])%4,r=k,Y=5;if(k==3){b.rect(p[0]-4,Y-3,1,1,MU[4]);b.rect(p[0]+4,Y-3,1,1,MU[4]);b.rect(p[0],Y-4,1,1,MU[5]);return}for(var y=-r-1;y<=0;y++)for(var x=-r-1;x<=r+1;x++)if(x*x/((r+1)*(r+1))+y*y/((r+1)*(r+1))<=1)b.set(p[0]+x,Y+y,y==-r-1||x<0&&y<-r*.4?MU[5]:MU[3])});
 spr.layer(0).cel(f).image.putImageData(b.d)}spr.saveAs(OUT,true);
