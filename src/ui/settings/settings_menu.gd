class_name SettingsMenu
extends Control
## Changes the settings, over the main menu or over the pause.

signal closed

const CALIBRATION_STEP_MS := 5
const FULL_TEXT := "COMPLETA"
const WINDOW_TEXT := "VENTANA"
const HINT := "CAMBIAR: {move_left} {move_right}     VOLVER: {cancel}"
const CALIBRATION_HINT := (
	"CAMBIAR: {move_left} {move_right}" + "     HACER LA PRUEBA: {accept}     VOLVER: {cancel}"
)

@onready var _main: Control = %SettingsMain
@onready var _list: OptionList = %SettingsList
@onready var _hint: Label = %SettingsHint
@onready var _screen: SettingOption = %ScreenOption
@onready var _calibration: SettingOption = %CalibrationOption
@onready var _calibration_screen: CalibrationScreen = %Calibration
@onready var _controls: MenuOption = %ControlsOption
@onready var _controls_screen: ControlsScreen = %Controls
@onready var _accessibility: MenuOption = %AccessibilityOption
@onready var _accessibility_screen: AccessibilityScreen = %Accessibility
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
	_calibration.pressed.connect(_open_screen.bind(_calibration_screen))
	_calibration.focus_entered.connect(_show_hint)
	_calibration.focus_exited.connect(_show_hint)
	_calibration_screen.closed.connect(_close_screen.bind(_calibration))
	_controls.pressed.connect(_open_screen.bind(_controls_screen))
	_controls_screen.closed.connect(_close_screen.bind(_controls))
	_accessibility.pressed.connect(_open_screen.bind(_accessibility_screen))
	_accessibility_screen.closed.connect(_close_screen.bind(_accessibility))
	Controls.changed.connect(_show_hint)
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
	_show_hint()
	_show_values()
	_list.open()


func close() -> void:
	hide()
	closed.emit()


## With its sign, except for zero.
static func get_calibration_text(milliseconds: int) -> String:
	return ("%+d MS" if milliseconds else "%d MS") % milliseconds


static func get_switch_text(is_on: bool) -> String:
	return "SÍ" if is_on else "NO"


func _show_hint() -> void:
	_hint.text = Controls.fill(CALIBRATION_HINT if _calibration.has_focus() else HINT)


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


## [param screen] is the one of the calibration, the controls or the accessibility.
func _open_screen(screen: Control) -> void:
	_main.hide()
	screen.call(&"open")


func _close_screen(option: MenuOption) -> void:
	_main.show()
	_show_values()
	option.grab_focus_quietly()
