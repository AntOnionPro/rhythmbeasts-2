// Kim en su casa: duerme sentado con un bambú en la boca, abre un ojo, mastica y se levanta.
F=[];
var FREE=mix(STAND,{st:null,fo:0,nh:[10,46],fh:[53,46]});
function nap(o,q,len){return mix(SEAT,{st:null,nh:[14,54],fh:[46,53],face:CALM,fx:function(b){if(len)staff(b,[q[0],q[1],q[2],len,len<14?0:1])}},o)}
F.push(nap({hy:2,h:9,face:['calm','shut'],mouth:'firm'},[55,36,14],22));
F.push(nap({hy:3.4,h:11,face:['calm','shut'],mouth:'firm'},[55,38,18],22));
F.push(nap({hy:-1,y:-2,face:['worry','wide'],mouth:'firm',nh:[8,44],fh:[54,46]},[56,28,-12],22));
F.push(nap({hy:1,h:4,face:['calm','shut','open'],mouth:'firm'},[55,33,4],22));
F.push(nap({hy:.6,h:3,face:['calm','shut','open'],mouth:'chew'},[53,33,-4],16));
F.push(nap({hy:0,h:2,face:['calm','open'],mouth:'firm'},[51,32,2],11));
F.push(nap({hy:0,face:JOY,mouth:'smile'},[0,0,0],0));
add(FREE,{y:3,t:10,nf:[17,62],ff:[45,62],nh:[12,54],fh:[52,55],face:['calm','shut'],mouth:'firm'});
add(FREE,{y:-4,t:-6,nh:[6,25],fh:[54,22],face:['calm','shut'],mouth:'open'});
add(FREE,{nh:[11,45],fh:[53,45]});
for(i=0;i<8;i++){a=step(i,5,4,1.6);add(FREE,{t:2+a.s*4,h:-a.s*3,y:a.y,nf:a.n,ff:a.f,nh:[12-a.c*5,45+a.y*.5],fh:[52+a.c*5,45+a.y*.5]})}
F.forEach(function(p,f){var o=frame(p);for(var i=0;i<spr.layerCount;i++)spr.layer(i).cel(f).image.putImageData(o[spr.layer(i).name].d)});
