class_name HarvestScreen
extends Control
## Prototype of the bamboo harvest: the lesson of rhythm of the first chapter.

const TOWN_SCENE := "res://src/story/nohara/nohara_screen.tscn"
## The part of the story that ends here.
const PART := "harvest"
const MAP_SCENE := "res://src/ui/story/story_screen.tscn"
const MENU_SCENE := "res://src/ui/main_menu.tscn"
const SONG_FADE := 2.5
const SILENCE_DB := -40.0
const HURT_SHAKE := 3.0
const FALL_SHAKE := 5.0
const SHAKE_FALL := 12.0

@export var song: SongData
@export var cut_sound: SoundData
@export var perfect_sound: SoundData
@export var miss_sound: SoundData
@export var fall_sound: SoundData
@export var swing_sound: SoundData

var game: HarvestGame
var beat := 0.0

var _has_fallen := false
var _has_ended := false

@onready var _music: Conductor = %Music
@onready var _music_volume := _music.volume_db
@onready var _sounds: SoundPlayer = %Sounds
@onready var _world: HarvestWorld = %World
@onready var _overlay: HarvestOverlay = %Overlay
@onready var _results: HarvestResults = %Results
@onready var _pause: StoryPause = %StoryPause


func _ready() -> void:
	_pause.menu_requested.connect(func() -> void: Transition.change_scene(MENU_SCENE, _music))
	_music.set_song(song, false)
	start()


func start() -> void:
	game = HarvestGame.new(song.bpm)
	_world.game = game
	_world.bpm = song.bpm
	_overlay.game = game
	_overlay.world = _world
	_overlay.has_ended = false
	_results.hide()
	_has_fallen = false
	_has_ended = false
	_music.volume_db = _music_volume
	_music.play_from_start()
	show_beat(0.0)


func _process(delta: float) -> void:
	_world.shake = maxf(_world.shake - SHAKE_FALL * delta, 0.0)
	if _has_ended:
		# The song is over, but Kim goes on eating.
		show_beat(beat + delta * song.bpm / 60.0)
	else:
		show_beat(_music.get_beat_position())


func _unhandled_input(event: InputEvent) -> void:
	if _has_ended:
		if not _results.is_ready():
			return
		if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
			_leave()
		elif event.is_action_pressed(&"ui_accept"):
			Transition.change_scene(TOWN_SCENE, _music)
		elif event.is_action_pressed(HarvestChart.ACTIONS[HarvestChart.Kick.SPIN]):
			Transition.cover(start)
		return
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		_pause.open()
		return
	for i in HarvestChart.ACTIONS.size():
		if event.is_action_pressed(HarvestChart.ACTIONS[i]):
			var heard := _music.get_beat_position() - get_calibration_beats()
			press(i as HarvestChart.Kick, heard)


func get_calibration_beats() -> float:
	return Settings.calibration_ms / 1000.0 * song.bpm / 60.0


func press(kick: HarvestChart.Kick, at: float) -> void:
	var index := game.press(kick, at)
	if index < 0:
		_sounds.play(swing_sound)
		return
	_react(index)


func show_beat(new_beat: float) -> void:
	beat = new_beat
	var missed := game.pass_time(beat - get_calibration_beats())
	if missed >= 0:
		_react(missed)
	if beat >= HarvestChart.FALL_BEAT and not _has_fallen:
		_has_fallen = true
		_sounds.play(fall_sound)
		_shake(FALL_SHAKE)
	if beat >= HarvestChart.END_BEAT and not _has_ended:
		_end()
	_world.show_beat(beat)
	_overlay.show_beat(beat)


func _react(index: int) -> void:
	if not game.is_cut(index):
		_sounds.play(miss_sound)
		_shake(HURT_SHAKE)
		Controls.vibrate(0.5, 0.15)
		return
	_sounds.play(cut_sound)
	if game.results[index] == HarvestGame.Result.PERFECT:
		_sounds.play(perfect_sound)


func _shake(strength: float) -> void:
	if Settings.has_shake:
		_world.shake = strength


func _end() -> void:
	_has_ended = true
	Progress.finish(PART)
	_overlay.has_ended = true
	_results.open(game)
	var tween := create_tween()
	tween.tween_property(_music, "volume_db", SILENCE_DB, SONG_FADE)
	tween.tween_callback(_music.stop)


func _leave() -> void:
	StoryScreen.starts_in_map = true
	Transition.change_scene(MAP_SCENE, _music)
