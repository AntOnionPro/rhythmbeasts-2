// Ayudas para retocar la imagen ya reducida, antes de limitar la paleta. B guarda r,g,b.
function hsh(x,y,s){var n=Math.imul(x|0,374761393)+Math.imul(y|0,668265263)+Math.imul(s|0,974634777);n=Math.imul(n^(n>>>13),1274126177);return ((n^(n>>>16))>>>0)/4294967296}
function get(B,x,y){var j=(y*640+x)*3;return[B[j],B[j+1],B[j+2]]}
function put(B,x,y,c){var j=(y*640+x)*3;B[j]=c[0];B[j+1]=c[1];B[j+2]=c[2]}
// Rellena una zona con los colores de su borde. avoid: puntos del borde que no cuentan.
function fill(B,x0,y0,x1,y1,inside,avoid){var P=[],M={};for(var y=y0;y<=y1;y++)for(var x=x0;x<=x1;x++)if(inside(x,y)){M[y*640+x]=1;P.push(y*640+x)}
 var s=[0,0,0],n=0;P.forEach(function(i){[-1,1,-640,640].forEach(function(d){if(!M[i+d]&&!(avoid&&avoid((i+d)%640,(i+d)/640|0))){for(var c=0;c<3;c++)s[c]+=B[(i+d)*3+c];n++}})});
 P.forEach(function(i){for(var c=0;c<3;c++)B[i*3+c]=s[c]/n});
 for(var k=0;k<400;k++)P.forEach(function(i){for(var c=0;c<3;c++){var t=0,m=0;[-1,1,-640,640].forEach(function(d){var q=i+d;if(!M[q]&&avoid&&avoid(q%640,q/640|0))return;t+=B[q*3+c];m++});if(m)B[i*3+c]=t/m}})}
function POST(B){var cx=504,cy=53;fill(B,464,13,545,93,function(x,y){var d=Math.hypot(x-cx,y-cy);return d<39.5&&!(y>58&&Math.abs(x-cx)<5+(y-53)*.2)},function(x,y){return x>538&&y>44&&y<66||y>55&&Math.abs(x-cx)<16});for(var x=504;x<541;x++){put(B,x,53,[62,32,20]);put(B,x,54,[120,76,44]);put(B,x,55,[52,26,18])}}
