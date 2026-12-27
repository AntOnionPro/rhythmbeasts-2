// Abanico en vuelo, abanico en el suelo, ráfaga de pétalos e impacto.
DX=0;DY=0;K=1;
function put(f,fn){var b=new Buf();fn(b);spr.layer(0).cel(f).image.putImageData(b.d)}
// Pétalo de cerezo con su muesca, en cuatro giros. El chico es para los que van lejos.
var PETALS=[['.aab.','aabbc','abbcd','.bcd.'],['.ab..','aabb.','abbcd','.bccd','..cd.'],['.b.ab','abbbb','bbbcc','.bccd','..cd.'],['..ab.','.aabb','abbbc','bbcd.','.cd..']],SMALL=[['.a.','abc','.c.'],['ab.','bcc'],['.ab','bc.'],['ab','bc','.c']];
function petal(b,x,y,k,big){x=Math.round(x);y=Math.round(y);var C={a:IVORY,b:PINK[3],c:PINK[2],d:PINK[1]};(big?PETALS:SMALL)[((k%4)+4)%4].forEach(function(r,j){for(var i=0;i<r.length;i++)if(r[i]!='.')b.set(x+i-2,y+j-2,C[r[i]])})}
function flying(b,i){var a=i*45,r=a*Math.PI/180,R=17,x=24-Math.cos(r)*R*.55,y=24-Math.sin(r)*R*.55;for(var k=0;k<26;k++){var g=r-.35-k*.075,D=20;b.set(Math.round(24+Math.cos(g)*D),Math.round(24+Math.sin(g)*D),PINK[k<9?3:2])}for(k=0;k<20;k++){g=r+Math.PI-.35-k*.075;b.set(Math.round(24+Math.cos(g)*D),Math.round(24+Math.sin(g)*D),PINK[k<9?3:2])}fan(b,x,y,R,a,1.15)}
function resting(b,i){fan(b,24,46,17,-90,1.15);if(i)[[9,24],[38,20],[24,17]].forEach(function(q,n){var c=IVORY,s=n==i%3?2:1;for(var k=-s;k<=s;k++){b.set(q[0]+k,q[1],c);b.set(q[0],q[1]+k,c)}})}
// La ráfaga avanza hacia la derecha: cintas de viento que ondulan y terminan en rizo, y pétalos.
// Es tan alta como lo que golpea, para que se vea cuándo se salta.
function gust(b,i){var p=i/8*T2_,k,x;
 [[5,30,62,1],[12,14,80,2],[21,24,66,1],[27,8,82,3],[37,20,72,1],[42,12,80,2],[50,34,58,1]].forEach(function(q,n){var tip=q[2]+Math.sin(p+n*2)*3;for(x=q[1];x<=tip;x++){var u=(x-q[1])/(tip-q[1]),y=q[0]+Math.sin(x/11-p+n*1.7)*2*(1-u*.4),w=Math.max(1,Math.round(q[3]*Math.sin(Math.PI*Math.min(1,u*.62+.08))+.2));for(k=0;k<w;k++)b.set(x,Math.round(y)+k,k==0?IVORY:k==1?PINK[3]:PINK[2])}
  if(q[3]>1){var r=q[3]+2,s=n%2?1:-1,yt=Math.round(q[0]+Math.sin(tip/11-p+n*1.7)*1.2);for(k=0;k<26;k++){var g=k/26*4.6,R=r*(1-k/34);b.set(Math.round(tip+Math.sin(g)*R),Math.round(yt+s*(r-Math.cos(g)*R)),k<14?IVORY:PINK[3])}}});
 for(k=0;k<26;k++){var t=(hash(k,1,4)+i/8)%1,Y=5+((k*31)%46),X=8+t*78,V=(Y-28)/28;if(X>90-22*V*V)continue;petal(b,X,Y+Math.sin(t*T2_+k)*3,k+Math.floor(t*8),k%5<3)}}
var T2_=Math.PI*2;
function hit(b,i){var q=i/5,k;for(k=0;k<20;k++){var a=k*2.4,d=(4+hash(k,1,8)*24)*(.35+q*.9);if(hash(k,2,8)>q*.8)petal(b,32+Math.cos(a)*d,32+Math.sin(a)*d+q*q*8,k+i,k%3)}if(i<3)for(k=0;k<8;k++){var g=k*Math.PI/4+.2;b.line(32+Math.cos(g)*(4+i*7),32+Math.sin(g)*(4+i*7),32+Math.cos(g)*(12+i*7),32+Math.sin(g)*(12+i*7),2-(i>1),i?PINK[3]:IVORY)}}
