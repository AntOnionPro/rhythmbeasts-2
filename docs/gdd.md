# Rhythm Beasts: documento de diseño de juego (GDD)

- **Versión:** 0.4
- **Última actualización:** Diciembre 27, 2026
- **Autor(es):** Antonio Zamorano
- **Estado:** Borrador
- **Motor:** Godot 4.7.1 (GDScript)
- **Prioridades:** P0 = imprescindible, P1 = importante, P2 = deseable

## 1. Resumen

**El juego en una oración:**

Ataca y baila.

**Descripción corta (3 a 5 oraciones):**

Juego rítmico de pelea 2d. Combos acorde a la música y escenario reactivo.

Cada combo consiste en haber golpeado al ritmo de la música, cada canción tiene combos diferentes y cada género musical ayuda o no a cada personaje, al igual que su estilo visual.

Cada escenario tiene su género músical y varias canciones aleatorias por reproducir de fondo, cada personaje puede obtener o no ventaja aquí.

**Género:**

Rítmico, pelea.

**Plataformas:**

Sí.

**Jugadores y modos:**

1vsPc (P0), Online 1vs1 (P2), Historia (P1).

**Público objetivo:**

Quien guste del arte digital, diseño, dibujo y pintura. Además, quien disfrute de una gran variedad de música.

**Clasificación por edad prevista:**

+13 años.

**Duración de una partida:**

2-3 minutos por combate.

## 2. Visión

### 2.1 Pilares de diseño

- **Pilar 1:** Pixel Art.
- **Pilar 2:** Chubby animado.
- **Pilar 3:** Acuarela.

### 2.2 Experiencia del jugador

- **Qué siente al empezar:** Escenario tranquilo, apagado visualmente.
- **Qué siente a mitad de la pelea:** luces, efectos y música según los combos.
- **Qué siente al ganar o perder:** El jugador descubre los combos mediante su interpretación de la música, entiende que lo hizo bien.

### 2.3 Referencias

#### HiFi Rush

- **Qué tomamos:** Golpes al ritmo de la música.
- **Qué hacemos distinto:** Nuestro combate es 2d, el estilo de pelea es 1vs1 con tiempo límite por round (120 seg) y se juega al mejor de 3 rounds.

#### Crypt of the NecroDancer

- **Qué tomamos:** Escenario reactivo.
- **Qué hacemos distinto:** Nuestro escenario consta de un fondo, 1 o mas pisos o plantas, obstáculos como paredes.

#### Mortal Kombat

- **Qué tomamos:** Cámara
- **Qué hacemos distinto:** Nuestra cámara no tiene ligeras rotaciones que hace ver 3d el combate, solo se mueve al entrar a la pelea, en el golpe final de cada round, al mostrar al ganador y en la pausa.

#### Metal Hellsinger

- **Qué tomamos:** Ayuda visual para golpes y combos.
- **Qué hacemos distinto:** Nuestra ayuda visual se colocaría abajo a la izquierda de la pantalla, no en el centro y únicamente en repeticiones tras haber descubierto un combo.

## 3. Bucles de juego

- **Por partida:** los peleadores entran corriendo al escenario → se retan → round 1 → combate → golpe final → round 2 → combate → golpe final → si van empatados, tercer y último round → resultados: el ganador de cerca y las estadísticas de ambos → revancha, elegir peleador o menú

## 4. Combate

### 4.1 Controles

- **Moverse:** flechas y awsd
- **Saltar:** espacio, w o flecha arriba
- **Golpe 1:** j
- **Golpe 2:** i
- **Golpe 3 (movimiento propio):** o; el del Lobo, o y k alternadas
- **Bloquear:** p

**Mando** (nombres de Xbox): cruceta o palanca para moverse, A saltar, X golpe 1, Y golpe 2, LB y RB golpe 3, B bloquear y Menu pausa.

Todos configurables, menos la pausa.

Cada personaje tiene sus propios golpes, uno por tecla. El golpe 3 es siempre su movimiento propio y gasta la barra de ritmo (4.5).

### 4.2 Movimiento

**Velocidad:**

- tocar para moverse → caminar
- tocar 2 veces rapido para moverse → correr
- **Plataformas y límites del escenario:** todo el escenario siempre está visible en pantalla y la cámara no sigue a los jugadores. Debe cubrir pantallas 16:9, 16:10 y 21:9 sin mostrar sus orillas.
- **Caídas:** se cae de un piso al inmediato inferior, como en un edificio (del 5to al 4to, etc.). Desde el piso 1 no se puede caer al vacío.

### 4.3 Defensa

- **Bloqueo y daño reducido:** un tercio del daño original.
- **Ruptura de guardia:** tras bloquear 5 golpes del rival, el jugador deja de cubrirse en automático y sale disparado unos 400 px lejos del rival, para que no quede a su merced.
  - El 5to golpe todavía hace un tercio del daño. Mientras sale disparado (0.4 segundos) no puede actuar ni recibir daño.
  - Al caer no puede cubrirse durante 2 segundos, pero sí moverse, saltar y golpear.
  - Si no tiene espacio porque está contra la pared, retrocede el rival la distancia que falte.
  - La cuenta vuelve a cero al romperse la guardia o tras 3 segundos sin bloquear un golpe.
- **Contraataque:** se debe interrumpir un combo rival para ello con una ventana de tiempo limitada.

### 4.4 Combos

Hay tres tipos, y todos piden golpear al ritmo. El básico y los de la canción aceptan cualquier golpe. Los fijos piden teclas en orden y son propios de cada personaje, en cualquier escenario.

- **Combo básico:** 3 o más golpes seguidos conectados sobre el beat. No tiene límite de golpes.
- **Daño:** los golpes 1 y 2 hacen daño normal. Desde el 3er golpe se suma 10% del daño base por cada golpe (x1.1, x1.2, x1.3...) hasta un máximo de x2, que se alcanza en el golpe 12.
- **Golpe fuera de ritmo:** rompe el combo y hace la mitad del daño normal (5.1).
- **Golpe al aire:** si no conecta, rompe el combo aunque se haya dado a tiempo.
- **Golpe bloqueado:** no cuenta para el combo, pero tampoco lo rompe.
- **Recibir un golpe:** rompe el combo propio. Bloquearlo no.
- **Dejar de golpear:** el combo se pierde 0.5 segundos después de que termina el último golpe.
- **Combos de la canción:** cada canción puede tener 2 o 3 patrones rítmicos propios, definidos a mano (por ejemplo "ta, ta, ta-ta, ta"). Completar uno da daño extra y una reacción fuerte del escenario. El jugador los descubre jugando y después aparecen en la ayuda visual.
- **Golpes entre beats:** un golpe a medio beat solo cuenta a tiempo si es la siguiente nota de un patrón de la canción que el jugador ya viene siguiendo. En otro caso, está fuera de ritmo.
- **Inicio y abandono de un patrón:** puede empezar en cualquier beat. Dejarlo a medias y seguir sobre el beat no rompe el combo.
- **Encadenar golpes:** si un golpe 1 o 2 conecta, el siguiente puede interrumpir su final para alcanzar el medio beat.
- **Variedad:** alternar los golpes 1, 2 y 3 da una pequeña bonificación, repetir siempre el mismo no.

**Combos de cada canción:**

| Combo | Personaje | Canción y escenario | Ritmo | Momento de cada golpe | Premio |
|---|---|---|---|---|---|
| Erupción | Lobo | Steel Resolve, volcanes y lava | ta, ta, ta, ta-ta, ta | beats 1, 2, 3, 4, 4 y medio, 1 siguiente | 20 de daño extra: una explosión de lava, con su nube, lanza al rival hacia arriba y el volcán hace erupción |
| Oinc infernal | Cerdo | Cerezos y Bambú, granja | ta-ta, (pausa) ta-ta, ta | beats 1, 1 y medio, 3, 3 y medio, 1 siguiente | Salen llamas de 3 pisos, uno a la vez y 2 segundos cada uno. Cada llama quita 25 |
| Danza de pétalos | Panda | Cerezos y Bambú, cerezos | ta, ta, ta-ta-ta | beats 1, 2, 3, 3 y medio, 4 | El Panda baila y el tambor suena solo 3 veces, cada 2 beats. Cada vez, una ráfaga de pétalos cruza la pantalla y quita 25 |
| Caza del alba | Águila | Rapid Response, cielo y montañas | ta, ta-ta, ta, ta | beats 1, 2, 2 y medio, 3, 4 | Suena la campana y el Águila sale volando de la pantalla. Su sombra sigue al rival y cae 3 veces con las garras, cada 2 beats. Cada vez quita 25 |
| Tormenta ácida | Tortuga | Steel Resolve, playa | ta, ta, ta-ta-ta | beats 1, 2, 3, 3 y medio, 4 | Una nube sigue al rival y suelta 4 lluvias de ácido, una cada 2 beats. Cada una quita 20 |

- Cada combo es de un solo personaje y de su escenario.
- El rival puede cubrirse entre los golpes. Si bloquea uno, el combo no se completa.
- **Ayuda visual:** abajo a la izquierda, con una huella por golpe, separadas como suenan. Aparece al descubrirlo y se recuerda para siempre. En la práctica se ve desde el inicio. Las notas a medio beat llegan en naranja al medidor del ritmo.
- **Llamas:** empiezan por el piso donde está el rival y siguen con otros dos. Medio segundo antes, cada piso suelta chispas. No se pueden bloquear, pero se esquivan saltando a otro piso. Cada piso quema una sola vez y no daña al Cerdo.
- **Pétalos:** cada ráfaga sale del lado del Panda, a la altura del piso donde está el rival. No se bloquean, pero se esquivan saltando. Al empezar el baile, los abanicos vuelven a sus manos, y mientras baila los pétalos lo protegen de los golpes.
- **Caza:** la sombra se detiene y se marca en rojo un beat antes de cada caída. No se bloquea ni se salta, pero se esquiva saliendo de la sombra. Mientras vuela, el Águila no recibe daño, y al final baja junto al rival.
- **Tormenta:** la nube se detiene y marca dónde va a llover un beat antes de cada lluvia. No se bloquea, pero se esquiva saliendo de ahí o poniéndose debajo de un puente o una palmera. La Tortuga queda libre mientras llueve.
- La CPU todavía no los hace, pero intenta escapar de las llamas, saltar los pétalos y salir de la sombra y de la nube.

**Combos fijos:** al presionar sus teclas en orden, el último golpe se convierte en otro movimiento, con su propia animación.

| Personaje | Combo | Teclas | Último golpe |
|---|---|---|---|
| Lobo | Colmillo | J J I | Avanza y cierra las dos garras como una mandíbula; empuja lejos |
| Lobo | Acecho | I J J | Voltereta por encima del rival, y lo golpea por la espalda |
| Lobo | Luna llena | J I I J | Patada con giro que lanza hacia arriba |
| Cerdo | Puño cohete | J J I | El puño sale volando envuelto en fuego, se lleva al rival y regresa; llega muy lejos y lo deja en llamas |
| Cerdo | Llamarada | I I J | Sube girando en una columna de fuego y lanza hacia arriba |
| Cerdo | Meteoro | J I J J | Se hace bola en el aire, cae encendido junto al rival y abre dos olas de fuego; lo deja en llamas |
| Panda | Catapulta | J J I | Mete el bambú bajo el rival y lo pasa por encima de su cabeza: cae del otro lado |
| Panda | Pértiga | I I J | Salta apoyado en el bambú y patea con los dos pies; llega lejos y empuja |
| Panda | Flor de cerezo | I J I I | Da dos vueltas con los abanicos, abre una flor y lanza hacia arriba; sus abanicos vuelven a sus manos |
| Águila | Tirabuzón | J I I | Se lanza con el pico por delante, girando sobre sí misma; llega lejos y es el que más empuja |
| Águila | Rizo | I J J | Mortal hacia atrás: sus garras lanzan hacia arriba y ella se aleja |
| Águila | Huracán | J J I J | Gira dentro de un remolino que deja mareado al rival 1 segundo |
| Tortuga | Surf | J I I | Se sube a una ola que se lleva al rival por delante: avanzan los dos |
| Tortuga | Géiser | I I J | Golpea el piso, el agua corre por debajo hasta el rival, revienta y lo lanza hacia arriba; alcanza de lejos |
| Tortuga | Trompo | I J J I | Gira patas arriba sobre su caparazón; el remolino jala al rival y lo deja junto a ella |

- En la pelea musical, cada golpe debe ir a tiempo; en la libre basta con el orden.
- Todos los golpes deben conectar. Si uno se bloquea o pega al aire, se empieza de nuevo.
- **Daño extra:** 10 los de 3 golpes y 18 los de 4. Repetir el mismo dos veces seguidas conserva el efecto, pero no el daño extra.
- **Teclas:** cada combo necesita dos iguales seguidas y una distinta, para que machacar una sola tecla o alternarlas no los active.
- **En llamas:** el rival pierde 2 de vida cada medio segundo, 3 veces. No lo detiene ni le quita lo último que le quede: hay que pegarle para ganar. Si vuelve a pasar, empieza de nuevo en vez de sumarse. El agua y el lodo lo apagan.
- **Con el de la canción:** si el jugador ya pasó de la mitad del patrón, ese va primero y el fijo no sale.
- **Al completarlo** se ve su nombre bajo la vida y salen aros hacia donde va el rival.
- **Cada quien deja lo suyo:** los aros y lo que queda atrás al correr son de aire en el Lobo, de fuego en el Cerdo, de pétalos en el Panda, de pinceladas de acuarela con plumas en el Águila y de agua de gomita en la Tortuga.
- **Catapulta en la esquina:** si el Panda no tiene espacio atrás, el rival sale hacia adelante.
- **CPU:** en fácil los evita; en normal los busca 35% de las veces y en difícil 70%.

**Golpes en el aire:**

- Se puede saltar mientras se golpea y golpear mientras se salta. El Águila sigue sin poder golpear al caer, salvo que acabe de acertar a tiempo un golpe en el aire: ese la sostiene para dar el siguiente. Si planea, tampoco.
- A tiempo, un golpe a un rival en el aire mantiene a los dos arriba cerca de un beat, para encadenar el siguiente. Después de 3, el rival cae.
- El Lobo tiene dos propios: el 1 es una patada voladora y el 2 manda al rival al piso. El Cerdo también: patada con los dos pies y mazazo con los dos puños encendidos. El Panda gira el bambú como hélice y da un bambuzazo. El Águila cruza las alas como tijera y cae en picada con las garras. La Tortuga gira como disco, echando agua, y cae de espaldas con todo su peso.
- Al saltar mientras corren, el Lobo da una voltereta, el Cerdo se hace bola, el Panda gira con el bastón atravesado, el Águila da un rizo, como avión, y la Tortuga rueda dentro de su caparazón.
- Después de Luna llena, de Llamarada, de Flor de cerezo, de Rizo y de Géiser se puede saltar sin esperar a tocar el piso, para seguir al rival.

### 4.5 Barra de ritmo y golpe especial

Cada jugador tiene una barra pequeña debajo de la vida. Se gana peleando al ritmo y se gasta en el golpe especial.

- **Cómo sube:** con cada golpe a tiempo que conecta, desde el 3ro del combo. Con 8 se llena. Llena, cambia de color y parpadea.
- **En la pelea libre:** sube con cada golpe que conecta, a tiempo o no, y se llena con 12.
- **Qué no la mueve:** fallar el ritmo, pegar al aire o que el rival bloquee.
- **Entre rounds:** se conserva. Cada partida empieza vacía.
- **Uso:** se puede usar con lo que tenga, sin mínimo. Lo que sobra se guarda.
- **Ritmo:** el golpe especial es el único que no depende del beat. No suma combo, no llena la barra y su daño no se multiplica.

Todos los personajes tienen la barra; cada uno la usa con su propio movimiento.

**Golpe especial del Lobo:** araña muy rápido con ambos brazos mientras avanza y se lleva al rival casi hasta la orilla.

- **Teclas:** o y k, una y una, lo más rápido posible. Cada una es un arañazo. Repetir la misma no cuenta.
- **Duración:** unos 2 segundos con la barra llena. Termina al dejar de alternar o al vaciarse la barra.
- **Daño:** 3 por arañazo, cerca de 60 de 300 con la barra llena y buen ritmo de teclas.
- **Rival:** si el primer arañazo conecta, no puede moverse hasta que termine.
- **Bloqueo:** si ya se cubría, recibe un tercio del daño, lo empuja menos y no le rompe la guardia.
- **Si falla:** el Lobo sigue de largo y queda expuesto medio segundo.
- **Orillas:** en la del escenario se detiene y sigue arañando. En la de una plataforma, ambos caen y termina.
- **Choque:** si dos Lobos se arañan a la vez, los dos golpes se cortan.

### 4.6 Victoria

- **Vida:** 300 puntos por jugador
- **Duración y rondas:** al mejor de 3 rondas, cada una durando 120 segundos a lo mucho.
- **Música en cada round:** la canción empieza en un momento propio de cada una, casi siempre un drop, que suena justo cuando empieza la pelea. Es el mismo en todos los rounds. Los 4 beats anteriores son la entrada del round.
- **Qué pasa al acabarse el tiempo:** quien tenga mayor vida gana el round.
- **Golpe que gana la partida:** antes de la cámara lenta, una viñeta de cómic congela la pelea un segundo, con ambos en el color de su jugador y una frase del ganador. No sale si el derrotado cayó por quemarse o por tiempo.
- **Golpe final:** el golpe que termina el round se ve en cámara lenta. La cámara se acerca a los dos, el fondo queda gris y oscuro y solo ellos conservan su color. Después el derrotado sale volando del escenario mientras vuelve el color.
  - El golpe que gana la partida se acerca más y dura más.
  - Si el round termina por tiempo, no hay efecto.
- **Empate:** no hay. Si se acaba el tiempo y ambos tienen la misma vida, comienza la muerte súbita: el próximo jugador en recibir daño pierde el round. Si ambos lo reciben a la vez, continúa hasta que solo uno lo reciba. El escenario empieza a colapsar y también trata de hacer daño, de forma distinta en cada escenario.

## 5. Ritmo y música

### 5.1 Regla central

El escenario tiene una canción de fondo, al golpear al ritmo de la canción, el escenario reacciona y el daño que el jugador provoca aumenta.

Esto vale en la pelea **musical**. Para que no baste con machacar botones:

1. Un golpe fuera de tiempo hace la mitad de daño y no aturde ni empuja.
2. Solo un golpe a tiempo que conecta permite encadenar el siguiente sin esperar.
3. En cada beat solo cuenta el primer golpe que se presiona. Los demás son fuera de tiempo, salvo las notas a medio beat de un combo de la canción.
4. Fallar se nota: golpe apagado, chispa gris y "¡PRONTO!" o "¡TARDE!".

### 5.2 Percepción del beat

- **Señales visuales:** glow, luces, cada escenario es único y tiene elementos que le distinguen y que interactúan distinto con la música.

### 5.3 Ambos jugadores golpeando al mismo tiempo

Si ambos jugadores están frente a frente, muy juntos, y golpean sin parar al mismo tiempo, comienza el choque. Puede ocurrir en cualquier round, tiempo restante o parte de la canción.

- **Cómo empieza:** dos golpes seguidos en los que ambos atacan casi a la vez (menos de 0.13 segundos) y se alcanzan. En Musical solo cuentan los golpes a tiempo. No aparece en la práctica ni en el tutorial.
- **Inicio:** la cámara hace zoom a los jugadores, el fondo se oscurece y en el siguiente beat suena el build up o entrada al drop de la canción, un audio aparte (16 beats, de 6 a 8 segundos). La canción se apaga con una transición corta y sigue avanzando en silencio.
- **Durante el choque:** ambos siguen golpeando sin hacerse daño. El daño se acumula, hasta 120, y se ve crecer. El tiempo del round espera. Los 2 primeros beats son para prepararse.
- **En Musical** pierde quien falle un beat, golpee fuera de tiempo o se cubra.
- **En Libre** pierde quien pase medio segundo sin golpear o se cubra.
- **Quien pierde:** recibe todo el daño acumulado y sale disparado a un extremo del escenario.
- **Si ninguno se detiene al terminar la entrada al drop:** cada uno recibe la mitad del daño y salen disparados a costados diferentes de la pantalla. Si ambos quedan sin vida, comienza la muerte súbita. Mientras no exista, el round se repite.
- **Descanso:** no hay otro choque hasta 48 beats después, unos 20 segundos.
- **CPU:** falla sola según su error de ritmo.
- **Final:** la cámara, el escenario y la música vuelven a su estado normal.

### 5.4 Dificultad (ventana en ms antes o después del beat)

- **Fácil:** ±120 milisegundos
- **Normal:** ±80 milisegundos
- **Difícil:** ±50 milisegundos

La dificultad se elige junto con el rival y se recuerda. La ventana cambia solo para el jugador: la CPU usa siempre la normal. La vida y el daño no cambian, para que ganar dependa del ritmo.

| CPU | Fácil | Normal | Difícil |
|---|---|---|---|
| Ataca en cada beat | 35% | 55% | 75% |
| Bloquea si no ataca | 20% | 40% | 60% |
| Error de ritmo | 90 ms | 50 ms | 25 ms |

En la práctica solo cambia la ventana. La pausa muestra la dificultad, sin poder cambiarla.

Dentro de la ventana el golpe cuenta a tiempo, fuera de ella no. Entre un beat y un medio beat del patrón, la ventana nunca pasa de un cuarto de beat, para que no se encimen. Las cifras se calibrarán con pruebas de juego.

## 6. Personajes

### 6.1 Reglas generales

- **Qué comparten todos:** son 2d
- **Qué puede variar:** cada personaje tiene un único estilo visual, cada género de música puede mejorar o no al personaje
- **Ventaja de escenario:** es diferente para cada personaje, no una mejora general. Se describe en cada ficha.

### 6.2 Ficha (copiar por cada personaje)

#### Lobo

- **Personalidad:** seguro de sí mismo.
- **Estilo de juego:** pelea a garra limpia, frente a frente.
- **Fortalezas:** es rapido al moverse y golpear.
- **Debilidades:** no vuela, no salta muy alto.
- **Identidad musical:** dubstep
- **Movimientos propios:** ataque rápido con ambas garras que impide al contrincante moverse (4.5)
- **Ventaja de escenario:** solo en el de volcanes y lava, quemarse le quita vida, pero le calienta los puños y le sube 40% la barra de ritmo. Los puños quedan al rojo vivo mientras le quede barra ganada con lava.
- **Silueta, colores y rasgos:** es gris con blanco, estilo dibujo animado

#### Panda

- **Personalidad:** Bailarín
- **Estilo de juego:** pelea con pasos de baile a distancia.
- **Fortalezas:** Dispara abanicos.
- **Debilidades:** camina y corre 15% más lento que los demás, y su golpe 2 es el que más tarda en salir.
- **Identidad musical:** Jpop, Future Funk
- **Movimientos propios:** golpea con su bastón de bambú y dispara a distancia sus 2 abanicos (debe ir por ellos de vuelta).
  - **Golpe 1, estocada:** 12 de daño y el mayor alcance de los golpes 1.
  - **Golpe 2, bastonazo:** 17 de daño, el más fuerte y el que más empuja.
- **Golpe especial, abanicos:** o lanza uno y k el otro. Cada uno gasta media barra y quita 30.
  - Vuelan en línea recta unos dos tercios de la pantalla y caen al piso. Se pueden bloquear o saltar.
  - Se recogen al pasar sobre ellos. Sin abanicos no hay golpe especial.
  - Si lo golpean antes de soltarlo, conserva el abanico y la barra.
- **Ventaja de escenario:** solo en el bosque con cerezos y bambú, sus abanicos vuelven solos 3 segundos después de caer, sin tener que ir por ellos.
- **Silueta, colores y rasgos:** es blanco y negro, chubby, sin ropa ni accesorios. Sus abanicos son rosa pastel. Al estar quieto un segundo se sienta y, de forma random, muerde un poco de bambú para comer.

#### Cerdo

- **Personalidad:** Rebelde, burlesco
- **Estilo de juego:** Pelea a distancia y frente a frente.
- **Fortalezas:** Se puede mover bajo tierra (2 veces por round) y tiene poderes de fuego.
- **Debilidades:** lento para cubrirse: su defensa tarda 8 pasos (0.13 s) en servir.
- **Identidad musical:** 8-bit o mas retro.
- **Movimientos propios:** golpea con patadas y puñetazos. Dispara a distancia bolas de fuego o hace surgir llamas del suelo (4.4), cuando hay lodo en el piso (depende del escenario) se puede mover de un lado a otro bajo tierra.
- **Golpe especial, bola de fuego:** se carga con las dos teclas del golpe especial presionadas y sale al soltarlas.
  - Cuanto más se carga, más barra gasta y más daño hace: de 1/4 de la barra y 12 de daño a la barra completa y 50.
  - Cruza la pantalla en línea recta. Se puede bloquear o saltar. Un golpe corta la carga y la barra gastada se pierde.
- **Bajo tierra:** parado sobre el lodo, entra con la tecla de bajar y elige con izquierda o derecha por cuál de los dos charcos sale. Solo 2 veces por round.
  - Mientras está dentro, una flecha que ven ambos jugadores indica por dónde saldrá. Aparece en el otro charco, no en el que entró. Al moverse, la flecha salta de un charco al otro, no recorre el camino.
  - Dura 4 beats como máximo. Al cumplirse, sale por el charco donde esté la flecha. También puede salir antes, con saltar o bajar.
  - Mientras está dentro no recibe daño.
- **Ventaja de escenario:** solo en la granja puede desplazarse bajo tierra.
- **Silueta, colores y rasgos:** Es rosado, pixel art, con orejas pequeñas y redondas, sin ropa y sin boca. No tiene brazos: sus puños flotan. Las cejas muestran lo que siente. suelta partículas con algunos movimientos.

#### Águila

- **Personalidad:** Sabia, Serena.
- **Estilo de juego:** Pelea a distancia.
- **Fortalezas:** doble brinco, caída lenta (Planea)
- **Debilidades:** no puede golpear mientras cae o planea. Mientras sube, sí, y también después de acertar en el aire.
- **Identidad musical:** Ambiental, coros.
- **Movimientos propios:** controla el viento y vuela por momentos.
  - **Golpe 1, aletazo:** 10 de daño, con un poco más de alcance que el del Lobo.
  - **Golpe 2, garras:** 14 de daño. Se echa hacia atrás y ataca con las dos garras; empuja al rival.
  - **Doble brinco:** salta otra vez en el aire, una sola vez por salto.
  - **Planear:** con saltar presionado, cae a un tercio de la velocidad.
- **Golpe especial, viento:** o levanta y k aturde. Cada uno gasta media barra y se puede bloquear.
  - **Levantar:** un remolino sale bajo el rival, hasta a media pantalla. Avisa un tercio de segundo antes y se esquiva caminando. Lo deja flotando 1 segundo, se le puede golpear y al caer pierde 20.
  - **Aturdir:** una ráfaga recta que se puede saltar. Quita 5 y deja al rival 1.5 segundos sin poder hacer nada, aunque lo golpeen. Es exclusivo de este personaje.
- **Ventaja de escenario:** solo en el de cielo, nubes y montañas, su segundo brinco sube 50% más y planea todavía más lento.
- **Silueta, colores y rasgos:** gris con detalles en varios colores, estilo acuarela. Cuerpo atlético con pecho grande, patas muy cortas, alas grandes de una sola pieza y cola gris. Al estar quieta medita, y a veces se acomoda las plumas.

#### Tortuga

- **Personalidad:** Tranquila, terca.
- **Estilo de juego:** Pelea de cerca y a distancia.
- **Fortalezas:** es muy rápida en el agua.
- **Debilidades:** en tierra es la más lenta, 15% menos.
- **Identidad musical:** Dubstep, por ahora.
- **Movimientos propios:** pega con agua y se mete en su caparazón.
  - **Golpe 1, palma de agua:** 11 de daño, con más alcance que el del Lobo.
  - **Golpe 2, giro en caparazón:** 15 de daño. Gira a ras del suelo y empuja al rival.
  - **Nadar:** en el agua va más rápido que nadie corriendo, y sale de un solo salto desde el fondo.
- **Golpe especial, agua:** o lanza una burbuja y k una ola. Cada una gasta media barra y se puede bloquear.
  - **Burbuja:** lenta y a media altura. Quita 22 y lanza al rival hacia arriba.
  - **Ola:** corre por el piso y también cruza el mar. Quita 15 y se lleva lejos al rival, pero se puede saltar.
- **Ventaja de escenario:** la playa es el único con agua.
- **Silueta, colores y rasgos:** verde con panza amarilla y caparazón café, estilo gomita: brillante y translúcida.

## 7. Escenarios

### 7.1 Ficha

#### Volcanes y lava

- **Visual:** Dibujo animación 2d
- **Distribución:** 3 pisos
- **Peligros o interacciones:** 2 cascadas de lava aleatorias.
  - Avisan 2 beats antes, caen durante 4 y descansan entre 6 y 16.
  - Quitan 12 puntos de vida y empujan hacia afuera. No se pueden bloquear.
- **Género:** Dubstep

#### Cielo, nubes y montañas

- **Visual:** Pixel art con paleta de acuarela
- **Distribución:** 6 pisos
- **Peligros o interacciones:** Pisos cortos en longitud o pequeños saltos, no todo jugador logra subir nuevamente a un piso superior.
  - **Fuego:** saltar frente a él lleva mucho más alto.
  - **Campana:** golpearla a ritmo empuja al rival, sin daño. Descansa 8 beats.
- **Género:** Ambiental y coros.

#### Bosque con cerezos y bambú

- **Visual:** Chubby
- **Distribución:** 3 pisos
- **Peligros o interacciones:**
  - **Bambús doblados:** hay 2, y saltar desde ellos lleva más alto.
  - **Tambor:** golpearlo a ritmo empuja al rival, sin daño. Descansa 8 beats.
- **Género:** Future Funk y Jpop.

#### Playa

- **Visual:** gomita
- **Distribución:** arena a los lados, que baja poco a poco hacia el mar de en medio, y un puente roto arriba. Se sube por las palmeras bajas.
- **Peligros o interacciones:** quien entra al agua va más lento. Sale caminando por la orilla o saltando varias veces. La Tortuga, de un salto. El agua no quita vida.
- **Género:** Dubstep
- **Canción:** Steel Resolve, hasta tener la suya.

#### Granja

- **Visual:** Pixel art.
- **Distribución:** 4 pisos
- **Peligros o interacciones:**
  - **Lodo:** hay 2 charcos. En ellos no se puede correr y se camina a la mitad de velocidad.
  - **Paja:** hay 2 montones. Protege de un solo golpe y vuelve a aparecer después de 24 beats.
- **Género:** 8 bit o mas retro.
- **Canción:** Cerezos y Bambú. Los demás escenarios usan Steel Resolve hasta tener la suya.

## 8. Modos y progresión

**Modos de juego (descripción, jugadores, prioridad):**

1vs1 online (p2), Historia (P1) y 1vsPC (P0)

**Reglas del combate 1vs1:** se eligen en el menú, bajo "Combate 1vs1", y se mantienen en la revancha y al volver a elegir peleador.

- **Musical:** el ritmo decide la fuerza de los golpes (5.1). La práctica usa estas reglas.
- **Libre:** pelea normal, con la música al fondo y más baja. El ritmo no cambia nada: todos los golpes valen igual, el daño no crece y ninguno se encadena antes de recuperarse. La barra sube con cada golpe que conecta y se llena con 12 golpes. No hay medidor del ritmo, combos de la canción ni datos de ritmo en los resultados.
- **Lanzamiento:** gana quien saca al rival del escenario. Cada golpe suma porcentaje, y con más porcentaje se sale volando más lejos. A tiempo, el golpe 1 sujeta y el 2 lanza; fuera de tiempo apenas empujan. Hay doble salto, 3 vidas y un solo escenario, un agujero negro que a ratos jala todo hacia un lado y toma el estilo de uno de los dos personajes al azar. Todavía no tiene golpe especial ni diferencias de movimiento entre personajes.

**CPU (niveles y comportamiento):**

Debe atacar, moverse y cubrirse, hace ataques especiales y usa el escenario a su favor. Guarda la barra de ritmo hasta la mitad, y a mayor dificultad usa más el golpe especial y araña más rápido.

**Desbloqueables:**

Pequeños accesorios y cambios en colores y posible vestimenta, escenarios y personajes nuevos conforme se complete la historia.

**Álbum:** guarda lo que el jugador va descubriendo, con foto y una breve descripción. No bloquea a ningún personaje ni escenario que ya se pueda elegir.

| Sección | Recuadros | Se desbloquea |
|---|---|---|
| Personajes | 12 | Al ganar con él o vencerlo |
| Escenarios | 12 | Al terminar una pelea ahí |
| Objetos | 60 | Pendiente |
| Combos | 12 | Al completarlo |
| Canciones | 12 | Al terminar una pelea con ella. Se puede escuchar en el álbum |
| Logros | 12 | Pendiente |
| Secretos | 4 | Pendiente. No dan pistas |

Lo bloqueado muestra "?" y una pista. Las estampas nuevas llevan una marca hasta que se ven, y los resultados dicen cuántas hubo. La práctica y "Cómo jugar" solo desbloquean combos.

**Tutorial (qué enseña y en qué orden):**

"Cómo jugar", en el menú: una práctica guiada, Lobo contra Lobo en el escenario de lava. Muestra una instrucción corta a la vez y avanza al cumplirla.

1. Caminar, correr y saltar
2. Conectar los dos golpes
3. Golpear 4 veces a tiempo
4. Conectar 3 golpes seguidos a tiempo
5. Bloquear un golpe
6. Usar el golpe especial, con la barra llena

No hay tiempo y nadie pierde. Enter salta un paso y el rival solo ataca en el 5. Al terminar se elige combate, práctica o menú. Usa las reglas de la pelea musical y la dificultad guardada.

## 9. Mundo y narrativa

**Premisa:**

Cada especie animal tiene su propia población separada del resto, algunas especies suelen catalogarse como depredadores y ciertas especies como presas.

Una especie presa se le conoce como pacífica, que defiende su población de los depredadores.

Una especie depredadora se conoce por querer invadir y gobernar poblaciones presas.

**Tono:**

Cada especie busca únicamente su permanencia, dependiendo el personaje elegido para arrancar el modo historia, siempre creerá ser el personaje “bueno” y verá a las demás especies como los villanos.

**Introducción:** un latido en la oscuridad pinta el cielo a pinceladas, como en *La noche estrellada*, y las estrellas forman a las cuatro bestias. De una zona oscura sale la Tierra, y sigue un vuelo sobre océano, hielo, desierto, sabana y volcanes. Después las cuatro llegan en plena tormenta a la colina del parque central; un rayo enciende la espada y cada una toma su pose. La cámara sube al cielo, aparece el nombre del juego y de ahí baja hasta el mapa, con el nombre arriba. Un narrador cuenta por qué se separaron las especies. Dura unos 56 segundos y se puede saltar.

**Música de la introducción:** primero solo el latido; con la Tierra empieza "When All Started", que termina en la colina, y con el nombre del juego entra la canción del mapa.

**Mapa:** 12 tierras separadas por ríos y un lago. Al pasar por un pueblo se lee su frase. Por ahora elegirlo no hace nada.

| Tierra | Paisaje | Estado |
|---|---|---|
| Atenas | Montañas nevadas y templos | Se puede elegir |
| Nohara | Cerezos y bambú | Se puede elegir |
| Corn Valley | Granjas | Se puede elegir |
| Catania | Lava y ruinas | Se puede elegir |
| Parque central | Colina con un fénix de piedra y una espada | Solo se mira |
| Selva, desierto, cristales, pantano, bosque de otoño, playa y ciudad de robots | — | Bloqueadas |

**Ideas futuras para extender la historia:**

Más especies animales como changos en su escenario selvático, se columpian.

Una población que sean robots o aliens, para alargar la historia, aquí, presas y depredadores se deberán unir.

## 10. Interfaz

**Flujo de pantallas:**

Logo de BlackFlow → Menú. Solo al abrir el juego, dura 3 segundos y se salta con cualquier tecla o botón.

Menú → Combate 1vs1 → Musical o Libre → Elegir peleador → Elegir rival → Elegir escenario → Combate → Resultados

Menú → Combate 1vs1 → Práctica → la misma elección → Práctica

Menú → Historia → Introducción → Mapa → Menú

Menú → Álbum → Menú

Menú → Cómo jugar → Combate 1vs1, Práctica o Menú

**Combate 1vs1:** al presionarlo se abren debajo "Musical", "Libre" y "Práctica", en rojo. Volver, o presionarlo otra vez, los cierra.

**Práctica:** suena la canción del combate, sin tiempo ni rounds, y nadie pierde. La barra de ritmo se llena sola. El rival puede quedarse quieto, bloquear o golpear a cada beat, y se ven las teclas y qué tan a tiempo fue cada golpe.

Entre la elección y la pelea no hay cortes: el escenario elegido crece hasta llenar la pantalla, se lee un consejo mientras carga y los peleadores entran corriendo. Los demás cambios de pantalla se tapan con un zarpazo.

**Dificultad:** se ve bajo el rival mientras se elige. Izquierda y derecha cambian de rival, arriba y abajo la dificultad.

**Elección:** la opción del centro es aleatoria, tanto en peleadores como en escenarios. Los bloqueados solo muestran "?".

**Pausa:** detiene la pelea, el tiempo y la música. También se activa sola al salir de la ventana.

- La pantalla queda gris y oscura, como el menú, y la cámara se aleja un poco.
- Opciones: continuar, movimientos, reiniciar, práctica, configuración, elegir peleador y menú principal.
- **Movimientos:** los golpes, combos fijos, especiales, movimientos propios y el combo de la canción de cada personaje, con sus teclas o botones.
  - Abre en el personaje del jugador y se puede cambiar a los otros.
  - El movimiento elegido se ve en un recuadro, hecho con las reglas de la pelea contra el rival actual. Los que dependen de un escenario solo se explican.
  - El combo de la canción sale como "???" hasta descubrirlo. En la práctica se ve siempre.
- Al continuar hay una cuenta de 3, 2, 1 al ritmo de la canción. Luego vuelven la cámara, el color y la música, y la pelea sigue en el mismo punto.

**Resultados:** el ganador aparece a la izquierda en una viñeta de cómic, roja si es P1 y azul si es P2, con su pose de victoria y su frase. A la derecha, el tiempo de pelea y, de cada jugador, rounds ganados, mejor combo, porcentaje de golpes a tiempo y daño recibido.

**Música del menú:** una canción al azar, distinta de la anterior. Al terminar empieza otra. Las luces y el color siguen los momentos de cada canción.

**Fondos del menú:** uno al azar, distinto del anterior y sin relación con la canción. Cambia al abrir el menú y con cada canción nueva, mientras todo está oscuro. Se mueven un poco, casi nada a oscuras, y cada uno guarda algo que solo se ve sin luz:

| Fondo | Con luz | A oscuras |
|---|---|---|
| Clásico | Lava, granja y cerezos divididos | Lava, agua, luciérnagas y pétalos |
| Lava | Mar de lava al atardecer, con ruinas | Grietas y ríos encendidos |
| Cerezos | El templo destruido bajo una luna rosa | Zarpazos que brillan y unos ojos entre los montes |
| Duelo en la granja | El Cerdo de cerca, con el puño en llamas, y el Lobo al fondo; día soleado | Tormenta con rayos |
| Cielo | Jardín del templo sobre las nubes | La constelación del Águila |
| Granja | El granero tranquilo y el Cerdo asomado en el lodo | Fiesta en el granero, con luces a ritmo |

**HUD (qué se muestra y dónde):**

En la parte superior: cara, nombre, vida, barra de ritmo y rounds ganados de cada jugador (P1 y P2), y al centro el tiempo del round y el medidor del ritmo. El combo aparece solo cuando existe. Ayuda visual de combos ya descubiertos abajo a la izquierda. Las teclas o botones no se muestran durante el combate, solo en la práctica.

**Opciones:**

La configuración se abre desde el menú principal y desde la pausa, y se guarda al momento:

- Volumen general, de la música y de los efectos
- Gráficos:
  - Pantalla completa o ventana
  - Resolución automática, 720p, 1080p o 1440p. En ventana cambia su tamaño
  - Límite de 60, 120, 144, 240 o 360 FPS, o sin límite, y sincronización vertical
  - Estilo visual: mezclados o solo pixel art
  - Fuerza de los efectos: apagada, sutil, normal o fuerte. Cambia el tamaño y la duración de los rastros y cuánto salpican. Apagada, cada quien conserva su estilo, pero no pinta el escenario
  - Contorno de los personajes con el color de cada jugador: no, delgado o grueso
- Calibración: el juego toca un pulso, el jugador lo sigue de oído y se propone el ajuste. También se cambia a mano
- Controles: la tecla y el botón de cada acción. Si ya estaba en uso, las dos se intercambian. También la vibración y restaurar los iniciales
- Accesibilidad:
  - Destellos normales, reducidos o apagados
  - Sacudida de la cámara
  - Colores para daltonismo. "¡PRONTO!" y "¡TARDE!" llevan además una flecha a su lado
  - Ritmo visual grande: medidor más grande y los bordes de la pantalla laten con cada beat
  - Movimiento del menú: sí o no

**Mandos:** todo el juego se usa con mando. En los menús, las flechas, Enter, Esc y los botones A y B funcionan siempre, aunque se cambien los controles. Los textos muestran la tecla o el botón de lo último que se usó. Si el mando se desconecta, la pelea se pausa.

Pendiente: idioma.

## 11. Arte

**Estilo cómic:** solo al inicio y al final de la pelea y en el choque, para que siga siendo especial: los retos, "¡A PELEAR!" en cada round, la viñeta del golpe que gana y la del ganador. En el choque, las líneas de velocidad del inicio rodean la pantalla. Durante el resto de la pelea no hay palabras ni viñetas, salvo el nombre de un combo fijo junto a la vida.

**Frases:** retadoras y distintas por personaje. Cada uno tiene dos o más para el inicio, una para el golpe que gana y una para la victoria. Son texto, no dibujo, para poder traducirlas. Los retos salen una vez, antes del primer round, y se saltan con cualquier botón.

| Personaje | Inicio | Golpe que gana | Victoria |
|---|---|---|---|
| Lobo | "¿AUUUÚN crees que podrás ganar?", "Te voy a dejar ¡AUUULLANDO!" | "¡A morder el polvo!" | "¡AUUUÚN te falta ritmo!" |
| Panda | "¿BAILAMOS? Intenta seguir mis pasos.", "Hoy bailas ¡A MI RITMO!" | "¡Fin de la danza!" | "¡BRAVO! Ahora, a comer." |
| Águila | "El viento sabe ¡QUIÉN GANA!", "Respira hondo... ¡Y VUELA!" | "¡Que te lleve el viento!" | "LA CALMA también golpea." |
| Tortuga | "Sin prisa... ¡PERO SIN PAUSA!", "Trae toalla. ¡VA A LLOVER!" | "¡Al agua con todo!" | "Lenta en tierra. ¿Y QUÉ?" |
| Cerdo | "¡OINC, OINC! ¿Eso es todo lo que traes?", "Hoy sales de aquí ¡BIEN FRITO!" | "¡Directo al lodo!" | "¡OINC! ¡Te quemaste solo!" |

- **Estilo y referencias:** Varía por personaje. El Lobo y el Cerdo son pixel art, el Águila es de acuarela, el Panda, de figuras planas y la Tortuga, de gomita. Cada escenario tiene el estilo de su personaje.
- **Rastros:** cada personaje pinta el escenario con su estilo al pasar, y también con lo que lanza: cuadros que aparecen uno a uno, agua que corre, confeti que cae en su sitio o gomita que avanza como una gota. Se borran a los pocos segundos y en un escenario de su mismo estilo no se notan. Se ven desde la elección de personaje y escenario. No cambian nada de la pelea, y la lava que cae siempre se ve igual, porque hace daño. En el menú principal quedan pendientes.
- **Paleta:** Varía por personaje, pero en menú y demás pantallas del juego es muy saturado y colores vivos, aunque se mezclan estilos.
- **Resolución y escala de sprites:** 64x64 solo para el cerdo (pixel art). Los demás personajes, por definir según su estilo.
- **Animaciones por personaje:** Sí
- **Efectos visuales:** En exceso.

## 12. Audio

- **Autor o herramienta:** Suno para la música. Los efectos se generan con código propio.
- **Estilo de los efectos:** retro, cortos y sin tapar la música.
- **Golpe a tiempo:** suena un toque agudo al empezar el golpe, solo con los del jugador, para saber de oído que va al ritmo.
- **Golpes, defensa y escenario:** cada golpe, el bloqueo, la guardia rota, el K.O. y cada objeto de los escenarios tienen su sonido. El golpe que gana la partida suena más fuerte.

## 13. Requisitos técnicos

- **Equipo mínimo:** Ryzen 3 con 12gb de ram mínimo + gtx 1650 ó Ryzen 5 + 12gb de ram.
- **FPS y resolución objetivo:** Máximo 1440p a 360hz.
- **Latencia máxima aceptable:** Indefinida.
- **Guardado de datos:** Local.
- **Online:** A futuro 1vs1 (P2) y leaderboards. El núcleo del combate se programa desde el inicio preparado para ello (ver [arquitectura](arquitectura.md)).
- **Idiomas:** Español, Inglés, Francés, Portugués y Japonés.

## 14. Producción

### 14.1 Hitos

- **Prototipo:** Enero, 2027
- **Alfa:** Febrero, 2027
- **Beta:** Marzo, 2027
- **Lanzamiento:** Mayo, 2027

### 14.2 Esfuerzo estimado

170 horas de desarrollo hasta el lanzamiento de la primer versión en mayo, 2027.

### 14.3 Riesgos (copiar por cada riesgo)

#### Música difícil de adaptar

- **Probabilidad:** Media
- **Impacto:** Crítico
- **Plan:** Adecuar modos de juego y personalizar canciones o cambiarlas.

#### Estilos visuales no combinan

- **Probabilidad:** Media
- **Impacto:** Alto
- **Plan:** Adecuar personajes y colores del juego o como última opción que todos los personajes compartan estilo pixel art.

#### Online fuera de alcance

- **Probabilidad:** Alta
- **Impacto:** Medio
- **Plan:** Posponerlo hasta tener una versión sin bugs y buen rendimiento.
