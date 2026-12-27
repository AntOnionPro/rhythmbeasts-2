// Charco de lodo con burbujas.
var MU=pal('3a1c14 5e3220 80482a a4683a c8905a f0cc98');
for(var f=0;f<4;f++){var b=new Buf();for(var y=0;y<H;y++)for(var x=0;x<W;x++){var u=(x-W/2+.5)/(W/2),v=(y-H/2)/(H/2),e=u*u+v*v+(noise(x/7,y/3,4)-.5)*.3;if(e>1)continue;var n=fbm((x+Math.sin(y+f*1.57))/13,y/2.4,8,3);b.set(x,y,e>.84?MU[v<0?0:4]:tone(MU,.38+(n-.5)*.9-v*.12,x,y,.5))}
 [[22,8,0],[58,6,1],[84,10,2],[40,11,3],[72,9,0]].forEach(function(p,i){var k=(f+p[2])%4,r=k;if(k==3){b.rect(p[0]-3,p[1]-1,1,1,MU[5]);b.rect(p[0]+3,p[1]-1,1,1,MU[5]);return}for(var y=-r;y<=0;y++)for(var x=-r-1;x<=r+1;x++)if(x*x/((r+1)*(r+1))+y*y/((r+.5)*(r+.5))<=1)b.set(p[0]+x,p[1]+y,y==-r?MU[5]:MU[3])});
 spr.layer(0).cel(f).image.putImageData(b.d)}spr.saveAs(OUT,true);
