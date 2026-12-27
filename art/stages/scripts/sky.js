// Ayudas para retocar la imagen ya reducida, antes de limitar la paleta. B guarda r,g,b.
function hsh(x,y,s){var n=Math.imul(x|0,374761393)+Math.imul(y|0,668265263)+Math.imul(s|0,974634777);n=Math.imul(n^(n>>>13),1274126177);return ((n^(n>>>16))>>>0)/4294967296}
function get(B,x,y){var j=(y*640+x)*3;return[B[j],B[j+1],B[j+2]]}
function put(B,x,y,c){var j=(y*640+x)*3;B[j]=c[0];B[j+1]=c[1];B[j+2]=c[2]}
// Rellena una zona con los colores de su borde. avoid: puntos del borde que no cuentan.
function fill(B,x0,y0,x1,y1,inside,avoid){var P=[],M={};for(var y=y0;y<=y1;y++)for(var x=x0;x<=x1;x++)if(inside(x,y)){M[y*640+x]=1;P.push(y*640+x)}
 var s=[0,0,0],n=0;P.forEach(function(i){[-1,1,-640,640].forEach(function(d){if(!M[i+d]&&!(avoid&&avoid((i+d)%640,(i+d)/640|0))){for(var c=0;c<3;c++)s[c]+=B[(i+d)*3+c];n++}})});
 P.forEach(function(i){for(var c=0;c<3;c++)B[i*3+c]=s[c]/n});
 for(var k=0;k<400;k++)P.forEach(function(i){for(var c=0;c<3;c++){var t=0,m=0;[-1,1,-640,640].forEach(function(d){var q=i+d;if(!M[q]&&avoid&&avoid(q%640,q/640|0))return;t+=B[q*3+c];m++});if(m)B[i*3+c]=t/m}})}
var BELL=[];
function POST(B){for(var y=157;y<184;y++)for(var x=371;x<395;x++){var c=get(B,x,y),l=c[0]*.3+c[1]*.55+c[2]*.15;BELL.push(l<118&&Math.abs(x-383)<11&&(y>160||Math.abs(x-383)<4)?c:null)}
 for(var r=4;r<27;r++){var a=-1,b=-1;for(var k=0;k<24;k++)if(BELL[r*24+k]){if(a<0)a=k;b=k}for(k=a;a>=0&&k<=b;k++)BELL[r*24+k]=BELL[r*24+k]||get(B,371+k,157+r)}
 fill(B,372,161,393,183,function(x,y){return y>160&&y<183&&x>372&&x<393},function(x,y){return y<=160||x<373||x>392})}
function FIN(pick){app.open(BELL_TPL);var s=app.activeSprite,w=48,h=44;[0,.2,-.2].forEach(function(a,f){var o=new Uint8Array(w*h*4),cs=Math.cos(a),sn=Math.sin(a);for(var y=0;y<h;y++)for(var x=0;x<w;x++){var u=x-23.5,v=y-2,X=Math.round(u*cs+v*sn+12),Y=Math.round(-u*sn+v*cs);if(X<0||Y<0||X>=24||Y>=27)continue;var c=BELL[Y*24+X];if(!c)continue;c=pick(c);var i=(y*w+x)*4;o[i]=c[0];o[i+1]=c[1];o[i+2]=c[2];o[i+3]=255}s.layer(0).cel(f).image.putImageData(o)});s.saveAs(BELL_OUT,true)}
