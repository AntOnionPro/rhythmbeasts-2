// Kim sin bastón, para la cosecha: calienta, corre, patea, recibe el cañazo y come.
F=[];
var FREE=mix(STAND,{st:null,fo:0,nh:[10,46],fh:[53,46]}),KICK={face:RAGE,mouth:'open'},AIM={face:RAGE,mouth:'firm'};
// 0-3 en guardia
[[0,0,0],[1,1,2],[1.6,0,0],[1,-1,-2]].forEach(function(q){add(FREE,{y:-2+q[0],x:q[1],t:q[2],nh:[11+q[1],44+q[0]],fh:[53,43+q[0]*.5]})});
// 4-7 calienta: se estira a un lado y al otro, y levanta los brazos
add(FREE,{x:-5,y:2,t:-8,nf:[17,62],ff:[50,62],nh:[5,45],fh:[45,47],face:['calm','shut']});
add(FREE,{x:5,y:2,t:8,nf:[12,62],ff:[45,62],nh:[17,47],fh:[60,46],face:['calm','shut']});
add(FREE,{y:-3,t:-4,nh:[7,26],fh:[55,24],face:JOY,mouth:'open'});
add(FREE,{y:0,nh:[9,40],fh:[54,38],face:CALM});
// 8-15 corre
for(i=0;i<8;i++){a=step(i,10,7,3);add(FREE,{t:12,h:-7,x:2,y:a.y,nf:[a.n[0]-1,a.n[1]],ff:a.f,nh:[14-a.c*8,45+a.y*.5-Math.abs(a.c)*2],fh:[54+a.c*7,44-Math.abs(a.c)*3],face:['calm','focus']})}
// 16-18 patada baja
add(FREE,AIM,{t:5,x:-3,y:1,nf:[21,62],ff:[33,59],nh:[8,44],fh:[50,42]});
add(FREE,KICK,{t:-13,x:-3,y:0,nf:[21,62],fk:[68,49],nh:[3,40],fh:[48,33],fx:function(b){streaks(b,[[48,56,10],[52,60,8],[45,64,6]],IVORY)}});
add(FREE,KICK,{t:-11,x:-3,y:0,nf:[21,62],fk:[66,50],nh:[4,42],fh:[48,35]});
// 19-21 patada alta
add(FREE,AIM,{t:8,x:-3,y:3,nf:[20,62],ff:[36,61],nh:[7,47],fh:[50,48]});
add(FREE,KICK,{t:-25,x:-4,y:-1,h:10,nf:[23,62],fk:[66,28],nh:[1,46],fh:[36,46],fx:function(b){swoosh(b,34,50,43,-10,-48,6)}});
add(FREE,KICK,{t:-22,x:-4,y:-1,h:9,nf:[23,62],fk:[65,30],nh:[2,47],fh:[37,47]});
// 22-24 patada voladora
add(FREE,AIM,{t:10,x:-2,y:5,nf:[18,62],ff:[42,62],nh:[4,40],fh:[48,50]});
add(FREE,KICK,{t:-14,x:-2,y:-7,h:6,nf:[27,57],fk:[70,40],nh:[1,28],fh:[46,24],fx:function(b){streaks(b,[[-14,34,13],[-19,41,16],[-12,49,11],[-8,55,9]],IVORY)}});
add(FREE,KICK,{t:-12,x:-2,y:-7,h:6,nf:[26,57],fk:[69,41],nh:[2,30],fh:[46,26]});
// 25-27 patada giratoria
add(FREE,AIM,{t:-6,x:-2,y:1,h:-8,nf:[25,62],ff:[36,62],nh:[34,42],fh:[36,40],face:['rage','shut']});
add(FREE,KICK,{t:-18,x:-3,y:-3,h:8,nf:[25,61],fk:[69,42],nh:[0,34],fh:[42,30],fx:function(b){swoosh(b,31,44,42,165,14,7)}});
add(FREE,KICK,{t:-15,x:-3,y:-2,h:7,nf:[25,62],fk:[67,43],nh:[1,37],fh:[43,33]});
// 28-29 cañazo en la cara
add(FREE,{t:-18,x:-5,y:-1,h:-8,nf:[19,62],ff:[45,59],nh:[2,33],fh:[49,24],face:['worry','hurt'],mouth:'open'});
add(FREE,{t:-6,x:-3,nf:[20,62],ff:[43,62],nh:[8,45],fh:[49,26],face:['worry','shut'],mouth:'firm'});
// 30 aterriza orgulloso; 31-33 sentado, come lo que cosechó
add(FREE,{y:2,t:4,nf:[16,62],ff:[46,62],nh:[7,45],fh:[56,44],face:JOY});
[[5,'open',19],[0,'chew',17],[1,'smile',17]].forEach(function(q){var e=eat(q[0],q[1],q[2]);e.st=null;F.push(e)});
F.forEach(function(p,f){var o=frame(p);for(var i=0;i<spr.layerCount;i++)spr.layer(i).cel(f).image.putImageData(o[spr.layer(i).name].d)});
