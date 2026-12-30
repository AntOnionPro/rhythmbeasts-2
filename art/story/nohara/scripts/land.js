// Imprime qué tierra hay en cada celda de 4 px del mapa de la introducción. Va después de lib.js y del principio de map.js.
var s='';for(var y=0;y<GH;y++){for(var x=0;x<GW;x++){var v=ID[y*GW+x];s+=v==-2?'.':v<0?'~':String.fromCharCode(97+v)}s+='\n'}console.log(s);
