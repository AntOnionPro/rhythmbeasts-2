// La maestra Sugi, dibujada hacia la derecha: en el juego se voltea. Ataca casi sin despeinarse.
F=[];PINK=NIGHT;CANE=pal('5c4c84 8c78b8 c0acec ecdcff');
var ON=mix(STAND,{st:null,fo:0,nh:[12,46],fh:[53,42],face:['calm','shut']}),FIX={face:['calm','focus'],mouth:'firm'},HIT={face:['rage','focus'],mouth:'open'},S_=function(){F.push(sugi(mix.apply(null,[ON].concat([].slice.call(arguments)))))};
// 0-3 en guardia, con una pata adelante
[[0,0],[1,1],[1.6,0],[1,-1]].forEach(function(q){S_({y:-2+q[0],x:q[1],nf:[19,62],ff:[45,62],nh:[15+q[1],47+q[0]],fh:[58,35+q[0]*.6],face:['calm','focus']})});
// 4-5 espera, con las manos juntas
S_({nh:[29,47],fh:[42,47]});S_({y:-1,nh:[29,48],fh:[42,48]});
// 6-8 palma
S_(FIX,{t:-8,x:-3,y:1,nf:[16,62],ff:[44,61],nh:[2,42],fh:[50,38]});
S_(HIT,{t:12,x:5,y:0,nf:[10,62],ff:[52,62],nh:[8,50],fh:[74,34],fs:1,fx:function(b){streaks(b,[[34,27,16],[30,34,12],[38,41,14]],IVORY)}});
S_(HIT,{t:10,x:4,y:0,nf:[11,62],ff:[51,62],nh:[9,50],fh:[71,35],fs:1});
// 9-11 patada alta
S_(FIX,{t:7,x:-2,y:3,nf:[20,62],ff:[37,61],nh:[9,47],fh:[50,47]});
S_(HIT,{t:-24,x:-3,y:-1,h:11,nf:[23,62],fk:[69,22],nh:[1,44],fh:[36,46],fx:function(b){swoosh(b,34,50,48,6,-54,8)}});
S_(HIT,{t:-21,x:-3,y:-1,h:9,nf:[23,62],fk:[67,25],nh:[2,45],fh:[37,47]});
// 12-14 barrida
S_(FIX,{t:10,x:-3,y:7,nf:[15,62],ff:[46,62],nh:[6,52],fh:[52,52]});
S_(HIT,{t:-16,x:-5,y:9,h:9,nf:[13,62],fk:[74,58],nh:[-3,56],fh:[40,46],fx:function(b){streaks(b,[[52,64,24],[46,61,12]],IVORY)}});
S_(HIT,{t:-14,x:-5,y:8,h:8,nf:[13,62],fk:[71,58],nh:[-2,55],fh:[41,47]});
// 15-16 para abajo con una mano, 17-18 para arriba
S_({t:-3,x:-2,nf:[18,62],ff:[45,62],nh:[14,48],fh:[60,52],mouth:'smile'});S_({t:-2,x:-1,nf:[18,62],ff:[45,62],nh:[14,48],fh:[58,51]});
S_({t:-6,x:-3,nf:[18,62],ff:[45,62],nh:[13,48],fh:[60,20],mouth:'smile'});S_({t:-4,x:-2,nf:[18,62],ff:[45,62],nh:[13,48],fh:[58,23]});
// 19-20 recibe el golpe
S_({t:-18,x:-5,y:-1,h:-6,nf:[19,62],ff:[46,60],nh:[2,33],fh:[49,26],face:['worry','hurt'],mouth:'open'});S_({t:-7,x:-3,nf:[19,62],ff:[45,62],nh:[8,44],fh:[52,38],face:['worry','wide'],mouth:'firm'});
// 21-22 saludo
S_({t:10,h:8,nh:[33,44],fh:[45,44]});S_({t:30,h:14,x:-3,nh:[37,49],fh:[48,50]});
// 23 sonríe; 24-25 sale volando; 26 cae de pie, resbalando
S_({nh:[29,47],fh:[42,47],face:['calm','joy'],mouth:'smile'});
[0,1].forEach(function(q){S_({t:-24-q*5,x:-3,y:-5,h:-5,nf:[33,59-q*2],ff:[51,55],nh:[2,27+q*4],fh:[43,24+q*3],face:['worry','wide'],mouth:'open'})});
S_({t:20,x:-2,y:6,h:-14,nf:[12,62],ff:[52,62],nh:[12,58],fh:[52,56],face:['rage','focus'],mouth:'firm',fx:function(b){streaks(b,[[56,63,20],[60,59,12],[22,64,16]],IVORY)}});
F.forEach(function(p,f){var o=frame(p);for(var i=0;i<spr.layerCount;i++)spr.layer(i).cel(f).image.putImageData(o[spr.layer(i).name].d)});
