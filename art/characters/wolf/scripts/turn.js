// Para girar un dibujo de 64x64 sin romper sus líneas.
function same(a,b){return a===b||(a&&b&&a[0]==b[0]&&a[1]==b[1]&&a[2]==b[2])}
// Scale2x tres veces: al girar desde aquí los bordes quedan limpios.
function up(g,n){var o=new Array(n*n*4),m=n*2;for(var y=0;y<n;y++)for(var x=0;x<n;x++){var e=g[y*n+x],b=y?g[(y-1)*n+x]:null,h=y<n-1?g[(y+1)*n+x]:null,d=x?g[y*n+x-1]:null,f=x<n-1?g[y*n+x+1]:null,q=!same(b,h)&&!same(d,f),i=y*2*m+x*2;o[i]=q&&same(d,b)?d:e;o[i+1]=q&&same(b,f)?f:e;o[i+m]=q&&same(d,h)?d:e;o[i+m+1]=q&&same(h,f)?f:e}return o}
var BIG={};function big(n,g){return BIG[n]||(BIG[n]=up(up(up(g,64),128),256))}
