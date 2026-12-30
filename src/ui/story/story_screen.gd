class_name StoryScreen
extends Control
## Story mode: its introduction and the map to choose where it starts. Only some towns have
## something to play yet.

const MENU_SCENE := "res://src/ui/main_menu.tscn"
## The narrator ends, and the map can be used.
const CHOICE_TIME := 76.1
## The same when the introduction was skipped, from the start of the map.
const SKIPPED_CHOICE_TIME := 3.9
## Nothing jumps if the game stops for a moment.
const LONGEST_STEP := 0.1
## The song of the introduction starts with the Earth, after the heart. Its strongest moment, at
## 33.0, falls with the first lightning of the hill.
const INTRO_SONG_TIME := 10.42
## The song of the map starts when the other one has said its last note. Its fifth beat falls with
## the first lightning of the name.
const MAP_SONG_TIME := 48.95
const MAP_SONG_FADE := 1.5
const SILENCE_DB := -40.0
## How much of the distance to the song is corrected per second.
const SYNC_SPEED := 6.0
const SKIP_HINT_PLACE := Vector2(530, -333)
const PAUSE_HINT_PLACE := Vector2(530, 0)

## To come back from what was played, without the introduction.
static var starts_in_map := false

@export var song: SongData

var time := 0.0
var is_skipped := false

@onready var _music: Conductor = %Music
@onready var _music_volume := _music.volume_db
@onready var _intro_music: AudioStreamPlayer = %IntroMusic
@onready var _heart: AudioStreamPlayer = %Heartbeat
@onready var _intro: StoryIntro = %Intro
@onready var _map: StoryMap = %Map
@onready var _storm: StoryStorm = %Storm
@onready var _title: StoryTitle = %StoryTitle
@onready var _narration: StoryNarration = %Narration
@onready var _hints: AlbumHints = %Hints
@onready var _pause: StoryPause = %StoryPause


func _ready() -> void:
	_pause.menu_requested.connect(_leave)
	Controls.changed.connect(_show_hints)
	_music.set_song(song)
	if starts_in_map:
		starts_in_map = false
		_start_map()
		return
	show_time(0.0)
	_show_hints()


func _process(delta: float) -> void:
	var step := minf(delta, LONGEST_STEP)
	var new_time := time + step
	if (_heart.playing or _intro_music.playing) and not is_skipped:
		var away := _get_heard_time() - new_time
		# It never goes back.
		new_time = maxf(new_time + away * minf(step * SYNC_SPEED, 1.0), time)
	_play_songs(time, new_time)
	show_time(new_time)


func _unhandled_input(event: InputEvent) -> void:
	var is_handled := true
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		_pause.open()
	elif _is_accept(event):
		if _map.is_open:
			_choose()
		else:
			skip()
	elif not _map.is_open:
		is_handled = false
	elif Controls.is_menu_pressed(event, &"ui_left", &"move_left", true):
		_map.move(Vector2.LEFT)
	elif Controls.is_menu_pressed(event, &"ui_right", &"move_right", true):
		_map.move(Vector2.RIGHT)
	elif Controls.is_menu_pressed(event, &"ui_up", &"jump", true):
		_map.move(Vector2.UP)
	elif Controls.is_menu_pressed(event, &"ui_down", &"move_down", true):
		_map.move(Vector2.DOWN)
	else:
		is_handled = false
	if is_handled:
		get_viewport().set_input_as_handled()


func show_time(new_time: float) -> void:
	time = new_time
	var is_map := time >= StoryIntro.END_TIME
	_intro.visible = not is_map
	var fall := StoryIntro.get_fall(time)
	_map.visible = fall > 0.0
	if _map.visible:
		_map.position.y = roundf(_map.size.y * (1.0 - fall))
		_map.show_time(time - StoryIntro.END_TIME)
	if not is_map:
		_intro.show_time(time)
	_storm.show_time(time)
	_title.show_time(time)
	_narration.show_time(-1.0 if is_skipped else time)
	var choice := StoryIntro.END_TIME + SKIPPED_CHOICE_TIME if is_skipped else CHOICE_TIME
	if time >= choice and not _map.is_open:
		_map.is_open = true
		_show_hints()


func _play_songs(from: float, to: float) -> void:
	if from <= 0.0 and to > 0.0:
		_heart.play(to)
	if from < INTRO_SONG_TIME and to >= INTRO_SONG_TIME:
		_intro_music.play(to - INTRO_SONG_TIME)
	if from < MAP_SONG_TIME and to >= MAP_SONG_TIME and not _music.playing:
		_music.play_from_start()


## Little by little, because it does not wait for the other one.
func _play_map_song() -> void:
	_music.volume_db = SILENCE_DB
	_music.play_from_start()
	var tween := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	tween.tween_property(_music, "volume_db", _music_volume, MAP_SONG_FADE)


## Second of the introduction that belongs to what is being heard.
func _get_heard_time() -> float:
	var delay := AudioServer.get_output_latency() - AudioServer.get_time_since_last_mix()
	if _intro_music.playing:
		return INTRO_SONG_TIME + _intro_music.get_playback_position() - delay
	return _heart.get_playback_position() - delay


## Goes to the map, without the narrator. Over the map only the narrator is left to skip.
func skip() -> void:
	if is_skipped:
		return
	if time >= StoryIntro.END_TIME:
		is_skipped = true
		_show_hints()
	else:
		for player: AudioStreamPlayer in [_heart, _intro_music]:
			if player.playing:
				Transition.fade_out_copy(player, Transition.COVER_TIME)
				player.stop()
		Transition.cover(_start_map)


func _start_map() -> void:
	is_skipped = true
	_heart.stop()
	_intro_music.stop()
	if not _music.playing:
		_play_map_song()
	show_time(StoryIntro.END_TIME)
	_show_hints()


func _choose() -> void:
	if _map.selected and _map.selected.scene:
		UiSounds.play(UiSounds.stage)
		Transition.change_scene(_map.selected.scene, _music)
	elif _map.selected:
		UiSounds.play(UiSounds.locked)


func _show_hints() -> void:
	_hints.visible = _map.is_open or not is_skipped
	_hints.position = PAUSE_HINT_PLACE if _map.is_open else SKIP_HINT_PLACE
	var hint: PackedStringArray = [Controls.fill("{accept}"), "Saltar"]
	if _map.is_open:
		hint = [Controls.get_button_text(JOY_BUTTON_START) if Controls.is_pad else "ESC", "Pausa"]
	var hints: Array[PackedStringArray] = [hint]
	_hints.show_hints(hints)


func _leave() -> void:
	var heard: AudioStreamPlayer = _music
	for player: AudioStreamPlayer in [_heart, _intro_music]:
		if player.playing:
			heard = player
	Transition.change_scene(MENU_SCENE, heard)


static func _is_accept(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		return button.pressed and button.button_index == MOUSE_BUTTON_LEFT
	return Controls.is_menu_pressed(event, &"ui_accept", &"attack_1")
