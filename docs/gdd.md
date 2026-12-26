# Rhythm Beasts: documento de diseño de juego (GDD)

- **Versión:** 0.3
- **Última actualización:** Diciembre 26, 2026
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
- **Qué hacemos distinto:** Nuestra cámara no tiene ligeras rotaciones que hace ver 3d el combate, solo animaciones de entrada al iniciar un round o al finalizarlo.

#### Metal Hellsinger

- **Qué tomamos:** Ayuda visual para golpes y combos.
- **Qué hacemos distinto:** Nuestra ayuda visual se colocaría abajo a la izquierda de la pantalla, no en el centro y únicamente en repeticiones tras haber descubierto un combo.

## 3. Bucles de juego

- **Por partida:** pantalla de carga → animación de round 1 → combate → animación de round 2 → combate → tras dos victorias de un mismo jugador se finaliza, tras ir empatados en rounds ganados se van al tercero y último → un jugador ve game over y el otro la pantalla dedicada a haber ganado → menú para repelis combate, cambiar personajes, ir a menú principal

## 4. Combate

### 4.1 Controles

- **Moverse:** flechas y awsd
- **Saltar:** espacio, w o flecha arriba
- **Golpe 1:** j
- **Golpe 2:** i
- **Golpe 3 (movimiento propio):** o
- **Bloquear:** p

Todos configurables.

Cada personaje tiene sus propios golpes, uno por tecla. El golpe 3 es siempre su movimiento propio: es más lento o tiene tiempo de espera antes de poder repetirse.

### 4.2 Movimiento

**Velocidad:**

- tocar para moverse → caminar
- tocar 2 veces rapido para moverse → correr
- **Plataformas y límites del escenario:** todo el escenario siempre está visible en pantalla, si se distancian los jugadores, se hace zoom out.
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

Cada combo consiste en haber golpeado al ritmo de la música debida. No pide teclas específicas: se puede usar cualquier golpe y no depende del personaje.

- **Combo básico:** 3 o más golpes seguidos conectados sobre el beat. No tiene límite de golpes.
- **Daño:** los golpes 1 y 2 hacen daño normal. Desde el 3er golpe se suma 10% del daño base por cada golpe (x1.1, x1.2, x1.3...) hasta un máximo de x2, que se alcanza en el golpe 12.
- **Golpe fuera de ritmo:** rompe el combo y el daño vuelve al normal.
- **Golpe al aire:** si no conecta, rompe el combo aunque se haya dado a tiempo.
- **Golpe bloqueado:** no cuenta para el combo, pero tampoco lo rompe.
- **Recibir un golpe:** rompe el combo propio. Bloquearlo no.
- **Dejar de golpear:** el combo se pierde 0.5 segundos después de que termina el último golpe.
- **Combos de la canción:** cada canción tiene 2 o 3 patrones rítmicos propios, definidos a mano (por ejemplo "ta, ta, ta-ta, ta"). Completar uno da daño extra y una reacción fuerte del escenario. El jugador los descubre jugando y después aparecen en la ayuda visual.
- **Golpes entre beats:** un golpe a medio beat solo cuenta a tiempo si es la siguiente nota de un patrón de la canción que el jugador ya viene siguiendo. En otro caso, está fuera de ritmo.
- **Inicio y abandono de un patrón:** puede empezar en cualquier beat. Dejarlo a medias y seguir sobre el beat no rompe el combo.
- **Encadenar golpes:** si un golpe 1 o 2 conecta, el siguiente puede interrumpir su final para alcanzar el medio beat.
- **Variedad:** alternar los golpes 1, 2 y 3 da una pequeña bonificación, repetir siempre el mismo no.

### 4.5 Victoria

- **Vida:** 300 puntos por jugador
- **Duración y rondas:** al mejor de 3 rondas, cada una durando 120 segundos a lo mucho.
- **Música en cada round:** el primero empieza con la canción desde el inicio. En los siguientes, la canción salta rápido a un momento propio de cada una, casi siempre un drop, que suena justo cuando empieza la pelea. Los 4 beats anteriores son la entrada del round.
- **Qué pasa al acabarse el tiempo:** quien tenga mayor vida gana el round.
- **Empate:** no hay. Si se acaba el tiempo y ambos tienen la misma vida, comienza la muerte súbita: el próximo jugador en recibir daño pierde el round. Si ambos lo reciben a la vez, continúa hasta que solo uno lo reciba. El escenario empieza a colapsar y también trata de hacer daño, de forma distinta en cada escenario.

## 5. Ritmo y música

### 5.1 Regla central

El escenario tiene una canción de fondo, al golpear al ritmo de la canción, el escenario reacciona y el daño que el jugador provoca aumenta.

### 5.2 Percepción del beat

- **Señales visuales:** glow, luces, cada escenario es único y tiene elementos que le distinguen y que interactúan distinto con la música.

### 5.3 Ambos jugadores golpeando al mismo tiempo

Si ambos jugadores están frente a frente, muy juntos, y golpean sin parar al mismo tiempo, comienza el choque. Puede ocurrir en cualquier round, tiempo restante o parte de la canción.

- **Inicio:** la cámara hace zoom a los jugadores, el fondo se oscurece o queda en blanco y negro y en el siguiente beat suena el build up o entrada al drop de la canción, un audio aparte (6 a 8 segundos).
- **Durante el choque:** ambos siguen golpeando y el daño se va acumulando.
- **Si uno falla, se detiene o se cubre:** recibe todo el daño acumulado y sale disparado a un extremo del escenario.
- **Si ninguno se detiene al terminar la entrada al drop:** cada uno recibe la mitad del daño y salen disparados a costados diferentes de la pantalla. Si ambos quedan sin vida, comienza la muerte súbita.
- **Final:** la cámara y el escenario vuelven a su estado normal.

### 5.4 Dificultad (ventana en ms antes o después del beat)

- **Fácil:** ±120 milisegundos
- **Normal:** ±80 milisegundos
- **Difícil:** ±50 milisegundos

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
- **Movimientos propios:** ataque rápido con ambas garras que impide al contrincante moverse
- **Ventaja de escenario:** solo en el de volcanes y lava, sus garras se calientan con cada golpe y va aumentando su daño.
- **Silueta, colores y rasgos:** es gris con blanco, estilo dibujo animado

#### Panda

- **Personalidad:** Bailarín
- **Estilo de juego:** pelea con pasos de baile a distancia.
- **Fortalezas:** Dispara abanicos.
- **Debilidades:** no se mueve ni golpea muy rápido.
- **Identidad musical:** Jpop, Future Funk
- **Movimientos propios:** Dispara a distancia sus 2 abánicos (debe ir por ellos de vuelta)
- **Ventaja de escenario:** solo en el bosque con cerezos y bambú, sus abánicos vuelven solos en unos 3 segundos, sin tener que ir por ellos.
- **Silueta, colores y rasgos:** es blanco y negro, chubby. Sus abánicos son rosa pastel. Al estar quieto, de forma random muerde un poco de bambú para comer.

#### Cerdo

- **Personalidad:** Rebelde, burlesco
- **Estilo de juego:** Pelea a distancia y frente a frente.
- **Fortalezas:** Se puede mover bajo tierra (2 veces por round) y tiene poderes de fuego.
- **Debilidades:** lento para cubrirse.
- **Identidad musical:** 8-bit o mas retro.
- **Movimientos propios:** Dispara a distancia bolas de fuego o hace surgir llamas del suelo, cuando hay lodo en el piso (depende del escenario) se puede mover de un lado a otro bajo tierra.
- **Ventaja de escenario:** solo en la granja puede desplazarse bajo tierra.
- **Silueta, colores y rasgos:** Es rosado, pixel art. suelta partículas con algunos movimientos.

#### Águila

- **Personalidad:** Sabia, Serena.
- **Estilo de juego:** Pelea a distancia.
- **Fortalezas:** doble brinco, caída lenta (Planea)
- **Debilidades:** No ataca mientras cae de su salto.
- **Identidad musical:** Ambiental, coros.
- **Movimientos propios:** Controla el viento, puede hacer levitar a su contrincante o aturdirlo. El aturdimiento dura 1.5 segundos y es exclusivo de este personaje.
- **Ventaja de escenario:** solo en el de cielo, nubes y montañas puede volar o planear más alto.
- **Silueta, colores y rasgos:** color gris con detalles en varios colores, estilo acuarela.

## 7. Escenarios

### 7.1 Ficha

#### Volcanes y lava

- **Visual:** Dibujo animación 2d
- **Distribución:** 3 pisos
- **Peligros o interacciones:** 2 cascadas de lava aleatorias.
- **Género:** Dubstep

#### Cielo, nubes y montañas

- **Visual:** Acuarela
- **Distribución:** 6 pisos
- **Peligros o interacciones:** Pisos cortos en longitud o pequeños saltos, no todo jugador logra subir nuevamente a un piso superior
- **Género:** Ambiental y coros.

#### Bosque con cerezos y bambú

- **Visual:** Chubby
- **Distribución:** 1 piso
- **Peligros o interacciones:** Se puede esquivar un golpe subiéndose a un árbol y saltar desde él.
- **Género:** Future Funk y Jpop.

#### Granja

- **Visual:** Pixel art.
- **Distribución:** 1 piso
- **Peligros o interacciones:** Hay lodo y la paja funciona como escudo de un solo uso.
- **Género:** 8 bit o mas retro.

## 8. Modos y progresión

**Modos de juego (descripción, jugadores, prioridad):**

1vs1 online (p2), Historia (P1) y 1vsPC (P0)

**CPU (niveles y comportamiento):**

Debe atacar, moverse y cubrirse, hace ataques especiales y usa el escenario a su favor.

**Desbloqueables:**

Pequeños accesorios y cambios en colores y posible vestimenta, escenarios y personajes nuevos conforme se complete la historia.

**Tutorial (qué enseña y en qué orden):**

Solo qué botones usar.

## 9. Mundo y narrativa

**Premisa:**

Cada especie animal tiene su propia población separada del resto, algunas especies suelen catalogarse como depredadores y ciertas especies como presas.

Una especie presa se le conoce como pacífica, que defiende su población de los depredadores.

Una especie depredadora se conoce por querer invadir y gobernar poblaciones presas.

**Tono:**

Cada especie busca únicamente su permanencia, dependiendo el personaje elegido para arrancar el modo historia, siempre creerá ser el personaje “bueno” y verá a las demás especies como los villanos.

**Ideas futuras para extender la historia:**

Más especies animales como changos en su escenario selvático, se columpian.

Una población que sean robots o aliens, para alargar la historia, aquí, presas y depredadores se deberán unir.

## 10. Interfaz

**Flujo de pantallas:**

Menú → Combate 1vs1 → Elegir personaje → Elegir escenario → Pantalla de carga y combate

**Música del menú:** una canción al azar, distinta de la anterior. Al terminar empieza otra. Las luces y el color siguen los momentos de cada canción.

**HUD (qué se muestra y dónde):**

Vida de ambos jugadores y tiempo del round en la parte superior de la pantalla. Ayuda visual de combos ya descubiertos abajo a la izquierda. Las teclas o botones no se muestran durante el combate.

**Opciones:**

Configuración gráfica disponible, idioma, teclas pueden configurarse, reiniciar combate, salir al menú, Configurar lo siguiente:

- Accesibilidad
- Destellos y fotosensibilidad
- Daltonismo
- Apoyo visual del ritmo
- Reasignación de controles

## 11. Arte

- **Estilo y referencias:** Varía por personaje.
- **Paleta:** Varía por personaje, pero en menú y demás pantallas del juego es muy saturado y colores vivos, aunque se mezclan estilos.
- **Resolución y escala de sprites:** 32x32 solo para el cerdo (pixel art). Los demás personajes, por definir según su estilo.
- **Animaciones por personaje:** Sí
- **Efectos visuales:** En exceso.

## 12. Audio

- **Autor o herramienta:** Suno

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
