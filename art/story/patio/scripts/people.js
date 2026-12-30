// Los del patio: Kim con el bastón, Mei que lanza bambúes y Bo que aplaude. Se dibujan hacia la derecha.
F=[];var A=mix(STAND,{st:null,fo:0,nh:[10,46],fh:[53,46],face:CALM}),ME={dress:mei},BO={dress:bo,wide:1.2,st:null,sb:0,fo:0};
function P(){F.push(mix.apply(null,[A].concat([].slice.call(arguments))))}function G(){F.push(mix.apply(null,[SEAT,BO].concat([].slice.call(arguments))))}
function both(){var L=arguments;return function(b){for(var i=0;i<L.length;i++)L[i](b)}}
function log(x,y,a){return function(b){staff(b,[x,y,a,24,0])}}
// Kim: 0-2 golpe hacia arriba, saltando
add(STAND,{t:-8,x:-2,y:1,nf:[17,62],ff:[43,62],nh:[8,50],fh:[30,48],fo:0,st:[16,50,14,58],sb:0,face:['rage','wide'],mouth:'firm'});
add(STAND,{t:-6,y:-6,nf:[21,54],ff:[45,56],nh:[38,30],fh:[54,20],st:[58,16,-52,62],face:RAGE,mouth:'open',fx:function(b){swoosh(b,34,40,52,30,-62,10)}});
add(STAND,{t:-4,y:-5,nf:[21,56],ff:[44,57],nh:[38,31],fh:[54,21],st:[58,17,-54,62],face:JOY,mouth:'open'});
// 3-5 giro del bastón
add(STAND,{t:-10,x:-3,y:0,nf:[16,62],ff:[43,62],nh:[6,40],fh:[30,40],fo:0,st:[14,38,-30,60],sb:0,face:RAGE,mouth:'firm'});
add(STAND,{t:6,x:2,y:-1,nf:[14,62],ff:[49,62],nh:[36,42],fh:[58,38],st:[60,36,62,62],face:RAGE,mouth:'open',fx:function(b){swoosh(b,60,36,31,-250,-40,8);swoosh(b,60,36,31,-70,140,8)}});
add(STAND,{t:5,x:2,y:-1,nf:[14,62],ff:[49,62],nh:[36,42],fh:[58,38],st:[60,36,-62,62],face:RAGE,mouth:'firm'});
// Mei: 6-7 espera con un bambú, 8 toma vuelo, 9-10 lo lanza, 11 aprueba, 12 se sorprende
P(ME,{fh:[56,42],face:['rage','open'],mouth:'firm',fx:log(58,38,-70)});P(ME,{y:-1,fh:[56,41],face:['rage','open'],mouth:'firm',c:1,fx:log(58,37,-70)});
P(ME,{t:-12,x:-3,y:0,nf:[15,62],ff:[44,61],nh:[0,29],fh:[52,36],face:['rage','focus'],mouth:'firm',c:2,back:[],fx:log(-1,24,-35)});
P(ME,{t:14,x:4,y:0,nf:[13,62],ff:[50,62],nh:[60,38],fh:[50,48],ns:-1,face:['rage','focus'],mouth:'open',c:-3,fx:function(b){streaks(b,[[70,30,12],[74,35,9],[70,40,12]],IVORY)}});
P(ME,{t:10,x:3,y:0,nf:[14,62],ff:[49,62],nh:[57,41],fh:[49,49],ns:-1,face:['rage','open'],mouth:'firm',c:-2});
P(ME,{nh:[46,45],fh:[24,43],fo:1,face:['calm','shut'],mouth:'smile',h:5});P(ME,{nh:[8,40],fh:[54,38],face:['worry','wide'],mouth:'open'});
// Bo: 13 escucha, 14 separa las manos, 15 aplaude, 16 celebra
G({fh:[51,50],nh:[11,52],face:CALM});G({nh:[30,44],fh:[56,36],face:['calm','wide'],mouth:'open'});G({nh:[41,42],fh:[49,39],face:JOY,mouth:'smile'});G({y:-1,nh:[6,22],fh:[54,20],face:JOY,mouth:'open'});
F.forEach(function(p){if(p.dress==mei&&!p.c)p.c=0});
F.forEach(function(p,f){var o=put(p);for(var i=0;i<spr.layerCount;i++)spr.layer(i).cel(f).image.putImageData(o[spr.layer(i).name].d)});
