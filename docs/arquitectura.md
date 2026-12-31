# Arquitectura

**Estado:** propuesta para el prototipo.

Define cómo se organiza el código del juego. Las reglas de juego están en el [GDD](gdd.md) y el motivo de cada una, en las [especificaciones](especificaciones.md). Si este documento y el GDD se contradicen en una regla, manda el GDD.

## 1. Principios

1. **El combate es una simulación independiente.** Recibe órdenes y produce un estado, sin usar nodos, audio ni animaciones.
2. **Mismas órdenes, mismo resultado.** La simulación es determinista: es la base del online, y también facilita las pruebas y las repeticiones.
3. **La música marca el tiempo del jugador.** Cada golpe se mide contra la posición real del audio que está escuchando.
4. **Lo visual solo observa.** Personajes, escenario, cámara, sonido y HUD muestran el estado, nunca lo cambian.
5. **El contenido son datos.** Agregar una canción o ajustar un golpe no debería requerir cambios en el código.
6. **Preparar el online no es programarlo.** El núcleo queda listo, pero no se escribe código de red hasta que toque.

## 2. Vista general

```mermaid
flowchart LR
    Player[PlayerController] -->|órdenes| Sim
    Cpu[CpuController] -->|órdenes| Sim
    Net[Rival en línea, a futuro] -.->|órdenes| Sim
    Conductor -->|momento del golpe| Player
    Sim[FightSimulation] --> State[FightState]
    State --> Views[Personajes, escenario y cámara]
    State --> HUD
    Sim -->|eventos| Views
    Conductor -->|beat| Views
```

Hay tres partes:

| Parte | Qué hace | Puede usar nodos |
|---|---|---|
| **Simulación** | Movimiento, golpes, combos, daño, rounds | No |
| **Entrada** | Convierte teclas, CPU o red en órdenes | Sí |
| **Presentación** | Animaciones, luces, sonido, cámara, HUD | Sí |

## 3. Simulación

### 3.1 Funcionamiento

`FightSimulation` avanza a 60 pasos por segundo. En cada paso recibe una orden por jugador, actualiza `FightState` y devuelve los eventos ocurridos (golpe conectado, combo roto, KO...) para que la presentación reaccione.

`FightState` contiene **todo** lo necesario para continuar la pelea: número de paso, posiciones, velocidades, estados, vida, combos, patrones en curso, proyectiles, peligros del escenario, fase de la partida y azar. Se puede copiar y restaurar en cualquier momento.

### 3.2 Reglas para que sea determinista

Dentro de la simulación:

- **Tiempo en pasos**, no en segundos ni `delta`.
- **Números enteros** para posición, velocidad, vida y daño. Los decimales pueden dar resultados distintos en cada equipo. Las posiciones se guardan en centésimas de píxel.
- **Colisiones propias** con rectángulos, sin `CharacterBody2D` ni `Area2D`. La física de Godot no garantiza el mismo resultado en dos equipos ni permite volver atrás. Pisos, paredes y golpes rectangulares bastan para este juego.
- **Azar con semilla guardada en el estado**, por ejemplo para las cascadas de lava. Nunca `randf()` ni similares.
- **Nada de** `Time`, `Input`, audio, nodos ni animaciones. La duración de un golpe viene de sus datos, no de su animación.
- **Orden fijo:** los golpes de ambos jugadores se resuelven a la vez, sin ventaja para el jugador 1.

### 3.3 Órdenes

Una orden (`FighterCommand`) es un dato pequeño con:

- botones presionados: moverse, saltar, bloquear, golpes 1 y 2, y la mano del golpe especial;
- **la posición de la canción, en milisegundos, en que se presionó el golpe**.

Los controles usan acciones de Godot (`move_left`, `move_right`, `jump`, `attack_1`, `attack_2`, `attack_3`, `attack_3_other`, `block`), nunca teclas fijas, para poder reasignarlas.

`Controls` (`src/input/controls.gd`) guarda la tecla y el botón de cada acción y los pone en `InputMap` al empezar. También convierte la palanca en la cruceta, sabe qué se usó último y escribe los textos: `Controls.fill("GOLPES: {attack_1}")`. En los menús se usan las acciones `ui_*`, que nunca cambian, y `pause` está separada de `ui_cancel` porque el botón B bloquea en la pelea.

### 3.4 Estados del personaje

```mermaid
stateDiagram-v2
    [*] --> Libre
    Libre --> Aire: saltar
    Aire --> Libre: aterrizar
    Libre --> Atacando: golpe
    Aire --> Atacando: golpe
    Atacando --> Libre: termina
    Libre --> Bloqueando: bloquear
    Bloqueando --> Libre: soltar
    Bloqueando --> Disparado: 5 golpes bloqueados
    Disparado --> Libre: cae
    Libre --> Golpeado: recibe daño
    Aire --> Golpeado: recibe daño
    Atacando --> Golpeado: recibe daño
    Libre --> Especial: teclas alternadas o presionadas
    Especial --> Libre: termina
    Especial --> Golpeado: recibe daño
    Golpeado --> Libre: se recupera
    Atacando --> Invocando: completa el combo de las llamas
    Invocando --> Libre: termina
    Libre --> Hundiéndose: baja sobre el lodo
    Hundiéndose --> BajoTierra
    BajoTierra --> Saliendo: elige o pasan 4 beats
    Saliendo --> Libre: termina
    Golpeado --> KO: vida en 0
    Bloqueando --> KO: vida en 0
```

"Libre" incluye estar quieto, caminar y correr. "Disparado" no puede actuar ni recibir daño. Cada personaje está en un solo estado a la vez, guardado como `enum`; "Aire" no necesita uno propio, porque es estar libre sin tocar el piso.

### 3.5 Combos y daño

`FightSimulation.mode` dice con qué reglas se pelea. `MatchSetup.mode` lo recibe del menú y la escena de combate se lo da a la simulación, que nunca lee `MatchSetup`. No cambia durante la partida, así que no está en `FightState`: en línea, ambos equipos deben tener el mismo. La práctica siempre es musical.

| Regla | `MUSICAL` | `FREE` |
|---|---|---|
| Golpe fuera de tiempo | Mitad de daño (`FightEvent.is_weak`), no aturde, no empuja ni gasta la defensa | No existe: todos valen igual |
| Encadenar antes de recuperarse | Solo si el golpe fue a tiempo y conectó | Nunca |
| Varios golpes en el mismo beat | Solo cuenta el primero que se presiona | Cuentan todos |
| Daño por combo | Crece hasta x2 | No crece |
| Barra | Desde el 3er golpe seguido a tiempo | Cada golpe que conecta; hacen falta 50 % más (`FREE_HITS_PERCENT`) |
| Combos de la canción | Sí | No |

`FighterState.pressed_half_beat` guarda el momento del último golpe presionado, aunque no haya salido. Una nota a medio beat de un patrón es otro momento, así que no choca con esa regla.

En `FREE`, `attack_on_time` siempre es verdadero: así el tambor, los rastros y el combo funcionan sin casos aparte.

Lo que sigue es de la pelea musical.

`ComboTracker` lleva la cuenta de cada jugador:

| Golpe | Efecto en el combo |
|---|---|
| A tiempo y conecta | Suma 1 |
| A tiempo y el rival lo bloquea | No suma ni rompe |
| A tiempo, pero al aire | Se rompe |
| Fuera de tiempo, o segundo golpe del mismo beat | Se rompe |
| Recibir un golpe sin bloquearlo | Se rompe |
| Pasar 30 pasos (0.5 s) sin golpear, desde que termina el último golpe | Se rompe |

`DamageCalculator` calcula el daño con enteros:

```text
porcentaje = 100                              si el combo es menor que 3
porcentaje = min(100 + 10 × (combo − 2), 200) desde 3
daño = daño base × porcentaje / 100           (/ 3 si el rival bloquea, / 2 si es fuera de tiempo)
```

`combo` incluye el golpe actual si suma. Un golpe bloqueado usa el porcentaje que ya tenía el combo.

| Combo | 1 | 2 | 3 | 4 | 5 | ... | 12 o más |
|---|---|---|---|---|---|---|---|
| Multiplicador | x1 | x1 | x1.1 | x1.2 | x1.3 | ... | x2 |

**Barra de ritmo y golpe especial:** `SpecialMove` tiene las reglas y `SpecialData` los valores de cada personaje. La barra va de 0 a 1200 en `FighterState.meter`; `hot_meter` es la parte ganada con lava, que se gasta al final.

- Cada tecla alternada deja un arañazo pendiente, que sale cuando pasó el tiempo mínimo desde el anterior. Así la velocidad de las teclas manda, pero con un tope igual para todos.
- El rival atrapado se mueve con `drag_speed`, la misma velocidad que el atacante, y no puede caer de una orilla antes que él.
- Los arañazos usan los eventos `HIT` y `BLOCK` con el golpe 3.

**Reglas del Águila:** cada una tiene su clase y solo usa `FightState` y `FighterState`.

- `Flight` da el segundo brinco y el planeo a quien tenga `CharacterData.can_fly`, y no lo deja golpear al caer. `StageData.has_high_winds` lo hace subir más y caer más lento.
- `WindMove` levanta o aturde al rival, con los valores de `WindData`, que extiende `SpecialData`. Cada peleador tiene un `WindState`. Usa el golpe 6 en los eventos. Los estados `LIFTED` y `STUNNED` no se cortan con un golpe.
- `SkyHunt` lleva la caza: `x` y `y` son las de la sombra y `FighterState.altitude` la altura del Águila sobre ella. Empieza cuando se completa un `SongPattern` con el efecto `HUNT`.

**Reglas de la Tortuga y la playa:**

- `StageData.bed` es el suelo principal cuando sube y baja, como la orilla: una línea de puntos, y `get_bed_y` da su altura en cada lugar. `StageData.water` es el agua que lo cubre.
- `Swim` da el movimiento en el agua. `CharacterData.can_swim` dice quién es rápido en ella, y `FighterState.is_in_water` quién está dentro.
- `WaterMove` lanza la burbuja y la ola, con los valores de `WaterData`, que extiende `SpecialData`. Cada peleador tiene un `WaterState`. Usa el golpe 7 en los eventos.
- `AcidStorm` lleva la tormenta, con su estado en `FightState`. Empieza con el efecto `STORM` y daña con el evento `ACID`. Cualquier plataforma sobre la cabeza del rival es un techo.

`HitEffects` tiene lo que le pasa a quien recibe un golpe y `SongEffects` lo que hacen los combos de la canción.

**Reglas del Panda:** cada una tiene su clase y solo usa `FightState` y `FighterState`.

- `FanMove` lanza, deja caer y devuelve los abanicos, con los valores de `FanData`, que extiende `SpecialData`. Cada peleador tiene dos `FanState`. Usa el golpe 5 en los eventos.
- `StageData.fan_return_steps` dice cuánto tardan en volver solos. En 0 hay que recogerlos.
- `PetalDance` cuenta los beats del baile y mueve sus `PetalGust`. Empieza cuando se completa un `SongPattern` con el efecto `PETALS`.
- `CharacterData.speed_percent` cambia la velocidad al caminar y correr.

**Reglas del Cerdo:** cada una tiene su clase y solo usa `FightState` y `FighterState`.

- `FireballMove` carga y lanza el fuego, con los valores de `FireballData`, que extiende `SpecialData`. Usa el golpe 4 en los eventos.
- `FloorFlames` lleva los pisos que arden (`flame_floors`) y su paso (`flame_steps`). Empieza cuando se completa un `SongPattern` con el efecto `FLAMES`.
- `Burrow` lleva el viaje bajo tierra. Mientras está dentro, `x` es la del charco donde está la flecha.

`FightSimulation.set_characters` da a cada peleador los golpes, el especial y las reglas de su personaje.

### 3.6 Partida

```mermaid
stateDiagram-v2
    [*] --> Entrada
    Entrada --> Pelea
    Pelea --> Choque: ambos golpean de cerca
    Choque --> Pelea
    Pelea --> MuerteSubita: tiempo agotado y misma vida
    Choque --> MuerteSubita: ambos sin vida
    Pelea --> FinDeRound: KO o tiempo agotado
    Choque --> FinDeRound: KO de uno
    MuerteSubita --> FinDeRound: solo uno recibe daño
    FinDeRound --> Entrada: nadie tiene 2 victorias
    FinDeRound --> FinDePartida: alguien tiene 2 victorias
    FinDePartida --> [*]
```

`MatchRules` lleva las fases dentro de la simulación, medidas en pasos. La entrada dura 4 beats y nadie puede actuar. Cuando empieza un round, la simulación emite un evento y la escena hace saltar la canción 4 beats antes del momento definido en `SongData`, para que la pelea y el drop empiecen juntos.

Todavía no hay muerte súbita: un empate repite el round, también después de un choque.

El choque no es una fase de `MatchRules`: ocurre dentro de la pelea, mientras `FightState.clash.is_active`. `Clash` tiene sus reglas y `ClashState` sus datos, que se copian y comparan con el resto. Mientras dura, el tiempo no baja y no se resuelven otros contactos.

- Un golpe que conecta interrumpe al rival, así que casi nunca conectan los dos en el mismo paso. Por eso cuenta como cruce un golpe fuerte contra alguien que también había atacado, con 8 pasos o menos de diferencia, y que alcanzaba.
- En Musical se comparan los golpes a tiempo con los beats que ya pasaron, y no el número de beat, porque la canción puede repetirse a la mitad.
- Un beat se revisa 2 pasos después del siguiente, para dar tiempo a los golpes que la calibración retrasa.

En muerte súbita la vida deja de importar: pierde el próximo que reciba daño. Si ambos lo reciben en el mismo paso, continúa.

## 4. Ritmo

### 4.1 Conductor

`Conductor` es el nodo que reproduce la canción y el único que sabe en qué momento va el audio. Vive en la escena de combate, no es un autoload.

```gdscript
var position := (
	_player.get_playback_position()
	+ AudioServer.get_time_since_last_mix()
	- AudioServer.get_output_latency()
)
```

- **No se acumula `delta`:** se desfasa de la música con el tiempo.
- **El valor nunca retrocede** entre frames, aunque el cálculo oscile unos milisegundos.
- **Al repetirse la canción**, el audio vuelve al inicio, pero el conteo de beats continúa.
- Emite `beat(index)` para luces y animaciones. **Esa señal no se usa para juzgar golpes**, porque solo llega una vez por frame.

`BeatClock` se mantiene como conversión pura entre beats y segundos.

### 4.2 Juicio de los golpes

1. Al presionar un golpe, `PlayerController` pide a `Conductor` la posición de la canción, le resta la calibración y la guarda en la orden.
2. Dentro de la simulación, `BeatJudge` la compara con el beat más cercano y decide si entra en la ventana. Cuenta los BPM en décimas, para las canciones que no tienen un número entero.

Se juzga **cuando se presiona**, no cuando el golpe impacta: así un golpe lento y uno rápido se tocan igual. Las ventanas son ±120 ms (fácil), ±80 ms (normal) y ±50 ms (difícil).

Cada peleador tiene su propio `BeatJudge`, porque la dificultad solo cambia la ventana del jugador. En línea, ambos equipos deben conocer las dos ventanas.

Como el momento viaja dentro de la orden, ambos equipos obtienen el mismo resultado en línea aunque sus audios no vayan sincronizados.

### 4.3 Patrones de la canción

`PatternTracker` sigue los patrones de cada jugador dentro de la simulación. Un patrón es un `SongPattern`: nombre, personaje que puede hacerlo, daño extra y una lista de posiciones en **medios beats** desde su primera nota. "Ta, ta, ta-ta, ta" es `[0, 2, 4, 5, 6]`:

| Golpe | ta | ta | ta | ta | ta |
|---|---|---|---|---|---|
| Momento | beat 1 | beat 2 | beat 3 | 3 y medio | beat 4 |
| Combo | 1 | 2 | 3 | 4 | 5 + extra |

1. Un patrón puede empezar en cualquier beat, y se siguen a la vez todos los que coincidan con los últimos golpes.
2. Los golpes sobre el beat valen siempre. Uno a medio beat vale solo si algún patrón en curso lo espera ahí; si no, está fuera de tiempo.
3. Si el siguiente golpe no coincide con un patrón, ese patrón se descarta. El combo sigue mientras el golpe sea válido.
4. Cuando un patrón espera un medio beat, la ventana entre esa nota y sus beats vecinos es `min(ventana de la dificultad, 1/4 de beat)`. A 140 BPM, como máximo ±107 ms.
5. Un golpe del patrón debe sumar al combo para avanzar. Al completarlo se aplica su efecto (el rival sale hacia arriba con daño extra, o arden los pisos) y se emite `SONG_COMBO` para el escenario.
6. El golpe que aún no conecta también cuenta para saber qué nota sigue, porque la siguiente se puede presionar antes.

Los patrones están en `StageData`, porque cada escenario tiene su canción. `FighterState.pattern_hits` guarda los medios beats de los últimos golpes: con ellos se siguen todos los patrones a la vez.

Sin la regla 2, machacar botones contaría casi siempre como "a tiempo", porque a 140 BPM solo hay 214 ms entre un beat y su mitad.

### 4.4 Combos fijos y golpes en el aire

`FixedCombos` compara las teclas de los últimos golpes que conectaron (`FighterState.combo_keys`) con los `ComboData` del personaje. Un `ComboData` es un `AttackData`: el último golpe usa sus datos en lugar de los del golpe normal, y `FighterState.finisher` guarda cuál es. `FightSimulation.get_attack()` devuelve el que corresponde, también a la presentación.

- `PatternTracker.is_near_the_end()` evita que un combo fijo interrumpa el de la canción cuando ya pasó de la mitad.
- Las teclas necesitan un par igual y un cambio, y ningún combo puede estar dentro de otro del mismo personaje. Una prueba lo revisa.
- `AirFight` tiene las reglas del aire. Los golpes en el aire (`CharacterData.air_attacks`) deben durar lo mismo que los del piso, porque un golpe puede empezar en uno y terminar en el otro.
- `ComboData.flight_steps` es para lo que se lanza, como el puño del Cerdo: su alcance crece en cada paso y, al pegar, sigue junto al rival hasta `return_step`. `FighterState.thrown_distance` dice dónde está, para dibujarlo justo ahí.
- `Burning` tiene las reglas de quien queda en llamas (`FighterState.fire_steps`). Cada quemadura emite `SCORCH`.
- `ComboData.Effect.OVER` pasa al rival por encima: mientras vuela, los cuerpos no chocan. `calls_fans` regresa los abanicos lanzados, `dizzy_steps` deja al rival como la ráfaga del Águila y un `move_distance` negativo aleja al atacante. Con `carries` el empujón dura lo que se mueve el atacante, para llevarse al rival por delante, y con `pulls` el rival acaba a su lado.
- Al completar un combo se emite `FIXED_COMBO`.
- `AcrobatSkin` es la base de los personajes que ya tienen estos movimientos: elige sus cuadros y muestra lo que rodea al cuerpo (el aire del Lobo, el fuego del Cerdo, los pétalos del Panda, el viento del Águila, el agua de la Tortuga) en una hoja detrás y otra delante. `ImpactRings` y `SpeedLines` usan los dibujos de `CharacterData.rings` y `run_marks`, o aire si no hay. `BodyFire` dibuja las llamas sobre cualquier personaje. `TurtleEffects` dibuja el géiser, que sigue en el escenario aunque la Tortuga ya haya saltado.

Para llegar al medio beat, un golpe 1 o 2 que conecta a tiempo permite que el siguiente interrumpa su recuperación. El golpe 3 no sigue el beat (3.5).

### 4.4 Calibración

La latencia que informa el sistema no siempre incluye la de auriculares Bluetooth o televisores. El jugador ajusta un desfase en milisegundos, que se guarda en su configuración y se resta a cada golpe (4.2).

`CalibrationScreen` lo mide: toca un pulso con otro `Conductor`, el mismo reloj de la pelea, y `CalibrationTest` calcula el valor central de los desfases. Así unos pocos golpes muy lejanos no lo alteran. Si no hay un ritmo claro, pide repetir. Nada se mueve con el pulso, para que se siga solo de oído.

### 4.5 Audio del choque

El choque usa un audio aparte, uno por canción:

- Empieza en el **siguiente beat** desde que se activa el choque.
- Tiene el mismo BPM que la canción y dura un número entero de beats, entre 6 y 8 segundos.
- La canción **sigue avanzando en silencio** y recupera el volumen al terminar. Así el reloj no cambia y los golpes se juzgan igual durante el choque.

Está en `SongData.clash_stream` y dura `Clash.BEATS` (16). `ClashView` lo empieza en el punto exacto del beat, contando la latencia, y mezcla los dos volúmenes en 0.3 segundos. Sin ese audio, la canción sigue. **Los tres actuales son provisionales**, sintetizados, hasta tener los definitivos.

## 5. Preparación para el online

El plan es usar **rollback**, la técnica habitual en juegos de pelea: cada equipo avanza sin esperar al rival, predice sus órdenes y, si se equivocó, vuelve al estado anterior y repite los pasos con las correctas.

| Necesita | Ya queda resuelto por |
|---|---|
| Mismo resultado en ambos equipos | Simulación determinista (3.2) |
| Volver atrás | `FightState` se copia y se restaura |
| Repetir varios pasos en un frame | Simulación sin nodos ni animaciones |
| Enviar pocos datos | Solo viajan las órdenes |
| Un rival remoto | Otra fuente de órdenes, igual que la CPU |

**Queda para después:** conexión, predicción, salas, leaderboards y protección contra trampas. Como cada equipo informa el momento de sus golpes, habrá que validarlo.

**La presentación debe tolerar correcciones:** un golpe mostrado puede desaparecer un instante después. Por eso lee el estado en cada frame y usa los eventos solo para efectos breves.

## 6. Datos

Son recursos de Godot (`.tres`) con clases propias que extienden `Resource`:

| Recurso | Contenido |
|---|---|
| `SongData` | Audio, BPM, inicio del primer beat, beat en que empieza la pelea de cada round, partes intensas en beats, género y audio del choque |
| `SongPattern` | Nombre, estampa, personaje, momento de cada golpe en medios beats, efecto y daño de un combo de la canción |
| `ComboData` | Lo de `AttackData`, más nombre, teclas, efecto, daño extra, quemaduras, sonido y el salto o avance de su último golpe |
| `MoveInfo` | Un movimiento como se le explica al jugador: grupo, nombre, texto, teclas y lo que se presiona para mostrarlo |
| `AttackData` | Daño base, pasos de cada fase del golpe, alcance y tiempo de espera |
| `SpecialData` | Golpes para llenar la barra, lo que da la lava, y duración, daño, alcance, velocidad y pausas del golpe especial |
| `CpuData` | Agresividad, defensa y error de ritmo de la CPU, y cuánto y qué tan rápido usa el golpe especial |
| `DifficultyData` | Nombre, color, ventana del jugador y `CpuData` |
| `CharacterData` | Nombre, velocidad, salto, sus `AttackData`, su `SpecialData`, cuánto tarda en cubrirse, si va bajo tierra, su escena visual, la de sus efectos, sus frases y sus dibujos de cómic |
| `MenuBackgroundData` | Capas de un fondo del menú y cuánto le afecta el destello |
| `SoundData` | Archivo, volumen, variación de tono y voces de un efecto |
| `StampData` y `AlbumSection` | Una estampa del álbum, con sus textos e imágenes, y la sección que las reúne |
| `StageData` | Nombre, género, consejo, escena visual, canción, combos y rectángulos de pisos, cascadas de lava, impulsos para saltar, tambor o campana, lodo y paja |

- El menú elige al azar una de las canciones de su lista, y sus luces siguen las partes intensas de cada una. Para agregar otra basta con crear su `SongData` y añadirla a la lista en `main_menu.tscn`.
- El fondo del menú se elige igual (`pick_other`), aparte de la canción. Cada uno es un `MenuBackgroundData` en `data/menu_backgrounds/`: una lista de `MenuLayerData`, de atrás hacia adelante, que dice si la capa se oscurece, brilla o solo sale a oscuras, y cómo se mueve. `MenuBackground` los dibuja sin conocer ninguno. Para agregar otro basta con crear su recurso y añadir la ruta a la lista en `main_menu.tscn`; solo se carga el elegido.
- El arte de los fondos está en `art/menu/gallery/`. `scripts/draw.sh --export fondo` saca las capas del `.ase` y une las que no se mueven. Se dibujan a todo color: el juego los oscurece.
- Las canciones deben tener **BPM constante**, y no más de 180 para que el pulso no pase de 3 destellos por segundo. Si una generada con Suno varía, se corrige o se descarta.
- Los recursos no cambian durante la partida: todo lo que cambia vive en `FightState`.
- La ventaja de escenario es una regla propia de cada personaje. La del Lobo es un valor de su `SpecialData`: cuánta barra le da quemarse.

## 7. Organización de carpetas

El código y las escenas se agrupan por función. Los archivos actuales se mueven cuando se trabaje en ellos, no en un cambio aparte.

```text
assets/          fuentes, música, sonidos e imágenes
data/            recursos .tres: canciones, sonidos, golpes, personajes y escenarios
src/
  simulation/    FightSimulation, FightState, MatchRules, BeatJudge, PatternTracker, ComboTracker,
                 DamageCalculator, SpecialMove, FireballMove, FloorFlames, Burrow,
                 FanMove, PetalDance
  input/         FighterCommand, PlayerController, CpuController, TrainingController
  rhythm/        Conductor, SongClock, BeatClock
  audio/         efectos de sonido
  progress/      lo que el jugador ha desbloqueado
  comic/         letras, globos y viñetas del inicio y del final
  fight/         escena de combate, vistas, HUD, pausa, golpe final y resultados
  launch/        modo de lanzamiento: sus reglas, su CPU, su HUD y el agujero negro
  characters/    FighterSkin y FighterFrames, comunes, y la vista y los efectos de cada personaje
  stages/        vista de cada escenario
  styles/        estilos de dibujo y lo que pinta cada personaje
  ui/            menú, elección de peleador y escenario, transiciones, configuración y piezas comunes
test/unit/       pruebas
```

`simulation/` no puede depender de las carpetas de presentación.

**Autoloads:** `Transition`, para cambiar de pantalla (8.1), `UiSounds`, para los sonidos de los menús (8.6), `Settings`, para la configuración guardada en `user://` (8.7), y `Progress`, para lo que se desbloquea (8.9). Se agrega otro únicamente si varias escenas lo necesitan de verdad.

**Nombres:** código y comentarios en inglés, documentación en español.

## 8. Pantallas

Nada de esta sección cambia la simulación: solo decide qué se muestra y cuándo avanza.

### 8.1 Transiciones

`Transition` es un autoload porque debe seguir en pantalla mientras cambia la escena. `change_scene()` tapa la pantalla con un zarpazo, abre la escena y la descubre. `cover()` hace lo mismo con cualquier cambio, como la revancha. Mientras tapa, ignora las teclas.

El juego empieza en `src/ui/intro/intro.tscn`, el logo de BlackFlow. El menú se carga mientras tanto.

### 8.2 De la elección a la pelea

`MatchSetup` guarda los peleadores y el escenario elegidos. Para que no haya cortes, también entrega la vista del escenario que ya está en pantalla, y la pelea sigue sobre ella. `MatchEntrance` muestra a los peleadores corriendo a su lugar antes de que la partida empiece.

`StageCamera` calcula dónde va el mundo en la pantalla. La usan ambas escenas, así la imagen no salta.

### 8.3 Pausa

`PauseMenu` pausa el árbol de Godot, que detiene a la vez la simulación y el audio. Es el único nodo de la pelea que sigue activo. La cuenta termina en la misma fracción de beat en que se detuvo la canción, para que la música entre a ritmo.

`MovesScreen` es la lista de movimientos. `MoveBook` junta los `MoveInfo` del personaje, sus combos fijos y los de la canción. `MoveDemo` muestra el elegido con otra `FightSimulation` pequeña, separada de la pelea en pausa. Una prueba revisa que cada golpe mostrado alcance al rival.

### 8.4 Golpe final y resultados

- `RoundFinish` da la cámara lenta: la escena avanza la simulación menos veces por segundo. Los pasos son los mismos, así que el resultado no cambia. **En línea** ambos equipos deberán frenar a la vez.
- `MatchStats` cuenta las estadísticas leyendo cada paso y sus eventos. Con rollback solo deberá contar pasos confirmados.
- `MatchResults` las muestra al terminar la partida.

### 8.5 Efectos de cómic

`ComicEffects` reúne los retos, el estallido de cada round, las líneas del choque, la viñeta del golpe que gana y la del ganador. Solo cambian lo que se ve: mientras hay retos o viñeta, la escena no avanza la simulación.

- **Letras:** `ComicFont` guarda cada letra en cinco partes (borde, contorno, lado, relleno y fuego), y `ComicText` pinta una parte completa antes de la siguiente para que ninguna letra tape a la de al lado. `ComicLook` define colores y tamaño.
- **Frases:** están en `CharacterData`. Una línea que empieza con `*` se escribe en grande. Una prueba revisa que quepan y que existan todas sus letras.
- **Dibujos:** cada personaje tiene una hoja con tres cuadros: golpe, golpeado y victoria. Los dos primeros van en tonos de gris y el juego los pinta con el color del jugador.
- **Regenerar el arte:** `art/comic/scripts/go.sh` y el `go.sh` de cada personaje.

### 8.6 Sonidos

- Cada efecto es un `SoundData` en `data/sounds/`: archivo, volumen, variación de tono y cuántas veces puede sonar a la vez. **Para cambiar uno no se toca código.**
- `SoundPlayer` los reproduce por el bus `Effects`. La música va por `Music`.
- `FightSounds` elige los de la pelea leyendo cada paso y sus eventos, y se detiene con la pausa. En línea, una corrección no debe repetir los que ya sonaron.
- `UiSounds` es un autoload, porque los menús también suenan en la pausa y entre dos escenas.
- En una pelea musical, un golpe fuera de tiempo suena con `weak_hit`, apagado, y `WeakSpark` muestra una chispa gris.
- En una pelea libre la música baja 10 dB (`FREE_MUSIC_DROP`), además del volumen de la configuración.
- Un golpe tarda en conectar, así que el sonido de "a tiempo" suena al empezarlo, no al conectar.
- `art/sounds/generate.py` los crea.

### 8.7 Configuración

`Settings` aplica y guarda cada cambio en `user://settings.json`. Lo que falte o esté dañado usa su valor inicial. Las pruebas usan otro archivo.

`SettingsMenu` abre cuatro pantallas: `GraphicsScreen`, `CalibrationScreen`, `ControlsScreen` y `AccessibilityScreen`. Si falta una tecla, está repetida o dañada, ese dispositivo vuelve a sus controles iniciales.

Los efectos leen la accesibilidad al dibujarse, así que cambia al momento, también desde la pausa: `Settings.get_flash_strength()` multiplica los destellos, `has_shake` la sacudida, `has_safe_colors` elige la paleta en `TimingMeter.get_color` y `has_big_rhythm` agranda el medidor y muestra `BeatPulse`. `has_menu_movement` detiene los fondos del menú; en ellos los destellos también controlan los rayos y las luces de la fiesta.

`HitShake` es la sacudida pequeña de cada golpe que conecta, en la pelea y en el modo de lanzamiento: un tirón hacia donde va el golpe que rebota y se apaga en 0.26 s. Es la mitad en los golpes fuera de tiempo y en los zarpazos seguidos, y los bloqueos no la tienen. Solo mueve lo que se ve, sin detener la simulación, para no separar los golpes de la canción.

La dificultad también vive en `Settings`: se cambia al elegir rival, y la pelea la lee al empezar.

Los gráficos usan `Settings.change_graphics()`, que avisa con `graphics_changed` a lo que está en pantalla. En pantalla completa, la resolución cambia el tamaño con el que se dibuja sin mover la interfaz, que siempre mide 1920x1080. Godot no tiene esa opción para la ventana, así que `Settings` lo cambia en `RenderingServer` cada vez que la ventana cambia.

### 8.8 Tutorial

`Tutorial` lleva los pasos y su avance. Solo lee `FightState` y `FightEvent` de cada paso de la simulación, así que no cambia sus reglas. `TutorialPanel` muestra la instrucción y las opciones del final. La escena de combate cambia lo que hace el rival y llena la barra en el último paso. `MatchSetup.is_tutorial` lo abre, sin tocar los peleadores ni el escenario elegidos antes.

### 8.9 Progreso

`Progress` guarda las estampas desbloqueadas en `user://progress.json`, aparte de la configuración, y si cada una ya se vio en el álbum. Una parte dañada se ignora. Las pruebas usan otro archivo.

- Cada estampa tiene un identificador fijo, como `combo/eruption`. No es su nombre visible, que puede cambiar o traducirse. **Cambiarlo hace que los jugadores pierdan esa estampa.**
- Se escribe un archivo nuevo y luego reemplaza al anterior, para no perder todo si el juego se cierra a la mitad.
- Si todavía no hay archivo, trae los combos que las versiones anteriores guardaban en `settings.json`.

### 8.10 Álbum

`AlbumScreen` muestra las secciones de `data/album/`. `AlbumTabs`, `AlbumGrid` y `AlbumSheet` dibujan las pestañas, las estampas y la ficha, en píxeles del arte a escala 3.

- Cada estampa es un `StampData`. Para agregar otra basta con crear su recurso, sus imágenes y añadirla a su sección (`AlbumSection`). Lo que la desbloquea llama a `Progress.unlock` con el mismo identificador.
- `slots` son los recuadros que se ven, aunque todavía no haya estampas. Los contadores solo cuentan las que existen.
- Al terminar una pelea, `fight_test.gd` desbloquea el escenario y la canción; si gana el jugador, también a los dos peleadores. Los combos, al completarlos.
- Los títulos usan la letra del menú con los tonos de `ramps.png`, una fila por sección. Los demás textos usan `album_font`.
- `art/album/scripts/go.sh` crea el arte, la letra y las fotos.

### 8.11 Historia

`StoryScreen` lleva un solo reloj. Primero muestra `StoryIntro`, luego `StoryMap`, y encima los subtítulos de `StoryNarration`. Las tres dibujan según el tiempo que reciben, en píxeles del arte a escala 3, así que cualquier momento se puede probar sin esperar.

- La introducción empieza con un latido (`heartbeat.ogg`) y su canción entra en `INTRO_SONG_TIME`, con la Tierra. El reloj sigue a lo que suena, para que las luces caigan en su golpe aunque el juego se trabe. En `MAP_SONG_TIME`, cuando la canción da su última nota, empieza la del mapa.
- `StoryNight` es el cielo pintado: 11 500 pinceladas en un `MultiMesh`, dentro de un `SubViewport` de 640x360 que solo se dibuja mientras se ve. `night_strokes.gdshader` saca todo de cada pincelada de su número y la lleva por la corriente de `night_flow.png` (dirección en rojo y verde, luz en azul). Las estrellas de las bestias están en `data/story/night_stars.tres`.
- `StoryHill` es la colina de la tormenta. Cada parte tiene un dibujo a oscuras y otro alumbrado, que se mezclan con la luz de los rayos y de la espada. Las bestias usan los cuadros de la pelea con `story_beast.gdshader`.
- Al final la cámara baja de la tormenta al mapa: `StoryIntro.get_fall()` dice cuánto ha bajado, y las dos pantallas se mueven con eso. `StoryStorm` va por encima de ambas con la lluvia, la bruma que tapa la unión y la luz de los relámpagos, que respeta el ajuste de destellos.
- `StoryTitle` es el nombre del juego: llega en la tormenta, se apaga un segundo con dos de los relámpagos (`BLACKOUTS`, con el mismo shader y neón del menú) y sube con la cámara hasta quedar arriba del mapa, también al elegir.
- Al saltar la introducción se tapa la pantalla y el reloj pasa al inicio del mapa, sin narrador.
- Cada tierra es un `StoryZone` en `data/story/`: nombre, frase, dibujo y si está bloqueada. Su dibujo mide lo mismo que el mapa, y de ahí sale qué tierra está bajo el mouse. El orden en `StoryMap.zones` es de atrás hacia adelante.
- `map_zone.gdshader` pone gris a las bloqueadas y oscurece las demás al elegir. `weather.gdshader` recorta la lluvia y la nieve con la forma de su tierra.
- Elegir un pueblo todavía no abre nada: `StoryScreen._choose()` es donde empezará la historia.
- `StoryPause` es aparte de la pausa de la pelea, porque aquí no hay ritmo que retomar.
- `art/story/scripts/go.sh` crea el arte. El cielo pintado, la colina y el latido salen de `night.py`, `hill.py` y `heartbeat.py`.

### 8.12 Estilos

El pixel art es la base: posiciones, cuadros y tiempos salen de él. Los otros estilos son los mismos dibujos a 4 veces su tamaño, en `assets/styles/<estilo>/` con la misma ruta que el original. `ArtStyle` los busca y los carga solo si se van a ver.

- **`FighterLook`** viste a un personaje y elige el shader de sus colores alternos. El pixel art los cambia uno por uno; los dibujos pintados tienen demasiados, así que cada color se mueve con los más cercanos de `CharacterData.painted_colors`.
- **`StyleCanvas`** muestra un escenario, con sus objetos, en su estilo (`StageView.art_style`) y en los que se le pintan encima. En "solo pixel art" todo conserva su material original.
- **`StyleTrail`** guarda en una imagen pequeña dónde pintó cada estilo, con un canal de color para cada uno; la gomita es el blanco, lo que comparten los tres. `styles.gdshaderinc` la lee para mezclar los dibujos. Sin nada pintado, los shaders se saltan casi todo el trabajo.
- **`FighterTrails`** en la pelea y **`SelectStyles`** en la elección pintan por donde pasan los personajes. Solo leen el estado.
- **`StyleLoader`** carga los dibujos grandes en segundo plano desde la elección.

Para agregar un personaje con otro estilo: sus dibujos en la carpeta del estilo, y `art_style`, `drop_colors`, `painted_colors` y `alternate_colors` en sus datos. Para agregar un estilo: además, su valor en `ArtStyle.Kind`, su forma de entrar en `styles.gdshaderinc` y su versión de cada escenario.

### 8.13 Modo de lanzamiento

Se abre en COMBATE 1VS1 > LANZAMIENTO. Gana quien saca al rival del escenario: cada golpe suma porcentaje, y con más porcentaje se sale volando más lejos. A tiempo, el golpe 1 sujeta y el 2 lanza. Cada quien tiene 3 vidas.

- **`LaunchSimulation`** tiene sus propias reglas y su propio estado, `LaunchState`. De la pelea normal solo usa los datos de los golpes, así que cambiar un modo no afecta al otro. Cumple lo mismo que la sección 3.2: enteros, sin nodos, y el azar sale de `LaunchState.next_random()`.
- **`LaunchStage`** dice dónde está cada piso, el tirón y el agujero pequeño según el reloj de la canción. No guarda nada.
- **`BlackHoleView`** dibuja el escenario en 640x360 y lo muestra a través de `lens.gdshader`, que lo curva. `BlackHoleLens` hace la misma cuenta al revés para colocar a los personajes: si cambia uno, cambia el otro.
- El piso son las letras de BEASTS. Están chuecas y se mueven solo a la vista: las reglas ven un piso plano.
- **Estilos:** el escenario empieza en el de uno de los dos personajes, al azar en cada pelea. Como nunca deja de moverse, no tiene dibujos en cada estilo: `smooth.gdshader` y `painted.gdshader` lo pintan en vivo. `LaunchTrails` pinta por donde pasan los personajes, y la pintura cae hacia el agujero.
- `art/stages/blackhole/scripts/dibujar.sh` crea las piezas con LibreSprite.

**Pendiente:** los cinco personajes se mueven igual y no tienen especial ni combos de la canción. Hay un solo escenario.

## 9. Pruebas

Los controles, la accesibilidad y el choque tienen las suyas en `test_controls.gd`, `test_accessibility.gd` y `test_clash.gd`.

| Qué | Cómo |
|---|---|
| Ventanas, patrones, combos, daño, rounds y muerte súbita | GUT, incluidos los límites y el tope de x2 |
| **Determinismo** | GUT: repetir la misma lista de órdenes da el mismo estado final |
| **Volver atrás** | GUT: restaurar un estado y repetir los pasos da el mismo resultado |
| Sincronía entre audio e imagen | A mano, con una escena que muestre el desfase de cada golpe |
| Efectos de cómic | GUT: frases completas, orden, saltos y que la pelea no avance |
| Combos de la canción | GUT: con cada ventana, desde cualquier beat, con golpes bloqueados y sin premiar machacar |
| Pelea musical y libre | GUT: las reglas de cada una, que machacar pierde contra el ritmo en las tres ventanas, y lo que se ve |
| Barra y golpe especial | GUT: cómo sube, defensa, orillas, lava, CPU y copiar el estado a la mitad |
| Cerdo | GUT: carga, defensa, pisos que arden, charcos, CPU y copiar el estado a la mitad |
| Panda | GUT: velocidad, abanicos, baile, sentarse, CPU y copiar el estado a la mitad |
| Águila | GUT: doble brinco, planeo, viento, caza, meditar, CPU y copiar el estado a la mitad |
| Tortuga | GUT: velocidad en tierra y agua, burbuja, ola, tormenta, techos, CPU y copiar el estado a la mitad |
| Modo de lanzamiento | GUT: sujetar y lanzar, vidas, orillas, tirones, agujero pequeño, guardia, CPU y copiar el estado a la mitad |
| Progreso | GUT: guardar, archivos dañados y los combos de versiones anteriores |
| Álbum | GUT: datos completos, textos que caben, moverse, qué se desbloquea y qué no |
| Tutorial | GUT: cada paso, lo que no cuenta, saltarlo, reiniciar y salir |
| Pausa, golpe final y resultados | GUT: no cambian la pelea y vuelven a su estado normal |
| Diversión y balance | Jugando |

Las dos pruebas marcadas se escriben desde el primer paso de la simulación. Si se dejan para después, es difícil encontrar qué rompió el determinismo.

## 10. Alcance del prototipo

Debe responder una pregunta: **¿es divertido pelear al ritmo?**

**Incluye:** Lobo contra Lobo (CPU sencilla), un escenario plano, una canción, golpes 1 y 2, bloqueo, combo básico, vida, tiempo y figuras simples en lugar de arte final.

**No incluye:** golpe 3, combos de la canción, choque, muerte súbita, ventajas de escenario, los demás personajes, modo historia ni código de red.

**Orden sugerido:**

1. `Conductor` y escena para medir el desfase.
2. `FightState` y `FightSimulation` con movimiento, colisiones y pruebas de determinismo.
3. Golpes, bloqueo, `BeatJudge`, `ComboTracker` y `DamageCalculator`.
4. Vista simple de los personajes y HUD.
5. Rounds, vida y tiempo.
6. CPU sencilla.
7. Pruebas de juego y ajuste de ventanas.

## 11. Decisiones

| Decisión | Alternativa descartada | Motivo |
|---|---|---|
| Simulación separada y determinista desde el inicio | Personajes como nodos con física de Godot | Adaptarlos después al online obligaría a rehacer el combate |
| Rollback | Esperar las órdenes del rival en cada paso | El retraso al presionar arruinaría el ritmo |
| Enviar el momento del golpe en la orden | Que cada equipo juzgue con su propio audio | Los resultados no coincidirían |
| Reloj basado en el audio | Sumar `delta` o usar un `Timer` | Se desfasan de la música |
| Juzgar al presionar | Juzgar al impactar | El ritmo cambiaría según el golpe |
| Medios beats válidos solo dentro de un patrón | Que valgan siempre | Machacar botones contaría como ritmo |
| Datos en `.tres` | JSON o constantes | Se editan en Godot y tienen tipos |

**Costo asumido:** hay que programar movimiento y colisiones propias, y separar cada función en simulación y vista.

## 12. Pendientes

No hay reglas pendientes que afecten la arquitectura. Por ajustar jugando: daño base, tiempos de cada golpe, daño extra por patrón y bonificación por variedad.
