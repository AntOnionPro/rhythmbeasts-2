class_name PatioScreen
extends Control
## Kim learns to use his staff: Mei throws bamboo and he breaks it. It cannot be lost.

const TOWN_SCENE := "res://src/story/nohara/nohara_screen.tscn"
const MENU_SCENE := "res://src/ui/main_menu.tscn"
## The part of the story that ends here.
const PART := "practice"
const FADE := 1.6
const SILENCE_DB := -40.0
const HURT_SHAKE := 2.5
const SHAKE_FALL := 12.0
## The keys of the last hits do nothing with the results, for this long.
const READY_TIME := 0.8

@export var song: SongData
@export var break_sound: SoundData
@export var swing_sound: SoundData
@export var throw_sound: SoundData
@export var perfect_sound: SoundData
@export var hurt_sound: SoundData

var game: HarvestGame
var beat := 0.0

var _has_ended := false
var _end_age := 0.0
var _is_leaving := false
var _thrown := 0

@onready var _music: Conductor = %Music
@onready var _music_volume := _music.volume_db
@onready var _sounds: SoundPlayer = %Sounds
@onready var _view: PatioView = %Patio
@onready var _pause: StoryPause = %StoryPause


func _ready() -> void:
	_pause.menu_requested.connect(func() -> void: Transition.change_scene(MENU_SCENE, _music))
	_music.set_song(song, false)
	start()


func start() -> void:
	game = HarvestGame.new(song.bpm, PatioChart.NOTES)
	_view.game = game
	_view.has_ended = false
	_has_ended = false
	_end_age = 0.0
	_thrown = 0
	_music.volume_db = _music_volume
	_music.play_from_beat(PatioChart.START_BEAT)
	show_beat(PatioChart.START_BEAT)


func _process(delta: float) -> void:
	_view.shake = maxf(_view.shake - SHAKE_FALL * delta, 0.0)
	if _has_ended:
		_end_age += delta
		show_beat(beat + delta * song.bpm / 60.0)
	else:
		show_beat(_music.get_beat_position())


func _unhandled_input(event: InputEvent) -> void:
	if _has_ended:
		if _end_age < READY_TIME:
			return
		if event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"ui_cancel"):
			leave()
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
	if _thrown < game.notes.size() and beat >= game.notes[_thrown].x - PatioChart.FLIGHT:
		_thrown += 1
		_sounds.play(throw_sound)
	if beat >= PatioChart.END_BEAT and not _has_ended:
		_end()
	_view.show_beat(beat)


func leave() -> void:
	if _is_leaving:
		return
	_is_leaving = true
	Transition.change_scene(TOWN_SCENE, _music)


func _react(index: int) -> void:
	if not game.is_cut(index):
		_sounds.play(hurt_sound)
		if Settings.has_shake:
			_view.shake = HURT_SHAKE
		Controls.vibrate(0.5, 0.15)
		return
	_sounds.play(break_sound)
	if game.results[index] == HarvestGame.Result.PERFECT:
		_sounds.play(perfect_sound)


func _end() -> void:
	_has_ended = true
	_view.has_ended = true
	Progress.finish(PART)
	var tween := create_tween()
	tween.tween_property(_music, "volume_db", SILENCE_DB, FADE)
	tween.tween_callback(_music.stop)
