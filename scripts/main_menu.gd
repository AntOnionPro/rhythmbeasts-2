extends Control
## Main menu: arranges the options in a curve and handles the available ones.

## Vertical distance between options. Leaves room for one of them to grow.
const OPTION_SPACING := 78.0
## How far the middle of the curve is from the ends.
const CURVE_DEPTH := 150.0

@onready var _options: Control = %Options
@onready var _quit_option: MenuOption = %QuitOption


func _ready() -> void:
	_quit_option.pressed.connect(get_tree().quit)
	_arrange_options()


func _unhandled_input(event: InputEvent) -> void:
	if get_viewport().gui_get_focus_owner():
		return
	if event.is_action_pressed("ui_down"):
		_select(0)
	elif event.is_action_pressed("ui_up"):
		_select(-1)


func _select(index: int) -> void:
	(_options.get_child(index) as MenuOption).grab_focus()
	get_viewport().set_input_as_handled()


func _arrange_options() -> void:
	var last := _options.get_child_count() - 1
	for i in _options.get_child_count():
		# Goes from -1 in the first option to 1 in the last one.
		var t := 2.0 * i / last - 1.0
		var anchor := Vector2(-CURVE_DEPTH * (1.0 - t * t), (i - last) * OPTION_SPACING)
		(_options.get_child(i) as MenuOption).place_at(anchor)
