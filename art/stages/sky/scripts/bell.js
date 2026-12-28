// Campana: quieta y girada a cada lado, colgada de su cuerda.
var BR=pal('30244c 5c3c4c 8c6048 bc9050 e8c470 fff0b8');
[0,.24,-.24].forEach(function(a,f){var b=new Buf(),cs=Math.cos(a),sn=Math.sin(a);for(var y=0;y<H;y++)for(var x=0;x<W;x++){var u=x-23.5,v=y-1,X=u*cs+v*sn,Y=v*cs-u*sn,c=null;
 if(Y>=0&&Y<8&&Math.abs(X)<1)c=BR[1];
 if(Y>=6&&Y<26){var k=(Y-6)/20,hw=k<.2?3+Math.sqrt(k/.2)*3.5:6.5+Math.pow((k-.2)/.8,2.4)*4,q=X/hw;if(Math.abs(q)<=1){var t=.62-q*.4-(k>.9?.1:0);if(k>.28&&k<.34||k>.7&&k<.76)t-=.32;if(k>.45&&k<.62&&Math.abs(X)<2)t+=.25;c=ton1(BR,t,x,y);if(Math.abs(q)>1-1/hw||Y<7)c=BR[0]}}
 if(!c&&Y>=26&&Y<29&&Math.abs(X+a*8)<2.4)c=BR[Y<28?2:0];if(c)b.set(x,y,c)}
 spr.layer(0).cel(f).image.putImageData(b.d)});
function ton1(p,t,x,y){return tone(p,t,x,y,.4)}
spr.saveAs(OUT,true);
