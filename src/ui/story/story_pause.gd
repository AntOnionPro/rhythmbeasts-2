class_name StoryPause
extends CanvasLayer
## Stops the introduction or the map of the story. There is no rhythm to follow, so it goes on
## without counting.

signal menu_requested

@onready var _menu: Control = %Menu
@onready var _shade: ColorRect = %Shade
@onready var _options: OptionList = %PauseOptions
@onready var _settings_option: MenuOption = %SettingsOption
@onready var _settings: SettingsMenu = %SettingsMenu


func _ready() -> void:
	(%ContinueOption as Button).pressed.connect(resume)
	_settings_option.pressed.connect(_open_settings)
	_settings.closed.connect(_close_settings)
	(%MenuOption as Button).pressed.connect(menu_requested.emit)
	_menu.hide()
	_shade.hide()


func _unhandled_input(event: InputEvent) -> void:
	var is_back := event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")
	if not _menu.visible or not is_back:
		return
	get_viewport().set_input_as_handled()
	UiSounds.play(UiSounds.back)
	resume()


func open() -> void:
	if get_tree().paused:
		return
	get_tree().paused = true
	UiSounds.play(UiSounds.pause)
	_shade.show()
	_menu.show()
	_options.open()


func resume() -> void:
	_menu.hide()
	_shade.hide()
	get_tree().paused = false


func _open_settings() -> void:
	_menu.hide()
	_settings.open()


func _close_settings() -> void:
	_menu.show()
	_settings_option.grab_focus_quietly()
