class_name AccessibilityScreen
extends Control
## Less flashes and shakes, other colors and more help to see the rhythm.

signal closed

const HINT := "CAMBIAR: {move_left} {move_right}     VOLVER: {cancel}"
const FLASH_TEXTS: Array[String] = ["NORMALES", "REDUCIDOS", "APAGADOS"]
const COLOR_TEXTS: Array[String] = ["NORMALES", "DALTONISMO"]
const RHYTHM_TEXTS: Array[String] = ["NORMAL", "GRANDE"]

@onready var _list: OptionList = %AccessibilityList
@onready var _hint: Label = %AccessibilityHint
@onready var _flashes: SettingOption = %FlashesOption
@onready var _shake: SettingOption = %ShakeOption
@onready var _colors: SettingOption = %ColorsOption
@onready var _rhythm: SettingOption = %RhythmOption
@onready var _movement: SettingOption = %MovementOption


func _ready() -> void:
	_connect_option(_flashes, _step_flashes)
	_connect_option(_shake, _switch.bind(&"has_shake"))
	_connect_option(_colors, _switch.bind(&"has_safe_colors"))
	_connect_option(_rhythm, _switch.bind(&"has_big_rhythm"))
	_connect_option(_movement, _switch.bind(&"has_menu_movement"))
	(%AccessibilityBackOption as Button).pressed.connect(close)
	Controls.changed.connect(_show_values)
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		UiSounds.play(UiSounds.back)
		close()


func open() -> void:
	show()
	_show_values()
	_list.open()


func close() -> void:
	hide()
	closed.emit()


## Choosing it is like going to the right.
func _connect_option(option: SettingOption, step: Callable) -> void:
	option.stepped.connect(step)
	option.pressed.connect(func() -> void: step.call(1))


func _step_flashes(direction: int) -> void:
	Settings.change(&"flashes", posmod(Settings.flashes + direction, FLASH_TEXTS.size()))
	_show_change()


func _switch(_direction: int, setting: StringName) -> void:
	Settings.change(setting, not Settings.get(setting))
	_show_change()


func _show_change() -> void:
	UiSounds.play(UiSounds.move)
	_show_values()


func _show_values() -> void:
	_hint.text = Controls.fill(HINT)
	_flashes.show_value(FLASH_TEXTS[Settings.flashes])
	_shake.show_value(SettingsMenu.get_switch_text(Settings.has_shake))
	_colors.show_value(COLOR_TEXTS[int(Settings.has_safe_colors)])
	_rhythm.show_value(RHYTHM_TEXTS[int(Settings.has_big_rhythm)])
	_movement.show_value(SettingsMenu.get_switch_text(Settings.has_menu_movement))
