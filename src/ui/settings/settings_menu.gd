class_name SettingsMenu
extends Control
## Changes the settings, over the main menu or over the pause.

signal closed

const CALIBRATION_STEP_MS := 5
const FULL_TEXT := "COMPLETA"
const WINDOW_TEXT := "VENTANA"
const HINT := "CAMBIAR: A D O FLECHAS     VOLVER: ESC"
const CALIBRATION_HINT := "CAMBIAR: A D O FLECHAS     HACER LA PRUEBA: ENTER     VOLVER: ESC"

@onready var _main: Control = %SettingsMain
@onready var _list: OptionList = %SettingsList
@onready var _hint: Label = %SettingsHint
@onready var _screen: SettingOption = %ScreenOption
@onready var _calibration: SettingOption = %CalibrationOption
@onready var _calibration_screen: CalibrationScreen = %Calibration
@onready var _volumes: Dictionary[StringName, SettingOption] = {
	&"Master": %MasterOption,
	&"Music": %MusicOption,
	&"Effects": %EffectsOption,
}


func _ready() -> void:
	for bus in _volumes:
		_volumes[bus].stepped.connect(_step_volume.bind(bus))
		_volumes[bus].level_picked.connect(_set_volume.bind(bus))
	_screen.stepped.connect(_switch_screen.unbind(1))
	_screen.pressed.connect(_switch_screen)
	_calibration.stepped.connect(_step_calibration)
	_calibration.pressed.connect(_open_calibration)
	_calibration.focus_entered.connect(_hint.set_text.bind(CALIBRATION_HINT))
	_calibration.focus_exited.connect(_hint.set_text.bind(HINT))
	_calibration_screen.closed.connect(_close_calibration)
	(%SettingsBackOption as Button).pressed.connect(close)
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if _main.is_visible_in_tree() and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		UiSounds.play(UiSounds.back)
		close()


func open() -> void:
	show()
	_main.show()
	_hint.text = HINT
	_show_values()
	_list.open()


func close() -> void:
	hide()
	closed.emit()


## With its sign, except for zero.
static func get_calibration_text(milliseconds: int) -> String:
	return ("%+d MS" if milliseconds else "%d MS") % milliseconds


func _show_values() -> void:
	for bus in _volumes:
		_volumes[bus].show_level(Settings.volumes[bus])
	_screen.show_value(FULL_TEXT if Settings.is_fullscreen else WINDOW_TEXT)
	_calibration.show_value(get_calibration_text(Settings.calibration_ms))


func _step_volume(direction: int, bus: StringName) -> void:
	_set_volume(Settings.volumes[bus] + direction, bus)


## The sound lets hear the new volume.
func _set_volume(volume: int, bus: StringName) -> void:
	Settings.set_volume(bus, volume)
	UiSounds.play(UiSounds.choose)
	_show_values()


func _switch_screen() -> void:
	Settings.set_fullscreen(not Settings.is_fullscreen)
	_show_values()


func _step_calibration(direction: int) -> void:
	Settings.set_calibration(Settings.calibration_ms + direction * CALIBRATION_STEP_MS)
	UiSounds.play(UiSounds.move)
	_show_values()


func _open_calibration() -> void:
	_main.hide()
	_calibration_screen.open()


func _close_calibration() -> void:
	_main.show()
	_show_values()
	_calibration.grab_focus_quietly()
