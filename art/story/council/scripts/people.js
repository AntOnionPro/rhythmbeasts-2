// Todos los de la casa del consejo, dibujados hacia la derecha. Los de la derecha se voltean en el juego.
F=[];var A=mix(STAND,{st:null,fo:0,nh:[10,46],fh:[53,46],face:CALM}),CROSS={nh:[46,45],fh:[24,43],fo:1,ns:1,dress:mei},HA={dress:hana,nh:[30,47],fh:[42,47]},BO={dress:bo,wide:1.2,st:null,sb:0,fo:0};
function P(){F.push(mix.apply(null,[A].concat([].slice.call(arguments))))}function G(){F.push(mix.apply(null,[SEAT,BO].concat([].slice.call(arguments))))}
var ST={st:[57,29,-90,68],fh:[55,44],fo:1};
// Kim: 0-1 espera, 2 asiente, 3 recibe el bastón, 4-5 con el bastón, 6-7 se echa aire
P({});P({y:-1,face:['calm','shut']});P({t:8,h:12,face:['calm','shut']});P({st:[44,30,-4,66],nh:[33,36],fh:[56,33],fo:1,face:['calm','wide'],mouth:'open'});
P(ST);P(ST,{y:-1});P(ST,{nh:[33,37],nf2:[[34,34,17,-78,1.05]],face:JOY,h:-4});P(ST,{nh:[31,41],nf2:[[33,38,17,-38,1.05]],face:JOY,h:-2,hy:.6});
// Hana: 8-9 espera, 10-11 habla, 12 seria, 13 ofrece el bastón, 14 ofrece los abanicos
P(HA);P(HA,{y:-1,face:['calm','shut']});P(HA,{fh:[56,40],mouth:'open'});P(HA,{fh:[57,37],t:3});P(HA,{h:7,face:['rage','shut'],mouth:'firm'});
P(HA,{t:5,nh:[37,42],fh:[59,40],st:[50,40,-4,66],fo:1});P(HA,{t:4,nh:[36,43],fh:[57,41],nf2:[[38,41,15,-100,1]],ff2:[[58,38,15,-72,1]]});
// Bo: 15-17 come, 18 pregunta, 19 acepta, 20 se queda helado
G({fh:[50,40],face:['calm','open'],mouth:'open',fx:bun(50,37,5.6)});G({fh:[48,38],face:['calm','shut'],mouth:'chew',fx:bun(49,35,4.4)});G({fh:[51,50],face:JOY,mouth:'chew',fx:bun(52,47,4.4)});
G({fh:[57,22],face:['worry','wide'],mouth:'open'});G({fh:[48,17],face:JOY,mouth:'smile',t:-3});G({fh:[51,48],face:['worry','wide'],mouth:'firm',fx:bun(52,45,5.6)});
// Mei: 21-22 brazos cruzados, 23-24 habla, 25 de reojo
P(CROSS,{face:['rage','open'],mouth:'firm'});P(CROSS,{y:-1,face:['rage','shut'],mouth:'firm',c:1});P(CROSS,{face:['rage','focus'],mouth:'open',t:3});P(CROSS,{fh:[62,27],fo:0,nh:[12,46],face:['rage','focus'],mouth:'open',t:4,c:-2});P(CROSS,{face:['rage','shut'],mouth:'firm',h:-9});
F.forEach(function(p,f){var o=put(p);for(var i=0;i<spr.layerCount;i++)spr.layer(i).cel(f).image.putImageData(o[spr.layer(i).name].d)});
