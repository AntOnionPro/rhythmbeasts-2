# Especificaciones

Registro de dudas y decisiones sobre el [GDD](gdd.md).

## Dudas que bloquean el prototipo (Diciembre, 2026)

### 1. ¿Qué es exactamente un combo? ¿Una secuencia de botones (J-J-I), un patrón rítmico con cualquier golpe, o ambos? ¿Los patrones se definen a mano por canción? ¿Dependen también del personaje?

**Respuesta:** combo se define como secuencia de golpes al ritmo de la canción, no son teclas especificas, son patrones rítmicos con cualquier golpe. por lo que no dependen del personaje, aunque el combo podría dar mas recompensa al jugador si lo extiende o varía los golpes. Se aceptan propuestas a esta idea.

### 2. ¿Qué pasa si golpeo fuera de ritmo? ¿Hace daño normal, reducido o nada? ¿Cuánto sube el daño a tiempo?

**Respuesta:** un combo parte de 3 golpes al ritmo, pero pueden ser 4, 5, 6 o todos los que el jugador conecte, si a medio combo el jugador falla, el combo se rompe y el daño vuelve al normal. Por cada golpe en un combo (osea a partir del 3er golpe que el jugador conecte al ritmo) se aumente el daño un 10%, es decir daño*1.1 , se aceptan propuestas.

### 3. ¿Las ventanas son ± o totales? En ambos casos me parecen demasiado estrictas: a 60 FPS un frame dura 16.7 ms, más que tus ventanas de 13 y 6 ms. Sugiero empezar con ±100 / ±70 / ±45 ms, ajustarlas jugando y añadir calibración de audio.

**Respuesta:** Ventanas de tiempo de +-120 / +-80 / +- 50 ms, conforme juguemos iremos calibrando cifras.

### 4. ¿En qué se diferencian los golpes 1, 2 y 3? Faltan daño, velocidad y alcance. Tampoco hay botón para los movimientos propios: ¿son un combo o necesitan tecla?

**Respuesta:** cada personaje tiene varios golpes, uno para cada tecla, el gdd no especifica los golpes de los personajes, solo menciona como serían. El gdd especifica que las teclas a usar son configurables, no se ven como hud en pantalla las teclas que presionas.

### 5. ¿Cómo funciona el choque simultáneo (5.3)? ¿Los personajes quedan trabados? ¿Pegar fuera de ritmo cuenta como dejar de golpear? ¿El "drop" salta a esa parte de la canción o es un audio aparte?

**Respuesta:** sin importar el round, el tiempo restante o la parte de la canción que se escuche, si los dos jugadores están frente a frente, osea muy juntos y hacen un combo o golpean seguido pasa lo siguiente: zoom up de la camara, enfoque visual a los jugadores (quizá oscurecemos fondo o lo dejamos a blanco y negro) y suena la entrada al drop de la cancion, mientras ambos jugadores siguen espameando los golpes. el daño se va acumulando y cuando uno falle o se detenga saldrá disparado a un extremo del escenario recibiendo todo el daño. la camara y escenario vuelve a su estado normal. si continuan ambos jugadores al momento de que se acabe la entrada al drop de la cancion ambos salen disparado y todo vuelve a su estado normal, reciben la mitad del daño ambos.

## Dudas de reglas

### 6. Empate: dices que no hay, pero ¿quién gana si se acaba el tiempo con la misma vida?

**Respuesta:** Tras finalizar el tiempo del round con ambos la misma vida, comienza la muerte súbita, donde el próximo jugador en recibir daño pierde el round, el escenario empezaría a colapsar y tambien trataría de infringir daño de mas formas (depende el escenario).

### 7. HUD: si no se ve nada, ¿cómo sabe el jugador su vida y el tiempo? ¿La ayuda de combos abajo a la izquierda es la única excepción?

**Respuesta:** el tiempo y vida si se ven en la parte superior de la pantalla, lo que no se ve son los botones o el joistick que se tendría en una versión móvil, de momento solo es para computadora y las teclas no se ven en pantalla.

### 8. Ruptura de guardia: ¿los 5 golpes son bloqueados o recibidos? ¿Cuánto dura el aturdimiento?

**Respuesta:** si un jugador bloquea, puede recibir hasta 5 golpes del rival y luego se deja de cubrir en automático. El aturdimiento es una habilidad del personaje Aguila solamente, hace efecto por 1.5seg.

### 9. Ventaja musical: ¿qué mejora (daño, velocidad, ventana) y cuánto? ¿Hay desventaja en otros géneros?

**Respuesta:** para cada personaje la mejora o desventaja en cada escenario es diferente, por ejemplo, el personaje cerdo solo en su escenario de granja puede desplazarse bajo tierra, el personaje lobo solo en el escenario de lava puede ir calentando sus garras con cada golpe e ir aumentando su daño, solo el aguila en su escenario de nubes/cielo puede volar o planear mas alto, etc.

### 10. Caídas: en el escenario del cielo, ¿caer al vacío quita vida, hace perder el round o no es posible?

**Respuesta:** caes entre pisos, como si fuera un edificio, caes del 5to piso al 4to, etc. del piso 1 no puedes caer al vacío.

## Detalles del documento

### No existen las secciones 4.4 ni 5.4. ¿Falta contenido o es solo numeración?

**Respuesta:** solo numeración.

### "Quizá 32x32" es muy poco para el estilo acuarela o el dibujo animado. ¿Aplica solo al cerdo pixel art?

**Respuesta:** Aplica solo para el cerdo pixel art

## Dudas adicionales (propuestas aprobadas el 26 de diciembre, 2026)

### 11. ¿Qué cuenta como "al ritmo"? Si basta con 3 golpes a tiempo, ¿qué combos distintos se descubren en cada canción?

**Respuesta:** hay dos tipos de combo y una bonificación:

- Combo básico: 3 o más golpes seguidos conectados sobre el beat.
- Combos de la canción: cada canción tiene 2 o 3 patrones rítmicos propios, definidos a mano (por ejemplo "ta, ta, ta-ta, ta"). Completar uno da daño extra y una reacción fuerte del escenario. Son los que el jugador descubre y luego aparecen en la ayuda visual.
- Variedad: alternar los golpes 1, 2 y 3 da una pequeña bonificación, repetir siempre el mismo no.

### 12. ¿El 10% de daño por golpe se suma o se multiplica?

**Respuesta:** se suma. Desde el 3er golpe del combo se agrega 10% del daño base por cada golpe (x1.1, x1.2, x1.3...) con un máximo de x2, que se alcanza en el golpe 12. Si el combo se rompe, el daño vuelve al normal.

### 13. ¿Cómo se activan los movimientos propios de cada personaje?

**Respuesta:** con el golpe 3 (tecla O por defecto), sin añadir teclas. Es más lento o tiene tiempo de espera antes de poder repetirse.

Por definir jugando: daño base, tiempos de espera, duración de animaciones y cantidad exacta del daño extra y de la bonificación por variedad.

## Dudas de arquitectura (26 de diciembre, 2026)

### 14. ¿La entrada al drop del choque salta a esa parte de la canción o es un audio aparte?

**Respuesta:** es un audio aparte y empieza en el siguiente beat.

### 15. Si un golpe se da a tiempo pero no conecta, ¿rompe el combo?

**Respuesta:** sí, el golpe al aire rompe el combo.

### 16. ¿Un golpe bloqueado cuenta para el combo?

**Respuesta:** no cuenta. Tampoco rompe el combo.

### 17. ¿Qué pasa si el daño repartido del choque deja a ambos sin vida?

**Respuesta:** comienza la muerte súbita.

### 18. ¿Se prepara el código para el online desde el inicio?

**Respuesta:** sí. El online sigue siendo P2, pero el núcleo del combate se programa listo para agregarlo sin reestructurar. El diseño está en la [arquitectura](arquitectura.md).

### 19. ¿Qué pasa si ambos reciben daño a la vez en la muerte súbita?

**Respuesta:** continúa hasta que solo uno lo reciba.

### 20. ¿Cómo se juzgan los patrones con golpes entre beats, como "ta-ta"?

**Respuesta:** los golpes sobre el beat valen siempre. Uno a medio beat vale solo si es la siguiente nota de un patrón que el jugador ya viene siguiendo, para que machacar botones no cuente como ritmo.

- El patrón puede empezar en cualquier beat.
- Abandonarlo y seguir sobre el beat no rompe el combo.
- La ventana a medio beat, y la del beat vecino, nunca pasa de un cuarto de beat.
- Los golpes del patrón suman al combo como cualquier otro, y completarlo da el daño extra.
- Los golpes 1 y 2 se pueden encadenar en medio beat si conectan.
- Por ahora no hay divisiones más rápidas que medio beat.

### 21. ¿Puede haber combos de teclas fijas, como en Mortal Kombat, si los combos son de ritmo?

**Respuesta:** sí, además de los que ya existen. Cambia la respuesta 1: ahora hay combos con teclas en orden, propios de cada personaje.

- Cada golpe debe ir a tiempo y conectar. En la pelea libre basta con el orden.
- El último golpe es otro movimiento, con animación propia. Puede incluir acrobacias.
- El combo de la canción tiene prioridad cuando el jugador ya pasó de la mitad.
- Se puede saltar mientras se golpea y golpear en el aire.
