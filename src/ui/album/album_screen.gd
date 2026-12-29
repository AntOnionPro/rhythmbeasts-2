class_name AlbumScreen
extends Control
## Album with everything that the player has unlocked, by sections.

const MENU_SCENE := "res://src/ui/main_menu.tscn"
const UNKNOWN := "???"
## Rows of the ramps after the ones of the sections.
const LOCKED_ROW := 7
## They always change the section, whatever the controls are.
const SECTION_KEYS: Array[Key] = [KEY_Q, KEY_E]
const SECTION_BUTTONS: Array[JoyButton] = [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]

@export var sections: Array[AlbumSection] = []
## The one that is heard at first.
@export var song: SongData

var section := 0

@onready var _music: Conductor = %Music
@onready var _tabs: AlbumTabs = %Tabs
@onready var _grid: AlbumGrid = %Grid
@onready var _sheet: AlbumSheet = %Sheet
@onready var _hints: AlbumHints = %Hints
@onready var _title: Label = %Title
@onready var _name: Label = %StampName
@onready var _total: Label = %Total


func _ready() -> void:
	_tabs.sections = sections
	_tabs.chosen.connect(_open_section)
	_grid.hovered.connect(_move_to)
	_grid.chosen.connect(_click)
	_grid.page_turned.connect(
		func(direction: int) -> void: _move_to(_grid.get_next_page(direction))
	)
	Controls.changed.connect(_show_hints)
	_show_total()
	_show_section()
	_play(song)


func _unhandled_input(event: InputEvent) -> void:
	var turn := _get_section_turn(event)
	var is_handled := true
	if turn:
		_open_section(posmod(section + turn, sections.size()))
	elif Controls.is_menu_pressed(event, &"ui_left", &"move_left", true):
		_move_to(_grid.get_next(Vector2i.LEFT))
	elif Controls.is_menu_pressed(event, &"ui_right", &"move_right", true):
		_move_to(_grid.get_next(Vector2i.RIGHT))
	elif Controls.is_menu_pressed(event, &"ui_up", &"jump", true):
		_move_to(_grid.get_next(Vector2i.UP))
	elif Controls.is_menu_pressed(event, &"ui_down", &"move_down", true):
		_move_to(_grid.get_next(Vector2i.DOWN))
	elif Controls.is_menu_pressed(event, &"ui_accept", &"attack_1"):
		_listen()
	elif event.is_action_pressed(&"ui_cancel"):
		_close()
	else:
		is_handled = false
	if is_handled and is_inside_tree():
		get_viewport().set_input_as_handled()


## Returns -1 for the previous section, 1 for the next one or 0.
static func _get_section_turn(event: InputEvent) -> int:
	var place := -1
	if event is InputEventKey and event.is_pressed() and not event.is_echo():
		place = SECTION_KEYS.find((event as InputEventKey).physical_keycode)
	elif event is InputEventJoypadButton and event.is_pressed():
		place = SECTION_BUTTONS.find((event as InputEventJoypadButton).button_index)
	return place * 2 - 1 if place >= 0 else 0


func _open_section(index: int) -> void:
	if index == section:
		return
	_leave_stamp()
	section = index
	UiSounds.play(UiSounds.move)
	_show_section()


func _show_section() -> void:
	_tabs.current = section
	_title.text = sections[section].title
	_title.set_instance_shader_parameter(&"row", section)
	_grid.show_section(sections[section], 0)
	_show_stamp()


func _move_to(index: int) -> void:
	if index == _grid.index:
		return
	_leave_stamp()
	UiSounds.play(UiSounds.move)
	_grid.show_section(sections[section], index)
	_show_stamp()


## It stops being new when the player goes on, so that the mark can be seen.
func _leave_stamp() -> void:
	if _sheet.stamp:
		Progress.mark_seen(_sheet.stamp.id)


func _show_stamp() -> void:
	_sheet.stamp = sections[section].get_stamp(_grid.index)
	var is_unlocked := _sheet.is_unlocked()
	_name.text = _sheet.stamp.title if is_unlocked else UNKNOWN
	_name.set_instance_shader_parameter(&"row", section if is_unlocked else LOCKED_ROW)
	_show_hints()


func _show_total() -> void:
	var unlocked := 0
	var total := 0
	for one in sections:
		unlocked += one.count_unlocked()
		total += one.stamps.size()
	_total.text = "%d/%d" % [unlocked, total]


func _show_hints() -> void:
	var hints: Array[PackedStringArray] = [
		[Controls.fill("{move_left} {move_right}"), "Elegir"],
		[_get_section_keys(), "Sección"],
		[Controls.fill("{cancel}"), "Volver"],
	]
	if _can_listen():
		hints.insert(1, [Controls.fill("{accept}"), "Escuchar"])
	_hints.show_hints(hints)


func _get_section_keys() -> String:
	if Controls.is_pad:
		return " ".join(SECTION_BUTTONS.map(Controls.get_button_text))
	return " ".join(SECTION_KEYS.map(Controls.get_key_text))


func _click(index: int) -> void:
	_move_to(index)
	_listen()


func _can_listen() -> bool:
	return _sheet.is_unlocked() and _sheet.stamp.song != null


func _listen() -> void:
	if _can_listen():
		UiSounds.play(UiSounds.choose)
		_play(_sheet.stamp.song)


func _play(new_song: SongData) -> void:
	_music.set_song(new_song)
	_music.play_from_start()


func _close() -> void:
	_leave_stamp()
	UiSounds.play(UiSounds.back)
	Transition.change_scene(MENU_SCENE, _music)
