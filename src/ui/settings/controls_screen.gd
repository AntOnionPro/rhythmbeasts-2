class_name ControlsScreen
extends Control
## Changes the keys and the buttons. Whatever is pressed is taken: a key for the keyboard, or a
## button for the pad.

signal closed

const HINT := "CAMBIAR: {accept}     VOLVER: {cancel}"
const WAITING_HINT := "PRESIONA UNA TECLA O UN BOTÓN DEL MANDO     CANCELAR: ESC O START"
const EXCHANGED_TEXT := "ESTABA EN USO: SE INTERCAMBIÓ CON %s"
const RESET_TEXT := "CONTROLES INICIALES"

## The one that waits for its key, or null.
var _waiting: ControlOption

@onready var _list: OptionList = %ControlsList
@onready var _hint: Label = %ControlsHint
@onready var _vibration: SettingOption = %VibrationOption


func _ready() -> void:
	for option in _list.get_children():
		if option is ControlOption:
			option.pressed.connect(_wait_for.bind(option))
			option.focus_entered.connect(_show_hint)
	_vibration.stepped.connect(_switch_vibration.unbind(1))
	_vibration.pressed.connect(_switch_vibration)
	(%ControlsResetOption as Button).pressed.connect(_reset)
	(%ControlsBackOption as Button).pressed.connect(close)
	Controls.changed.connect(_show_hint)
	hide()


## Before anything else, because the menus would use some of them.
func _input(event: InputEvent) -> void:
	if not _waiting or event is InputEventMouse:
		return
	get_viewport().set_input_as_handled()
	if event.is_action_pressed(&"pause"):
		UiSounds.play(UiSounds.back)
		_stop_waiting()
		return
	var key := Controls.get_key_code(event)
	var button := Controls.get_button_code(event)
	if key < 0 and button < 0:
		return
	var action := _waiting.action
	_stop_waiting()
	var other := Settings.set_control(action, maxi(key, button), key < 0)
	UiSounds.play(UiSounds.choose)
	if other:
		_hint.text = EXCHANGED_TEXT % Controls.TITLES[other]


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		UiSounds.play(UiSounds.back)
		close()


func open() -> void:
	show()
	_show_hint()
	_show_vibration()
	_list.open()


func close() -> void:
	_waiting = null
	hide()
	closed.emit()


func _wait_for(option: ControlOption) -> void:
	_waiting = option
	option.is_waiting = true
	_hint.text = WAITING_HINT


func _stop_waiting() -> void:
	_waiting.is_waiting = false
	_waiting.grab_focus_quietly()
	_waiting = null
	_show_hint()


func _show_hint() -> void:
	if not _waiting:
		_hint.text = Controls.fill(HINT)


func _switch_vibration() -> void:
	Settings.change(&"has_vibration", not Settings.has_vibration)
	Controls.vibrate(0.6, 0.2)
	UiSounds.play(UiSounds.move)
	_show_vibration()


func _show_vibration() -> void:
	_vibration.show_value(SettingsMenu.get_switch_text(Settings.has_vibration))


func _reset() -> void:
	Settings.reset_controls()
	_hint.text = RESET_TEXT
