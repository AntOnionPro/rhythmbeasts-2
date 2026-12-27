// Paca de paja: entera, y deshecha cuando ya se usó.
var HY=pal('6a3a30 9c6430 cc9038 f0bc4c ffdc80 fff2c4');
for(var f=0;f<2;f++){var b=new Buf();if(!f){for(var y=4;y<H;y++)for(var x=1;x<W-1;x++){var top=y<9,ed=x<2||x>W-3||y>H-2||y==4,n=noise(x/(top?5:3),y/1.3,3);b.set(x,y,ed?HY[0]:y==9?HY[1]:tone(HY,(top?.78:.5)+(n-.5)*.7-(x>W*.7?.12:0),x,y,.5))}[8,20].forEach(function(x){b.rect(x,4,2,H-5,HY[0]);b.rect(x,4,1,H-5,HY[2])})}
 for(var i=0;i<(f?70:16);i++){var x=hash(i,f,1)*(W-5),y=f?H-1-Math.pow(hash(i,f,2),2)*5*Math.sin(x/W*3.1):3+hash(i,f,2)*3;b.line(x,y,x+2+hash(i,f,3)*3,y+(hash(i,f,4)-.5)*3,1,HY[1+i%4])}
 spr.layer(0).cel(f).image.putImageData(b.d)}spr.saveAs(OUT,true);
