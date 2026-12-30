// En la balsa: Kim golpea con el bastón, y Mei rema con una caña larga. Se dibujan hacia la derecha.
F=[];var A=mix(STAND,{st:null,fo:0,nh:[10,46],fh:[53,46],face:CALM}),ST={st:[57,29,-90,68],fh:[55,44],fo:1};
function P(){F.push(mix.apply(null,[A].concat([].slice.call(arguments))))}
// Kim: 0-1 mira la luz, 2 alza el bastón, 3 golpea, 4 baja la mirada
P(ST,{face:['worry','wide'],h:-7});P(ST,{y:-1,face:['worry','wide'],h:-7});P({st:[57,20,-90,68],fh:[55,35],fo:1,face:['worry','open'],h:-5});
P({st:[57,31,-90,68],fh:[55,46],fo:1,y:-1,face:['worry','shut'],fx:function(b){[[-6,-4],[-9,0],[6,-4],[9,0]].forEach(function(q){b.rect(Math.round(vx(57+q[0])),Math.round(vy(62+q[1]*1.3)),2,1,IVORY)})}});P(ST,{face:['worry','shut'],h:9});
// Mei: 5-8 rema
[[-1,0],[-.4,1],[1,0],[.4,-1]].forEach(function(q){P({dress:mei,c:q[1],t:q[0]*6,x:q[0]*2,nh:[30+q[0]*8,40+q[1]*2],fh:[44+q[0]*8,30+q[1]*2],fo:1,st:[36+q[0]*7,40+q[1]*3,118+q[0]*7,92,0],face:['rage','open'],mouth:'firm'})});
F.forEach(function(p,f){var o=put(p);for(var i=0;i<spr.layerCount;i++)spr.layer(i).cel(f).image.putImageData(o[spr.layer(i).name].d)});
