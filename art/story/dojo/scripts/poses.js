// Poses nuevas de Kim para la pelea, y los alumnos que miran sentados.
F=[];var FREE=mix(STAND,{st:null,fo:0,nh:[10,46],fh:[53,46]}),BAND={hat:'band',st:null,fo:0};
// 0-1 se cubre con los brazos
add(FREE,{t:-7,x:-3,y:0,nf:[17,62],ff:[44,62],nh:[40,34],fh:[54,30],face:['worry','focus'],mouth:'firm',fx:function(b){streaks(b,[[60,24,7],[63,30,9],[60,37,7]],IVORY)}});
add(FREE,{t:-5,x:-3,y:0,nf:[18,62],ff:[43,62],nh:[39,36],fh:[53,32],face:['rage','focus'],mouth:'firm'});
// 2-3 se agacha
add(FREE,{t:12,x:-3,y:9,h:-6,nf:[14,62],ff:[50,62],nh:[8,56],fh:[56,55],face:['worry','wide'],mouth:'open'});
add(FREE,{t:10,x:-3,y:8,h:-6,nf:[14,62],ff:[50,62],nh:[8,55],fh:[56,54],face:['rage','focus'],mouth:'firm'});
// 4-5 salta con las patas recogidas
add(FREE,{t:-3,y:-6,nf:[21,54],ff:[43,54],nh:[4,28],fh:[57,26],face:['calm','wide'],mouth:'open'});
add(FREE,{t:4,y:-5,nf:[20,56],ff:[43,57],nh:[4,32],fh:[58,31],face:JOY,mouth:'open'});
// 6-7 sin fuerzas, sentado
[0,1].forEach(function(q){F.push(mix(SEAT,{st:null,t:-6,hy:3+q,h:9,nh:[8,54],fh:[52,55],face:['worry','shut'],mouth:q?'firm':'open'}))});
// 8-9 saludo
add(FREE,{t:10,h:8,nf:[23,62],ff:[39,62],nh:[33,44],fh:[45,44],face:CALM});
add(FREE,{t:30,h:14,x:-3,nf:[23,62],ff:[39,62],nh:[37,49],fh:[48,50],face:['calm','shut']});
// 10-12 alumnos: miran, se mecen y celebran
F.push(mix(SEAT,BAND,{nh:[12,52],fh:[50,51],face:CALM}));F.push(mix(SEAT,BAND,{hy:1.4,t:3,nh:[12,53],fh:[50,52],face:['calm','shut']}));
F.push(mix(SEAT,BAND,{y:-2,nh:[7,24],fh:[55,22],face:JOY,mouth:'open'}));
F.forEach(function(p,f){var o=frame(p);for(var i=0;i<spr.layerCount;i++)spr.layer(i).cel(f).image.putImageData(o[spr.layer(i).name].d)});
