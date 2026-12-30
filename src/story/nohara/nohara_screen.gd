class_name NoharaScreen
extends Control
## First chapter: Kim wakes up, walks around Nohara and hears what they say, until he goes to
## harvest the bamboo. Then Sugi waits for him in the dojo and, at night, the council.

const HARVEST_SCENE := "res://src/story/harvest/harvest_screen.tscn"
const DOJO_SCENE := "res://src/story/dojo/dojo_screen.tscn"
const COUNCIL_SCENE := "res://src/story/council/council_screen.tscn"
const PATIO_SCENE := "res://src/story/patio/patio_screen.tscn"
const RIVER_SCENE := "res://src/story/river/river_screen.tscn"
const MENU_SCENE := "res://src/ui/main_menu.tscn"
const NEIGHBOR := 1
const OLD_ONE := 2
const SELLER := 3
const CHILD := 4
## They have to be heard before going to work.
const RUMORS: Array[int] = [OLD_ONE, SELLER, CHILD]
const NAMES: Array[String] = ["KIM", "VECINA", "ANCIANO", "VENDEDORA", "NIÑO"]
const DAWN := Color(0.62, 0.6, 0.86)
## Of the song of the town, per second.
const BEATS := 76.0 / 60.0
const LOCKED_TEXT := "Está cerrado con llave. Quizá alguien la perdió por aquí."
const KEY_TEXT := "¡Encontraste una llave! Abre cualquier cofre cerrado."
const PIER_VIEW := Vector2(1700, 1470)
const HOME_VIEW := Vector2(780, 900)
const WALK_SPEED := 62.0
## Frames of the face, and how long each one is shown.
const STARTLE: Array[Vector2] = [
	Vector2(4, 0.12), Vector2(5, 0.09), Vector2(6, 0.09), Vector2(5, 0.35)
]
const LOOK_AT_BAMBOO: Array[Vector2] = [
	Vector2(7, 0.14), Vector2(8, 0.9), Vector2(9, 0.55), Vector2(10, 0.3)
]
## He opens his mouth, pushes the bamboo, bites, and chews on each side.
const BITE: Array[Vector2] = [
	Vector2(0, 0.16),
	Vector2(1, 0.1),
	Vector2(2, 0.18),
	Vector2(3, 0.15),
	Vector2(4, 0.15),
	Vector2(3, 0.15),
	Vector2(4, 0.15),
]
## First frame of each bite.
const BITES: Array[int] = [11, 16, 21]
const SWALLOW: Array[Vector2] = [
	Vector2(26, 0.2),
	Vector2(27, 0.24),
	Vector2(28, 0.17),
	Vector2(29, 0.17),
	Vector2(28, 0.17),
	Vector2(29, 0.17),
	Vector2(27, 0.2),
	Vector2(30, 0.35),
	Vector2(31, 0.45),
	Vector2(32, 0.9),
]
const CRUNCHES: Array[int] = [13, 18, 23]
const CHEWS: Array[int] = [15, 20, 25, 26, 28]
const GULP := 30
## What is told the first time, and what is told later.
const TALKS: Dictionary[int, Array] = {
	NEIGHBOR: ["Por fin. Antes de ir al campo pasa por la plaza, que todos andan nerviosos."],
	OLD_ONE:
	[
		"Antes los niños jugaban en el parque Central con los de otros pueblos.",
		"Ahora ni nos saludamos.",
	],
	SELLER:
	[
		"Anoche volvieron las luces de la playa. Tres destellos y oscuridad. Tres destellos y oscuridad.",
		"Eso es una clave de guerra.",
	],
	CHILD: ["Mi papá dice que son depredadores. ¿Tú has visto uno?"],
}
const LATER: Dictionary[int, String] = {
	NEIGHBOR: "¡El campo está al oeste, en el bambú que está detrás del arco rojo!",
	OLD_ONE: "Qué ruidosos eran esos niños... Cómo los extraño.",
	SELLER: "Tres destellos... ¿Y si esta noche son cuatro?",
	CHILD: "Cuando sea grande voy a ir a ver.",
}
## What the neighbor says after the harvest, and after the dojo.
const TO_THE_DOJO := "¿Ya volviste? La maestra Sugi te espera en el dojo, la pagoda de la plaza."
const AFTER_THE_DOJO := "¿Le aguantaste una pelea a Sugi? Hana te busca en la casa del consejo."
const AFTER_THE_COUNCIL := "¿Y ese bastón? No, no me digas. Yo no vi nada."
const NO_RAFT := "El río está tranquilo. No hay ninguna balsa."
const COUNCIL_CLOSED := "La casa del consejo está cerrada. Se reúnen de noche."
const COUNCIL_OVER := "Ya no hay nadie. Solo quedan platos vacíos."
const DOJO_CLOSED := "El dojo está cerrado. Primero, el bambú."
const SIGN_TEXT := "PUENTE AL PANTANO. Cerrado hasta nuevo aviso. Por orden del consejo."
## While walking, the keys are at the top.
const HINTS_TOP := -334.0
## Pixels of the town for each one of the screen where the counter is.
const VIEW_SCALE := 0.75
const NOT_YET := "Se oyen voces en el pueblo. Quizá convenga escucharlas antes de trabajar."

@export var song: AudioStream
@export var knock_sound: SoundData
@export var door_sound: SoundData
@export var chew_sound: SoundData
@export var bite_sound: SoundData
@export var gulp_sound: SoundData
@export var light_sound: SoundData
@export var chest_sound: SoundData
@export var treasure_sound: SoundData
@export var map_sound: SoundData
@export var locked_sound: SoundData

var heard: Array[int] = []

var _is_opening := true
var _is_busy := false
var _is_leaving := false
var _tween: Tween
var _explored := ExploredArea.new("nohara", NoharaLayout.SIZE)
var _places: Array[Vector2] = _get_places()

@onready var _music: AudioStreamPlayer = %Music
@onready var _sounds: SoundPlayer = %Sounds
@onready var _town: NoharaTown = %Town
@onready var _home: KimHome = %Home
@onready var _title: ChapterTitle = %Title
@onready var _dialogue: DialogueBox = %Dialogue
@onready var _marks: TownMarks = %Marks
@onready var _hints: AlbumHints = %Hints
@onready var _view: Control = %View
@onready var _hud: StoryHud = %Hud
@onready var _map: QuickMap = %QuickMap
@onready var _pause: StoryPause = %StoryPause


func _ready() -> void:
	_pause.menu_requested.connect(func() -> void: Transition.change_scene(MENU_SCENE, _music))
	_town.field_reached.connect(_reach_field)
	_town.key_found.connect(_find_key)
	_marks.town = _town
	_marks.hide()
	_home.hide()
	_hud.hide()
	_hud.set_explored(_explored.texture)
	_map.set_explored(_explored.texture)
	var stream := song.duplicate() as AudioStreamOggVorbis
	stream.loop = true
	_music.stream = stream
	if Progress.is_done(HarvestScreen.PART):
		_come_back()
		return
	_hints.show_hints([[Controls.fill("{accept}"), "Saltar"]] as Array[PackedStringArray])
	_play_opening()


func _process(_delta: float) -> void:
	_hints.visible = not _dialogue.is_open and not _map.is_open
	_hud.visible = not _is_opening and not _dialogue.is_open and not _map.is_open
	_update_action()
	if _music.playing:
		_town.follow_beat(_music.get_playback_position() * BEATS)
	if _is_opening:
		return
	_explored.look_around(_town.kim.position)
	_hud.kim_place = _town.kim.position / NoharaLayout.SIZE


func _exit_tree() -> void:
	if not _is_opening:
		_explored.save()


func _unhandled_input(event: InputEvent) -> void:
	if _map.is_open:
		_use_map(event)
	elif event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		_explored.save()
		_pause.open()
	elif event.is_action_pressed(&"map") or _is_map_click(event):
		if not _can_act():
			return
		open_map()
	elif event.is_action_pressed(&"attack_1") or event.is_action_pressed(&"ui_accept"):
		if _dialogue.is_open:
			_dialogue.advance()
		elif _is_opening:
			if event.is_action_pressed(&"ui_accept"):
				skip()
		elif _can_act():
			act()
	else:
		return
	get_viewport().set_input_as_handled()


## Goes to the town, with Kim already awake.
func skip() -> void:
	if not _is_opening or Transition.is_covering:
		return
	Transition.cover(_start_walking)


## Opens the chest, or talks to whoever is close.
func act() -> void:
	if _town.get_chest():
		open_chest(_town.get_chest())
	elif _town.get_neighbor() >= 0:
		talk(_town.get_neighbor())
	elif _town.is_at_sign():
		_is_busy = true
		_town.can_walk = false
		await _dialogue.say("", SIGN_TEXT)
		_is_busy = false
		_town.can_walk = true
	elif _town.is_at_dojo():
		_enter(DOJO_SCENE, "" if Progress.is_done(HarvestScreen.PART) else DOJO_CLOSED)
	elif _town.is_at_council():
		_enter_council()
	elif _town.is_at_pier():
		_enter(RIVER_SCENE, "" if Progress.is_done(PatioScreen.PART) else NO_RAFT)


func open_chest(chest: TreasureChest) -> void:
	_is_busy = true
	_town.can_walk = false
	_town.kim.turn_to(chest.position - _town.kim.position)
	if chest.is_locked and Progress.get_keys() == 0:
		_sounds.play(locked_sound)
		await chest.shake()
		await _town.kim.shake_head()
		await _dialogue.say("", LOCKED_TEXT)
		_is_busy = false
		_town.can_walk = true
		return
	_sounds.play(chest_sound)
	# It is saved before the coins fly, not to lose them.
	if chest.is_locked:
		Progress.unlock_chest(chest.id, chest.coins, chest.rubies)
	else:
		Progress.open_chest(chest.id, chest.coins)
	await chest.open()
	_sounds.play(treasure_sound)
	await _wait(0.45)
	var place := chest.position + _town.position - Vector2(6, 26)
	_hud.collect(chest.coins, place * VIEW_SCALE)
	while _hud.is_collecting():
		await get_tree().process_frame
	_hud.count_rubies()
	chest.empty()
	_is_busy = false
	_town.can_walk = true


func _find_key(key: LostKey) -> void:
	_is_busy = true
	_town.can_walk = false
	Progress.find_key(key.id)
	_sounds.play(treasure_sound)
	await _dialogue.say("", KEY_TEXT)
	_is_busy = false
	_town.can_walk = true


func open_map() -> void:
	_town.can_walk = false
	_sounds.play(map_sound)
	_map.kim_place = _town.kim.position / NoharaLayout.SIZE
	_map.goals = _hud.goals
	_map.explored_part = _explored.get_part(_places)
	var open := _town.chests.filter(func(chest: TreasureChest) -> bool: return chest.is_open)
	_map.chests = Vector2i(open.size(), _town.chests.size())
	_map.open()


func close_map() -> void:
	_sounds.play(map_sound)
	_map.close()
	_town.can_walk = true


func talk(index: int) -> void:
	_is_busy = true
	_town.can_walk = false
	_town.face_each_other(index)
	if index in heard:
		await _dialogue.say(NAMES[index], _get_later(index), index - 1)
	else:
		for text: String in TALKS[index]:
			await _dialogue.say(NAMES[index], text, index - 1)
		if index == CHILD:
			await _town.kim.shake_head()
			await _dialogue.say(NAMES[index], "Él tampoco.", index - 1)
		heard.append(index)
		_update_goals()
	_is_busy = false
	_town.can_walk = true


func _get_later(index: int) -> String:
	if index == NEIGHBOR and Progress.is_done(CouncilScreen.PART):
		return AFTER_THE_COUNCIL
	if index == NEIGHBOR and Progress.is_done(DojoScreen.PART):
		return AFTER_THE_DOJO
	if index == NEIGHBOR and Progress.is_done(HarvestScreen.PART):
		return TO_THE_DOJO
	return LATER[index]


func has_heard_everything() -> bool:
	return RUMORS.all(func(index: int) -> bool: return index in heard)


func _can_act() -> bool:
	return not _is_opening and not _is_busy and not _is_leaving and not _map.is_open


func _use_map(event: InputEvent) -> void:
	var is_click := event is InputEventMouseButton and event.is_pressed()
	if event.is_action_pressed(&"map") or event.is_action_pressed(&"ui_cancel") or is_click:
		close_map()
	elif event.is_action_pressed(&"attack_1") or event.is_action_pressed(&"ui_accept"):
		_sounds.play(map_sound)
		_map.shows_world = not _map.shows_world


func _is_map_click(event: InputEvent) -> bool:
	var button := event as InputEventMouseButton
	if not button or not button.pressed or button.button_index != MOUSE_BUTTON_LEFT:
		return false
	var rect := _view.get_global_rect()
	return _hud.has_map_at((button.position - rect.position) * 480.0 / rect.size.x)


func _update_action() -> void:
	_marks.has_action = false
	if not _can_act():
		return
	var chest := _town.get_chest()
	var neighbor := _town.get_neighbor()
	_marks.has_action = chest != null or neighbor >= 0 or _town.is_at_sign()
	var is_at_door := _town.is_at_dojo() or _town.is_at_council() or _town.is_at_pier()
	_marks.has_action = _marks.has_action or is_at_door
	if chest:
		_marks.action_place = chest.position
	elif neighbor >= 0:
		_marks.action_place = _town.people[neighbor].position
	elif _town.is_at_sign():
		_marks.action_place = _town.sign_place
	elif _town.is_at_dojo():
		_marks.action_place = NoharaLayout.DOJO_DOOR
	elif _town.is_at_council():
		_marks.action_place = NoharaLayout.COUNCIL_DOOR
	else:
		_marks.action_place = NoharaLayout.PIER


## Middles of the squares where one can be, to know how much is left to see.
func _get_places() -> Array[Vector2]:
	var walkable := NoharaLayout.get_walkable()
	var places: Array[Vector2] = []
	var half := Vector2.ONE * ExploredArea.CELL / 2.0
	for y in floori(NoharaLayout.SIZE.y / ExploredArea.CELL):
		for x in floori(NoharaLayout.SIZE.x / ExploredArea.CELL):
			var place := Vector2(x, y) * ExploredArea.CELL + half
			if walkable.get_bitv(Vector2i(place / NoharaLayout.WALK_CELL)):
				places.append(place)
	return places


func _update_goals() -> void:
	_marks.goals.clear()
	for i in range(1, _town.people.size()):
		if i not in heard and (i != NEIGHBOR or not has_heard_everything()):
			_marks.goals.append(_town.people[i].position)
	if Progress.is_done(HarvestScreen.PART):
		if not Progress.is_done(DojoScreen.PART):
			_marks.goals.append(NoharaLayout.DOJO_DOOR)
		elif not Progress.is_done(PatioScreen.PART):
			_marks.goals.append(NoharaLayout.COUNCIL_DOOR)
		elif not Progress.is_done(RiverScreen.PART):
			_marks.goals.append(NoharaLayout.PIER)
	elif has_heard_everything():
		_marks.goals.append(NoharaLayout.FIELD + Vector2(0, 40))
	_hud.goals.clear()
	for goal in _marks.goals:
		_hud.goals.append(goal / NoharaLayout.SIZE)


func _reach_field() -> void:
	if not _can_act():
		return
	if has_heard_everything():
		_is_leaving = true
		_town.can_walk = false
		Transition.change_scene(HARVEST_SCENE, _music)
		return
	_is_busy = true
	_town.can_walk = false
	await _dialogue.say("", NOT_YET)
	# A few steps back, not to be there again.
	for i in 24:
		_town.walk(Vector2.DOWN, 1.0 / 60.0)
		await get_tree().physics_frame
	_is_busy = false
	_town.can_walk = true


## Without the opening: from the last place where he has been.
func _come_back() -> void:
	heard.assign(range(1, _town.people.size()))
	_start_walking()
	if Progress.is_done(DojoScreen.PART):
		_town.fall_night()
	if Progress.is_done(RiverScreen.PART):
		_town.kim.position = NoharaLayout.PIER
	elif Progress.is_done(CouncilScreen.PART):
		_town.kim.position = NoharaLayout.COUNCIL_DOOR + Vector2(0, 6)
	elif Progress.is_done(DojoScreen.PART):
		_town.kim.position = NoharaLayout.DOJO_DOOR + Vector2(0, 6)
	else:
		_town.hide_master()
		_town.kim.position = NoharaLayout.FIELD + Vector2(0, 44)
	_town.jump_camera(_town.kim.position)


## The practice comes after the council, in its yard.
func _enter_council() -> void:
	if Progress.is_done(PatioScreen.PART):
		_enter(PATIO_SCENE, COUNCIL_OVER)
	elif Progress.is_done(CouncilScreen.PART):
		_enter(PATIO_SCENE, "")
	else:
		_enter(COUNCIL_SCENE, "" if Progress.is_done(DojoScreen.PART) else COUNCIL_CLOSED)


## Goes in, or says why it is closed.
func _enter(scene: String, closed: String) -> void:
	_is_busy = true
	_town.can_walk = false
	if not closed:
		_is_leaving = true
		_sounds.play(door_sound)
		Transition.change_scene(scene, _music)
		return
	await _dialogue.say("", closed)
	_is_busy = false
	_town.can_walk = true


func _start_walking() -> void:
	_is_opening = false
	if _tween:
		_tween.kill()
	_dialogue.close()
	_home.hide()
	_town.show()
	_town.modulate = Color.WHITE
	_town.kim.show()
	_town.people[NEIGHBOR].position = NoharaTown.PEOPLE[NEIGHBOR]
	_town.people[NEIGHBOR].look = Townsperson.Look.DOWN
	_town.follows_kim = true
	_town.kim.position = NoharaLayout.HOME_DOOR + Vector2(0, 8)
	_town.kim.look = Townsperson.Look.DOWN
	_town.jump_camera(_town.kim.position)
	_title.cover = 0.0
	_title.shown = 0.0
	_title.flash = 0.0
	_town.can_walk = true
	_marks.show()
	_hints.position.y = HINTS_TOP
	# What is out of its size is not drawn when it is out of the screen.
	_hints.size.y = AlbumHints.TOP + 20.0
	_update_goals()
	if not _music.playing:
		_music.play()
	var keys := (
		"%s %s %s %s"
		% [
			Controls.get_text(&"jump"),
			Controls.get_text(&"move_left"),
			Controls.get_text(&"move_down"),
			Controls.get_text(&"move_right"),
		]
	)
	_hints.show_hints(
		(
			[[keys, "Caminar"], [Controls.fill("{attack_1}"), "Hablar y abrir"]]
			as Array[PackedStringArray]
		)
	)


## Each wait returns whether the scene goes on: it may have been skipped.
func _play_opening() -> void:
	if not await _show_dawn():
		return
	if not await _wake_up():
		return
	if not await _get_up():
		return
	_start_walking()


## From the river, where the lights are, to the house of Kim.
func _show_dawn() -> bool:
	_town.modulate = DAWN * Color(0.7, 0.7, 0.85)
	_town.jump_camera(PIER_VIEW)
	# He is still asleep, and she is about to knock.
	_town.kim.hide()
	_town.people[NEIGHBOR].position = NoharaLayout.HOME_DOOR
	_town.people[NEIGHBOR].look = Townsperson.Look.UP
	_animate(_title, "cover", 0.0, 1.2)
	if not await _wait(1.3):
		return false
	for i in 3:
		_sounds.play(light_sound)
		_title.flash = 1.0
		_animate(_title, "flash", 0.0, 0.55)
		if not await _wait(0.62):
			return false
	if not await _wait(0.5):
		return false
	_music.play()
	_animate(_town, "camera_target", HOME_VIEW, 5.2, Tween.TRANS_SINE)
	_tween.parallel().tween_property(_town, "modulate", DAWN.lerp(Color.WHITE, 0.45), 5.2)
	_tween.parallel().tween_property(_title, "shown", 1.0, 0.8)
	_tween.parallel().tween_property(_title, "shown", 0.0, 0.8).set_delay(4.2)
	if not await _wait(5.5):
		return false
	_animate(_title, "cover", 1.0, 0.5)
	return await _wait(0.6)


func _wake_up() -> bool:
	_town.hide()
	_home.show()
	_home.light = 0.15
	_animate(_title, "cover", 0.0, 0.7)
	_tween.parallel().tween_property(_home, "light", 0.55, 4.0)
	if not await _wait(3.2):
		return false
	_home.has_visitor = true
	if not await _knock(3):
		return false
	# He does not even move.
	_home.set_close(true, 0)
	if not await _wait(1.5):
		return false
	_home.set_close(false)
	if not await _say(NEIGHBOR, "¡Kim! ¿Otra vez dormido?"):
		return false
	return await _startle()


func _startle() -> bool:
	if not await _knock(3):
		return false
	_home.is_asleep = false
	_home.pose = KimHome.STARTLE
	_home.set_close(true, int(STARTLE[0].x))
	if not await _play_face(STARTLE):
		return false
	_home.set_close(false)
	if not await _say(NEIGHBOR, "¡El bambú no se cosecha solo!"):
		return false
	return await _open_one_eye()


func _open_one_eye() -> bool:
	_home.pose = KimHome.PEEK
	_home.set_close(true, KimHome.FACE_NAP)
	if not await _wait(0.9):
		return false
	if not await _play_face(LOOK_AT_BAMBOO):
		return false
	for first in BITES:
		for step in BITE:
			if not await _show_face(first + int(step.x), step.y):
				return false
	if not await _play_face(SWALLOW):
		return false
	_home.set_close(false)
	_home.pose = KimHome.HAPPY
	return await _wait(0.6)


func _play_face(steps: Array[Vector2]) -> bool:
	for step in steps:
		if not await _show_face(int(step.x), step.y):
			return false
	return true


func _show_face(frame: int, seconds: float) -> bool:
	_home.face = frame
	if frame in CRUNCHES:
		_sounds.play(bite_sound)
	elif frame in CHEWS:
		_sounds.play(chew_sound)
	elif frame == GULP:
		_sounds.play(gulp_sound)
	return await _wait(seconds)


func _get_up() -> bool:
	for step: Array in [
		[KimHome.RISE, 0.35], [KimHome.STAND, 0.25], [KimHome.STRETCH, 0.9], [KimHome.STAND, 0.35]
	]:
		_home.pose = step[0]
		if not await _wait(step[1]):
			return false
	_home.has_visitor = false
	_sounds.play(door_sound)
	_animate(_home, "door", 1.0, 0.55)
	_tween.parallel().tween_property(_home, "light", 1.0, 0.9)
	while _home.kim_x < 396.0:
		_home.kim_x += WALK_SPEED * get_process_delta_time()
		_home.pose = _home.get_walk_pose()
		await get_tree().process_frame
		if not _is_opening:
			return false
	_animate(_title, "cover", 1.0, 0.4)
	if not await _wait(0.45):
		return false
	_home.hide()
	return true


func _knock(times: int) -> bool:
	for i in times:
		_sounds.play(knock_sound)
		_home.knock()
		if not await _wait(0.24):
			return false
	return await _wait(0.6)


func _say(index: int, text: String) -> bool:
	await _dialogue.say(NAMES[index], text, index - 1)
	return _is_opening


func _wait(seconds: float) -> bool:
	# A tween ends with its node, so nothing goes on after leaving.
	var clock := create_tween()
	clock.tween_interval(seconds)
	await clock.finished
	return _is_opening


func _animate(
	object: Object, property: String, value: Variant, time: float, shape := Tween.TRANS_LINEAR
) -> void:
	_tween = create_tween()
	_tween.tween_property(object, property, value, time).set_trans(shape)
