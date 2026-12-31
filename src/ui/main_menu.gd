extends Control
## Main menu: arranges the options in a curve, handles the available ones and
## lights up the scene with the music.

## Vertical distance between options. Leaves room for one of them to grow.
const OPTION_SPACING := 78.0
## The same with the kinds of fight open. They fit because the last option goes down a bit, and
## so the first kind is where the mouse has just pressed.
const OPEN_SPACING := 71.0
const OPEN_DROP := 29.0
## How far the middle of the curve is from the ends.
const CURVE_DEPTH := 150.0
const FIGHT_SCENE := "res://src/fight/fight_test.tscn"
const SELECT_SCENE := "res://src/ui/select/select_screen.tscn"
const STORY_SCENE := "res://src/ui/story/story_screen.tscn"
const ALBUM_SCENE := "res://src/ui/album/album_screen.tscn"
const TITLE_PULSE := 0.04
const BEAT_BOOST := 0.05
const FLASH_BOOST := 0.45
## Brightness of the unavailable options while the menu is dark.
const DARK_OPTION_BRIGHTNESS := 0.5

## Kept when the menu is closed, so that it opens with different ones.
static var _last_song: SongData
static var _last_background := ""

## One of them is chosen at random each time.
@export var songs: Array[SongData] = []
## The same, apart from the song. Only the chosen one is loaded.
@export_file("*.tres") var backgrounds: Array[String] = []

var _timeline: MenuTimeline
var _are_modes_open := false
## The song before this one had another background, so this one has to come out of the black.
var _has_changed_background := false

@onready var _options: Control = %Options
@onready var _versus_option: MenuOption = %VersusOption
@onready var _musical_option: MenuOption = %MusicalOption
@onready var _free_option: MenuOption = %FreeOption
@onready var _launch_option: MenuOption = %LaunchOption
@onready var _practice_option: MenuOption = %PracticeOption
## The ones inside of the first option.
@onready var _mode_options: Array[MenuOption] = [
	_musical_option, _free_option, _launch_option, _practice_option
]
@onready var _tutorial_option: MenuOption = %TutorialOption
@onready var _story_option: MenuOption = %StoryOption
@onready var _album_option: MenuOption = %AlbumOption
@onready var _settings_option: MenuOption = %SettingsOption
@onready var _quit_option: MenuOption = %QuitOption
@onready var _settings: SettingsMenu = %SettingsMenu
@onready var _music: Conductor = %Music
@onready var _background: MenuBackground = %Background
## Hides the background while it changes.
@onready var _shade: ColorRect = %Shade
@onready var _title: TextureRect = %Title
@onready var _title_neon: TextureRect = %TitleNeon


func _ready() -> void:
	_versus_option.pressed.connect(_toggle_modes)
	_musical_option.pressed.connect(_open_selection.bind(FightSimulation.Mode.MUSICAL, false))
	_free_option.pressed.connect(_open_selection.bind(FightSimulation.Mode.FREE, false))
	_launch_option.pressed.connect(_open_selection.bind(FightSimulation.Mode.MUSICAL, false, true))
	_tutorial_option.pressed.connect(_open_tutorial)
	_practice_option.pressed.connect(_open_selection.bind(FightSimulation.Mode.MUSICAL, true))
	_story_option.pressed.connect(Transition.change_scene.bind(STORY_SCENE, _music))
	_album_option.pressed.connect(Transition.change_scene.bind(ALBUM_SCENE, _music))
	_settings_option.pressed.connect(_open_settings)
	_settings.closed.connect(_close_settings)
	_quit_option.pressed.connect(get_tree().quit)
	_tint_options()
	_place_options()
	_music.finished.connect(_change_scenery)
	_show_another_background()
	_play_another_song()


func _process(_delta: float) -> void:
	_light_up(_music.get_song_position(), _music.get_beat_position())


func _unhandled_input(event: InputEvent) -> void:
	if _settings.visible:
		return
	if event.is_action_pressed("ui_cancel") and _are_modes_open:
		_toggle_modes()
		get_viewport().set_input_as_handled()
	if get_viewport().gui_get_focus_owner():
		return
	if event.is_action_pressed("ui_down"):
		_select(0)
	elif event.is_action_pressed("ui_up"):
		_select(-1)


## Opens the kinds of fight under the option, or closes them. They come out of it and go back.
func _toggle_modes() -> void:
	_are_modes_open = not _are_modes_open
	var shown := _get_shown_options()
	for i in shown.size():
		shown[i].slide_to(_get_anchor(i, shown.size()))
	if not _are_modes_open:
		for option in _mode_options:
			option.slide_to(_get_anchor(0, shown.size()), false)
	_link_options()
	(_musical_option if _are_modes_open else _versus_option).grab_focus_quietly()


func _open_selection(mode: FightSimulation.Mode, is_practice: bool, is_launch := false) -> void:
	MatchSetup.prepare(mode, is_practice, is_launch)
	Transition.change_scene(SELECT_SCENE, _music)


## There is nothing to choose before it.
func _open_tutorial() -> void:
	MatchSetup.prepare(FightSimulation.Mode.MUSICAL, true)
	MatchSetup.is_tutorial = true
	Transition.change_scene(FIGHT_SCENE, _music)


func _open_settings() -> void:
	_options.hide()
	_settings.open()


func _close_settings() -> void:
	_options.show()
	_settings_option.grab_focus_quietly()


## Everything is dark between two songs, so the change of background is not seen.
func _change_scenery() -> void:
	_show_another_background()
	_has_changed_background = backgrounds.size() > 1
	_play_another_song()


func _show_another_background() -> void:
	var next: String = pick_other(backgrounds, _last_background)
	if next != _last_background or not _background.data:
		_background.set_data(load(next))
	_last_background = next


func _play_another_song() -> void:
	_last_song = pick_other(songs, _last_song)
	_timeline = MenuTimeline.new(_last_song)
	_music.set_song(_last_song, false)
	_music.play()


## Returns a random one that is not the previous one, unless there is no other.
static func pick_other(from: Array, previous: Variant) -> Variant:
	var others := from.filter(func(one: Variant) -> bool: return one != previous)
	return others.pick_random() if others else previous


func _select(index: int) -> void:
	_get_shown_options()[index].grab_focus()
	get_viewport().set_input_as_handled()


func _get_shown_options() -> Array[MenuOption]:
	var shown: Array[MenuOption] = []
	for option: MenuOption in _options.get_children():
		if _are_modes_open or option not in _mode_options:
			shown.append(option)
	return shown


## The kinds of fight wait hidden behind the option that opens them.
func _place_options() -> void:
	var shown := _get_shown_options()
	for i in shown.size():
		shown[i].place_at(_get_anchor(i, shown.size()))
	for option in _mode_options:
		option.place_at(_get_anchor(0, shown.size()))
		option.modulate.a = 0.0
	_link_options()


func _get_anchor(index: int, count: int) -> Vector2:
	var spacing := OPEN_SPACING if _are_modes_open else OPTION_SPACING
	var bottom := OPEN_DROP if _are_modes_open else 0.0
	# Goes from -1 in the first option to 1 in the last one.
	var t := 2.0 * index / (count - 1) - 1.0
	return Vector2(-CURVE_DEPTH * (1.0 - t * t), bottom + (index - count + 1) * spacing)


## The keyboard follows this order also while they slide.
func _link_options() -> void:
	var shown := _get_shown_options()
	for i in shown.size():
		shown[i].focus_neighbor_top = shown[maxi(i - 1, 0)].get_path()
		shown[i].focus_neighbor_bottom = shown[mini(i + 1, shown.size() - 1)].get_path()


## The kinds of fight have their own color.
func _tint_options() -> void:
	var shown := _get_shown_options()
	for i in shown.size():
		shown[i].set_tint(float(i) / (shown.size() - 1))


func _light_up(song_position: float, beat_position: float) -> void:
	var light := _timeline.get_light(song_position)
	var build_up := _timeline.get_build_up(song_position)
	var presence := _timeline.get_presence(song_position)
	var pulse := MenuBackground.get_pulse(beat_position)
	var flash := _timeline.get_flash(song_position) * FLASH_BOOST
	_background.light_up(light, pulse * BEAT_BOOST, flash, presence, build_up, beat_position)
	_shade.color.a = 1.0 - presence if _is_changing_background(song_position) else 0.0

	var boost := (pulse * BEAT_BOOST + flash) * Settings.get_flash_strength()
	(_title.material as ShaderMaterial).set_shader_parameter("light", light)
	(_title.material as ShaderMaterial).set_shader_parameter("boost", boost)
	_title.scale = Vector2.ONE * (1.0 + TITLE_PULSE * pulse * light)
	# Between songs even the glow goes out.
	var glow := MenuBackground.get_glow(beat_position, 0.0, build_up)
	_title_neon.modulate.a = (1.0 - light) * presence * glow

	var brightness := lerpf(DARK_OPTION_BRIGHTNESS, 1.0, light)
	for option: MenuOption in _options.get_children():
		(option.material as ShaderMaterial).set_shader_parameter("brightness", brightness)


## The first one is already there when the menu opens, and with a single one there is no change.
func _is_changing_background(song_position: float) -> bool:
	var is_ending := song_position > MenuTimeline.PRESENCE_TIME
	return backgrounds.size() > 1 if is_ending else _has_changed_background
