// Zarpazos: [golpe][a tiempo o no][abre, lleno, se apaga]. El centro del cuerpo es x=56 y el piso y=88.
var ON=['ffb066','f2703a','ffffff'].map(hex),OFF=[hex('9aa3b5'),hex('9aa3b5'),hex('c3cad8')];
function trail(b,attack,cols,s){for(var k=0;k<3;k++){var c=cols[k];
 if(attack==1){var y=48+(k-1)*5,x1=(s==0?82:94)-Math.abs(k-1)*3,x0=s==2?80:s?74:72,n=x1-x0;for(var i=0;i<=n;i++){var u=i/n,w=s==2?0:u<.2?0:u<.45?1:u<.9?2:u<.97?1:0;for(var j=0;j<=w;j++)b.set(x0+i,y+j-(w>1?1:0),c)}}
 else{var R=46.7-k*6.4,a0=s==2?-.35:-1.05,a1=s==0?-.2:.6;for(var i=0;i<=160;i++){var t=i/160,a=a0+(a1-a0)*t,w=(s==2?1.6:3.6)*Math.sin(Math.PI*Math.pow(t,1.5));for(var r=0;r<=w;r+=.5)b.set(Math.round(61.3+Math.cos(a)*(R-r)),Math.round(56+Math.sin(a)*(R-r)*.8),c)}}}}
var TF=[];[1,2].forEach(function(a){[ON,OFF].forEach(function(c){[0,1,2].forEach(function(s){TF.push([a,c,s])})})});
// Golpe especial: tres surcos en diagonal, uno por garra. El brazo cercano cruza al lejano.
var RAGE=['ffe08a','ffc040','ffffff'].map(hex),HOT=['ff8a3a','f0301c','ffd23a'].map(hex);
function rake(b,near,cols,s){for(var k=0;k<3;k++)for(var i=0;i<=120;i++){var t=i/120,a=s==2?.45:0,z=s==0?.6:1;if(t<a||t>z)continue;
 var w=(s==2?1:3.4)*Math.sin(Math.PI*Math.pow((t-a)/(z-a),1.4)),q=near?1-t:t,x=88+q*11+Math.sin(Math.PI*t)*4-(k-1)*(near?-5:5),y=34+t*40+(k-1)*5;
 for(var r=0;r<=w;r+=.5)b.set(Math.round(x-r),Math.round(y),cols[k])}}
[0,1].forEach(function(n){[RAGE,HOT].forEach(function(c){[0,1,2].forEach(function(s){TF.push([3,c,s,n])})})});
