class_name GraphicsScreen
extends Control
## Screen, speed and how much of the styles of the characters is seen.

signal closed

const HINT := "CAMBIAR: {move_left} {move_right}     VOLVER: {cancel}"
const FULL_TEXT := "COMPLETA"
const WINDOW_TEXT := "VENTANA"
const NATIVE_TEXT := "AUTOMÁTICA"
const NO_LIMIT_TEXT := "SIN LÍMITE"
const STYLE_TEXTS: Array[String] = ["SOLO PIXEL ART", "MEZCLADOS"]
const STRENGTH_TEXTS: Array[String] = ["APAGADA", "SUTIL", "NORMAL", "FUERTE"]
const OUTLINE_TEXTS: Array[String] = ["NO", "DELGADO", "GRUESO"]
## Pixel art has no effects to be stronger.
const NOTHING_TEXT := "-"

@onready var _list: OptionList = %GraphicsList
@onready var _hint: Label = %GraphicsHint
@onready var _screen: SettingOption = %ScreenOption
@onready var _resolution: SettingOption = %ResolutionOption
@onready var _fps: SettingOption = %FpsOption
@onready var _vsync: SettingOption = %VsyncOption
@onready var _style: SettingOption = %StyleOption
@onready var _strength: SettingOption = %StrengthOption
@onready var _outline: SettingOption = %OutlineOption


func _ready() -> void:
	_connect_option(_screen, _switch_screen)
	_connect_option(_resolution, _step.bind(&"resolution", Settings.RESOLUTIONS.size()))
	_connect_option(_fps, _step.bind(&"fps_limit", Settings.FPS_LIMITS.size()))
	_connect_option(_vsync, _switch.bind(&"has_vsync"))
	_connect_option(_style, _switch.bind(&"has_styles"))
	_connect_option(_strength, _step_strength)
	_connect_option(_outline, _step.bind(&"outline", Settings.OUTLINES))
	(%GraphicsBackOption as Button).pressed.connect(close)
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


static func get_resolution_text(lines: int) -> String:
	return "%dP" % lines if lines else NATIVE_TEXT


static func get_fps_text(limit: int) -> String:
	return str(limit) if limit else NO_LIMIT_TEXT


## Choosing it is like going to the right.
func _connect_option(option: SettingOption, step: Callable) -> void:
	option.stepped.connect(step)
	option.pressed.connect(func() -> void: step.call(1))


func _switch_screen(_direction: int) -> void:
	Settings.set_fullscreen(not Settings.is_fullscreen)
	_show_change()


func _step(direction: int, setting: StringName, count: int) -> void:
	var value: int = Settings.get(setting)
	Settings.change_graphics(setting, posmod(value + direction, count))
	_show_change()


func _step_strength(direction: int) -> void:
	if Settings.has_styles:
		_step(direction, &"style_strength", Settings.STYLE_STRENGTHS)


func _switch(_direction: int, setting: StringName) -> void:
	Settings.change_graphics(setting, not Settings.get(setting))
	_show_change()


func _show_change() -> void:
	UiSounds.play(UiSounds.move)
	_show_values()


func _show_values() -> void:
	_hint.text = Controls.fill(HINT)
	_screen.show_value(FULL_TEXT if Settings.is_fullscreen else WINDOW_TEXT)
	_resolution.show_value(get_resolution_text(Settings.RESOLUTIONS[Settings.resolution]))
	_fps.show_value(get_fps_text(Settings.FPS_LIMITS[Settings.fps_limit]))
	_vsync.show_value(SettingsMenu.get_switch_text(Settings.has_vsync))
	_style.show_value(STYLE_TEXTS[int(Settings.has_styles)])
	var strength := STRENGTH_TEXTS[Settings.style_strength]
	_strength.show_value(strength if Settings.has_styles else NOTHING_TEXT)
	_outline.show_value(OUTLINE_TEXTS[Settings.outline])
