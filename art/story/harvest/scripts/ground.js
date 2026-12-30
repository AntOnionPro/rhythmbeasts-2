// Suelo visto desde arriba: sendero de tierra en medio y pasto a los lados. Se repite a lo largo.
var G=pal('1f5a3c 2f7842 4d9a48 7cba52 aed862'),D=pal('6a4a3c 8a6448 ac8258 cca270 e4c490');
function wn(x,y,s,p){var i=Math.floor(x),f=sm(x-i),j=Math.floor(y),g=sm(y-j);function h(a,b){return hash(((a%p)+p)%p,b,s)}return (h(i,j)*(1-f)+h(i+1,j)*f)*(1-g)+(h(i,j+1)*(1-f)+h(i+1,j+1)*f)*g}
draw('suelo',function(b){var M=H/2;for(var y=0;y<H;y++)for(var x=0;x<W;x++){var e=(wn(x/16,3,81,16)-.5)*22+(wn(x/4,y/4,82,64)-.5)*8,d=Math.abs(y-M)-34-e,n=wn(x/8,y/4,83,32)*.6+wn(x/3.2,y/2,84,80)*.4,far=Math.max(0,M-y)/M;
 if(d<0){b.set(x,y,tone(D,.6+(n-.5)*.6-(d>-5?.25:0),x,y,.4))}else{var s=wn(x/32,y/18,85,8);b.set(x,y,tone(G,.42+(n-.5)*.5+(s>.6?.25:0)-far*.12,x,y,.5))}}
 for(var k=0;k<240;k++){x=Math.floor(hash(k,1,86)*W);y=Math.floor(hash(k,2,86)*H);var c=k%5==0?hex('f6a8c8'):k%5==1?hex('ffd6e2'):k%2?G[4]:hex('d8c464');for(var i=0;i<(k%5<2?2:4);i++)b.set((x+i)%W,y+(i>1?1:0),c)}
 for(k=0;k<26;k++){x=Math.floor(hash(k,3,86)*W);y=M+(hash(k,4,86)-.5)*52;for(var u=0;u<4;u++)for(var v=0;v<2;v++)b.set((x+u)%W,y+v,v?D[0]:D[4])}
});
