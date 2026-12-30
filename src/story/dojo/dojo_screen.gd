class_name DojoScreen
extends Control
## The first fight of the story: Sugi wants to see what Kim would do on the day they come.

const TOWN_SCENE := "res://src/story/nohara/nohara_screen.tscn"
const MENU_SCENE := "res://src/ui/main_menu.tscn"
## The part of the story that ends here.
const PART := "dojo"
const SPEAKER := "SUGI"
const FACE := 5
const WELCOME: Array[String] = [
	"Entrenamos por si un día vienen por nosotros.",
	"Muéstrame qué harás ese día.",
]
const LOST := "Escuchas con los ojos. Usa los oídos. Otra vez."
const WON := "Pegas fuerte y no presumes. Qué raro."
const WALK_SPEED := 95.0
const TALK_TIME := 0.7
const FADE := 1.6
const SILENCE_DB := -40.0
const CALM_DB := -9.0
const HURT_SHAKE := 3.0
const HIT_SHAKE := 2.0
const FALL_SHAKE := 6.0
const SHAKE_FALL := 12.0
## Beats per second while nobody fights.
const CALM_BEATS := 1.3

@export var song: SongData
@export var calm_song: AudioStream
@export var block_sound: SoundData
@export var dodge_sound: SoundData
@export var kick_sound: SoundData
@export var strong_sound: SoundData
@export var perfect_sound: SoundData
@export var hurt_sound: SoundData
@export var final_sound: SoundData
@export var drum_sound: SoundData

## Without it, the fight waits for [method start].
var has_welcome := true
var game: DojoGame
var beat := 0.0

var _is_fighting := false
var _has_fallen := false
var _has_results := false
var _is_leaving := false

@onready var _music: Conductor = %Music
@onready var _music_volume := _music.volume_db
@onready var _calm: AudioStreamPlayer = %Calm
@onready var _sounds: SoundPlayer = %Sounds
@onready var _world: DojoWorld = %World
@onready var _overlay: DojoOverlay = %Overlay
@onready var _dialogue: DialogueBox = %Dialogue
@onready var _pause: StoryPause = %StoryPause


func _ready() -> void:
	_pause.menu_requested.connect(func() -> void: Transition.change_scene(MENU_SCENE, _music))
	_music.set_song(song, false)
	_overlay.world = _world
	_prepare()
	_calm.stream = calm_song
	_calm.volume_db = CALM_DB
	_calm.play()
	if has_welcome:
		_welcome()


func _process(delta: float) -> void:
	_world.shake = maxf(_world.shake - SHAKE_FALL * delta, 0.0)
	if _is_fighting:
		show_beat(_music.get_beat_position())
	else:
		show_beat(beat + delta * CALM_BEATS)


func _unhandled_input(event: InputEvent) -> void:
	if _dialogue.is_open:
		if event.is_action_pressed(&"attack_1") or event.is_action_pressed(&"ui_accept"):
			_dialogue.advance()
			get_viewport().set_input_as_handled()
			return
	if _has_results:
		if event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"ui_cancel"):
			leave()
		elif event.is_action_pressed(HarvestChart.ACTIONS[HarvestChart.Kick.SPIN]):
			_has_results = false
			Transition.cover(start)
		return
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		_pause.open()
		return
	if not _is_fighting:
		return
	for i in HarvestChart.ACTIONS.size():
		if event.is_action_pressed(HarvestChart.ACTIONS[i]):
			var heard := _music.get_beat_position() - get_calibration_beats()
			press(i as HarvestChart.Kick, heard)


func get_calibration_beats() -> float:
	return Settings.calibration_ms / 1000.0 * song.bpm / 60.0


## The fight, from its beginning.
func start() -> void:
	_prepare()
	_calm.stop()
	_world.scene = DojoWorld.Scene.FIGHT
	_world.talk = 0.0
	_world.kim_walk = -DojoWorld.PLACE
	_is_fighting = true
	_overlay.is_fighting = true
	_music.volume_db = _music_volume
	_music.play_from_beat(DojoChart.START_BEAT)
	_sounds.play(drum_sound)
	show_beat(DojoChart.START_BEAT)


func press(kick: HarvestChart.Kick, at: float) -> void:
	var index := game.press(kick, at)
	if index < 0:
		_sounds.play(dodge_sound)
		return
	_react(index)


func show_beat(new_beat: float) -> void:
	beat = new_beat
	if _is_fighting:
		var missed := game.pass_time(beat - get_calibration_beats())
		if missed >= 0:
			_react(missed)
		if beat >= DojoChart.FALL_BEAT and not _has_fallen and game.is_won():
			_has_fallen = true
			if game.is_cut(game.results.size() - 1):
				_sounds.play(final_sound)
				_shake(FALL_SHAKE)
	_world.show_beat(beat)
	_overlay.show_beat(beat)
	if _is_fighting and game.is_lost():
		_lose()
	elif _is_fighting and beat >= DojoChart.END_BEAT:
		_win()


func leave() -> void:
	if _is_leaving:
		return
	_is_leaving = true
	Transition.change_scene(TOWN_SCENE, _music)


func _prepare() -> void:
	game = DojoGame.new(song.bpm)
	_world.game = game
	_world.is_happy = false
	_overlay.game = game
	_overlay.has_results = false
	_has_fallen = false
	_has_results = false


func _react(index: int) -> void:
	if not game.is_cut(index):
		_sounds.play(hurt_sound)
		_shake(HURT_SHAKE)
		Controls.vibrate(0.5, 0.15)
		return
	match DojoChart.MOVES[index].y:
		DojoChart.Move.BLOCK:
			_sounds.play(block_sound)
		DojoChart.Move.LOW, DojoChart.Move.HIGH:
			_sounds.play(kick_sound)
		DojoChart.Move.SPIN, DojoChart.Move.FLY:
			_sounds.play(strong_sound)
			_shake(HIT_SHAKE)
		_:
			_sounds.play(dodge_sound)
	if game.results[index] == HarvestGame.Result.PERFECT:
		_sounds.play(perfect_sound)


func _shake(strength: float) -> void:
	if Settings.has_shake:
		_world.shake = strength


func _welcome() -> void:
	_world.scene = DojoWorld.Scene.TALK
	_world.talk = 1.0
	_world.kim_walk = DojoWorld.DOOR
	await _wait(0.5)
	while _world.kim_walk < -DojoWorld.PLACE:
		await get_tree().process_frame
		var step := WALK_SPEED * get_process_delta_time()
		_world.kim_walk = minf(_world.kim_walk + step, -DojoWorld.PLACE)
	await _wait(0.4)
	for text in WELCOME:
		await _dialogue.say(SPEAKER, text, FACE)
	_world.scene = DojoWorld.Scene.BOW
	var tween := create_tween().set_parallel()
	tween.tween_property(_calm, "volume_db", SILENCE_DB, 1.1)
	tween.tween_property(_world, "talk", 0.0, 1.1).set_trans(Tween.TRANS_SINE)
	await tween.finished
	start()


func _lose() -> void:
	_stop_fight()
	_world.scene = DojoWorld.Scene.LOST
	await _lower_camera()
	await _dialogue.say(SPEAKER, LOST, FACE)
	Transition.cover(start)


func _win() -> void:
	Progress.finish(PART)
	_stop_fight()
	_world.scene = DojoWorld.Scene.TALK
	_world.is_happy = true
	await _lower_camera()
	await _dialogue.say(SPEAKER, WON, FACE)
	_overlay.has_results = true
	_has_results = true


func _stop_fight() -> void:
	_is_fighting = false
	_overlay.is_fighting = false
	var tween := create_tween()
	tween.tween_property(_music, "volume_db", SILENCE_DB, FADE)
	tween.tween_callback(_music.stop)
	_calm.volume_db = SILENCE_DB
	_calm.play()
	tween.tween_property(_calm, "volume_db", CALM_DB, FADE)


func _lower_camera() -> void:
	var tween := create_tween()
	tween.tween_property(_world, "talk", 1.0, TALK_TIME).set_trans(Tween.TRANS_SINE)
	await tween.finished
	await _wait(0.4)


func _wait(seconds: float) -> void:
	# A tween ends with its node, so nothing goes on after leaving.
	var clock := create_tween()
	clock.tween_interval(seconds)
	await clock.finished
