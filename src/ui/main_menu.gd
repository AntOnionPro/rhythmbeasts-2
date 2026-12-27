extends Control
## Main menu: arranges the options in a curve, handles the available ones and
## lights up the scene with the music.

## Vertical distance between options. Leaves room for one of them to grow.
const OPTION_SPACING := 78.0
## How far the middle of the curve is from the ends.
const CURVE_DEPTH := 150.0
const SELECT_SCENE := "res://src/ui/select/select_screen.tscn"
const TITLE_PULSE := 0.04
const BEAT_BOOST := 0.05
const FLASH_BOOST := 0.45
## Brightness of the unavailable options while the menu is dark.
const DARK_OPTION_BRIGHTNESS := 0.5
## Beats that the glow takes to fade in and out while the menu is dark.
const GLOW_CYCLE := 8.0

## Kept when the menu is closed, so that it opens with a different one.
static var _last_song: SongData

## One of them is chosen at random each time.
@export var songs: Array[SongData] = []

var _timeline: MenuTimeline

@onready var _options: Control = %Options
@onready var _versus_option: MenuOption = %VersusOption
@onready var _practice_option: MenuOption = %PracticeOption
@onready var _settings_option: MenuOption = %SettingsOption
@onready var _quit_option: MenuOption = %QuitOption
@onready var _settings: SettingsMenu = %SettingsMenu
@onready var _music: Conductor = %Music
@onready var _background: TextureRect = %Background
@onready var _glow: Control = %Glow
@onready var _dividers_glow: TextureRect = %DividersGlow
@onready var _title: TextureRect = %Title
@onready var _title_neon: TextureRect = %TitleNeon


func _ready() -> void:
	_versus_option.pressed.connect(_open_selection.bind(false))
	_practice_option.pressed.connect(_open_selection.bind(true))
	_settings_option.pressed.connect(_open_settings)
	_settings.closed.connect(_close_settings)
	_quit_option.pressed.connect(get_tree().quit)
	_arrange_options()
	_music.finished.connect(_play_another_song)
	_play_another_song()


func _process(_delta: float) -> void:
	_light_up(_music.get_song_position(), _music.get_beat_position())


func _unhandled_input(event: InputEvent) -> void:
	if _settings.visible or get_viewport().gui_get_focus_owner():
		return
	if event.is_action_pressed("ui_down"):
		_select(0)
	elif event.is_action_pressed("ui_up"):
		_select(-1)


func _open_selection(is_practice: bool) -> void:
	MatchSetup.is_practice = is_practice
	Transition.change_scene(SELECT_SCENE, _music)


func _open_settings() -> void:
	_options.hide()
	_settings.open()


func _close_settings() -> void:
	_options.show()
	_settings_option.grab_focus_quietly()


func _play_another_song() -> void:
	_last_song = pick_song(songs, _last_song)
	_timeline = MenuTimeline.new(_last_song)
	_music.set_song(_last_song, false)
	_music.play()


## Returns a random song that is not the previous one, unless there is no other.
static func pick_song(from: Array[SongData], previous: SongData) -> SongData:
	var others := from.filter(func(song: SongData) -> bool: return song != previous)
	return others.pick_random() if others else previous


func _select(index: int) -> void:
	(_options.get_child(index) as MenuOption).grab_focus()
	get_viewport().set_input_as_handled()


func _arrange_options() -> void:
	var last := _options.get_child_count() - 1
	for i in _options.get_child_count():
		# Goes from -1 in the first option to 1 in the last one.
		var t := 2.0 * i / last - 1.0
		var anchor := Vector2(-CURVE_DEPTH * (1.0 - t * t), (i - last) * OPTION_SPACING)
		var option: MenuOption = _options.get_child(i)
		option.place_at(anchor)
		option.set_tint(float(i) / last)


func _light_up(song_position: float, beat_position: float) -> void:
	var light := _timeline.get_light(song_position)
	var build_up := _timeline.get_build_up(song_position)
	# Strongest on the beat, gone before the next one.
	var pulse := pow(1.0 - fposmod(beat_position, 1.0), 3.0)
	var boost := pulse * BEAT_BOOST + _timeline.get_flash(song_position) * FLASH_BOOST

	for item: TextureRect in [_background, _title]:
		(item.material as ShaderMaterial).set_shader_parameter("light", light)
		(item.material as ShaderMaterial).set_shader_parameter("boost", boost)
	_title.scale = Vector2.ONE * (1.0 + TITLE_PULSE * pulse * light)

	# Between songs even the glow goes out.
	var dark := (1.0 - light) * _timeline.get_presence(song_position)
	_title_neon.modulate.a = dark * _get_glow(beat_position, 0.0, pulse, build_up)
	for i in _glow.get_child_count():
		var phase := float(i) / _glow.get_child_count()
		var glow := _get_glow(beat_position, phase, pulse, build_up)
		(_glow.get_child(i) as TextureRect).modulate.a = dark * glow
	# The dividers keep beating when everything has color.
	_dividers_glow.modulate.a = maxf(_dividers_glow.modulate.a, light * pulse)

	var brightness := lerpf(DARK_OPTION_BRIGHTNESS, 1.0, light)
	for option: MenuOption in _options.get_children():
		(option.material as ShaderMaterial).set_shader_parameter("brightness", brightness)


## Slow breathing that turns into a pulse on each beat when the song is about to break.
func _get_glow(beat_position: float, phase: float, pulse: float, build_up: float) -> float:
	var breath := 0.7 + 0.3 * cos(TAU * (beat_position / GLOW_CYCLE + phase))
	return lerpf(breath, 0.4 + 0.6 * pulse, build_up)
