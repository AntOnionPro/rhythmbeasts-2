class_name RiverScreen
extends Control
## The end of the first chapter: they leave on a raft, and Kim understands the light before
## anybody else.

const MAP_SCENE := "res://src/ui/story/story_screen.tscn"
const MENU_SCENE := "res://src/ui/main_menu.tscn"
## The part of the story that ends here.
const PART := "river"
## Name and face of each one.
const KIM := ["KIM", 4]
const BO := ["BO", 7]
const MEI := ["MEI", 8]
const WALK_SPEED := 58.0
## Pixels per second of the raft.
const SPEED := 26.0
const PIER_EDGE := 116.0
const LANDING := 26.0
const JUMP_TIME := 0.42
const JUMP_HEIGHT := 16.0
const CALM_DB := -11.0
const SILENCE_DB := -50.0
const RIVER_DB := -20.0
const PADDLE_TIME := 1.55

@export var song: AudioStream
@export var river_sound: AudioStream
@export var splash_sound: SoundData
@export var paddle_sound: SoundData
@export var light_sound: SoundData
@export var knock_sound: SoundData

var _speed := 0.0
var _is_leaving := false
var _paddle_left := 0.0

@onready var _music: AudioStreamPlayer = %Music
@onready var _water: AudioStreamPlayer = %Water
@onready var _sounds: SoundPlayer = %Sounds
@onready var _view: RiverView = %River
@onready var _dialogue: DialogueBox = %Dialogue
@onready var _pause: StoryPause = %StoryPause


func _ready() -> void:
	_pause.menu_requested.connect(func() -> void: Transition.change_scene(MENU_SCENE, _music))
	var stream := song.duplicate() as AudioStreamOggVorbis
	stream.loop = true
	_music.stream = stream
	_music.volume_db = CALM_DB
	_music.play()
	_water.stream = river_sound
	_water.volume_db = RIVER_DB
	_water.finished.connect(_water.play)
	_water.play()
	_play()


func _process(delta: float) -> void:
	_view.travel += _speed * delta
	if _view.mei != &"mei_rows":
		return
	_paddle_left -= delta
	if _paddle_left <= 0.0:
		_paddle_left = PADDLE_TIME
		_sounds.play(paddle_sound)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"attack_1") or event.is_action_pressed(&"ui_accept"):
		if _dialogue.is_open:
			_dialogue.advance()
		elif _view.can_leave:
			leave()
	elif event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		_pause.open()
	else:
		return
	get_viewport().set_input_as_handled()


func leave() -> void:
	if _is_leaving:
		return
	_is_leaving = true
	StoryScreen.starts_in_map = true
	Transition.change_scene(MAP_SCENE, _music)


func _play() -> void:
	await _go_aboard()
	await _see_light()
	await _answer()
	await _disappear()


func _go_aboard() -> void:
	await _wait(0.6)
	await _walk_to(PIER_EDGE)
	# Over the water, to the raft.
	_view.kim = &"kim"
	var from := _view.kim_place
	var to := Vector2(_view.get_raft_corner().x + LANDING, from.y + 4.0)
	var jump := func(part: float) -> void:
		_view.kim_place = from.lerp(to, part) - Vector2(0, JUMP_HEIGHT * 4.0 * part * (1.0 - part))
	var tween := create_tween()
	tween.tween_method(jump, 0.0, 1.0, JUMP_TIME)
	await tween.finished
	_sounds.play(splash_sound)
	_view.is_kim_aboard = true
	_view.kim_place = Vector2(LANDING, 0)
	_view.dip = 5.0
	var settle := create_tween()
	settle.tween_property(_view, "dip", 0.0, 1.1).set_trans(Tween.TRANS_ELASTIC).set_ease(
		Tween.EASE_OUT
	)
	await _wait(0.4)
	await _walk_to(RiverView.KIM_SEAT)
	_view.kim = &"kim"
	await _wait(0.5)
	_view.mei = &"mei_rows"
	create_tween().tween_property(self, "_speed", SPEED, 2.5)
	await _wait(6.0)


func _see_light() -> void:
	create_tween().tween_property(_music, "volume_db", SILENCE_DB, 1.4)
	await _wait(1.4)
	await _flash()
	_view.bo = &"bo_stops"
	_view.mei = &"mei_points"
	_view.kim = &"kim_looks"
	await _wait(0.9)
	await _dialogue.say(MEI[0], "Ahí está. La señal de ataque.", MEI[1])
	_view.mei = &"mei"


## Kim repeats what the light says: three knocks, and nothing.
func _answer() -> void:
	await _wait(0.6)
	await _flash()
	await _wait(1.0)
	for i in CouncilHouse.FLASHES.size():
		_view.kim = &"kim_lifts"
		await _wait(0.34)
		_view.kim = &"kim_knocks"
		_view.add_ripple()
		_sounds.play(knock_sound)
		await _wait(0.36)
	await _wait(1.3)
	_view.mei = &"mei_doubts"
	await _dialogue.say(BO[0], "¿Qué pasa, Kim?", BO[1])
	_view.kim = &"kim_sad"
	await _wait(1.6)
	await _dialogue.say(KIM[0], "...Suena triste.", KIM[1])


func _disappear() -> void:
	Progress.finish(PART)
	_view.kim = &"kim_looks"
	await _wait(0.8)
	_view.mei = &"mei_rows"
	create_tween().tween_property(_music, "volume_db", CALM_DB, 3.0)
	var tween := create_tween().set_parallel()
	tween.tween_property(_view, "drift", 120.0, 6.0).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_view, "night", 1.0, 5.0).set_delay(1.0)
	await tween.finished
	_view.mei = &"mei"
	await _flash()
	await _wait(1.0)
	create_tween().tween_property(_view, "the_end", 1.0, 1.0)
	await _wait(1.8)
	_view.can_leave = true


## Three flashes, and darkness.
func _flash() -> void:
	for start in CouncilHouse.FLASHES:
		_sounds.play(light_sound)
		_view.is_flashing = true
		await _wait(CouncilHouse.FLASH_TIME)
		_view.is_flashing = false
		await _wait(CouncilHouse.FLASHES[1] - CouncilHouse.FLASH_TIME)


func _walk_to(target: float) -> void:
	_view.kim = &"kim_walks"
	while _view.kim_place.x < target:
		await get_tree().process_frame
		var step := WALK_SPEED * get_process_delta_time()
		_view.kim_place.x = minf(_view.kim_place.x + step, target)


func _wait(seconds: float) -> void:
	# A tween ends with its node, so nothing goes on after leaving.
	var clock := create_tween()
	clock.tween_interval(seconds)
	await clock.finished
