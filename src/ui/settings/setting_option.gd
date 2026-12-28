class_name SettingOption
extends MenuOption
## Option with a value on its right, that changes with left and right.

signal stepped(direction: int)
## A place of the scale was clicked.
signal level_picked(level: int)

const VALUE_COLOR := Color.WHITE
const PAW_COLOR := Color("ffd25a")
const EMPTY_COLOR := Color("4a3a58")
## In pixels of the font.
const VALUE_WIDTH := 150.0
const PAW_PIXEL := 2.0
const PAW_STEP := 14.0

## Room for the text, before the value. The same in the whole list.
@export var value_x := 170.0

## It is shown if there is no scale.
var value := ""
## Paws of the scale that are lit, or -1 without scale.
var level := -1

var _canvas := Control.new()


func _init() -> void:
	alignment = HORIZONTAL_ALIGNMENT_LEFT


func _ready() -> void:
	custom_minimum_size.x = value_x + VALUE_WIDTH
	super()
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.draw.connect(_draw_value)
	add_child(_canvas)


func show_level(new_level: int) -> void:
	level = new_level
	_canvas.queue_redraw()


func show_value(text_value: String) -> void:
	value = text_value
	_canvas.queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button:
		if level >= 0 and button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
			_pick_level(button.position.x)
	elif Controls.is_menu_pressed(event, &"ui_left", &"move_left", true):
		accept_event()
		stepped.emit(-1)
	elif Controls.is_menu_pressed(event, &"ui_right", &"move_right", true):
		accept_event()
		stepped.emit(1)


## A scale has nothing to be chosen.
func _pressed() -> void:
	if level < 0:
		super()


## Before the first paw there is silence.
func _pick_level(x: float) -> void:
	var picked := ceili((x - value_x) / PAW_STEP)
	if picked >= 0:
		level_picked.emit(mini(picked, Settings.MAX_VOLUME))


func _draw_value() -> void:
	if level < 0:
		var middle := Vector2(value_x + VALUE_WIDTH / 2.0, size.y / 2.0)
		MenuText.draw(_canvas, value, middle, 1.0, VALUE_COLOR)
		return
	var top := roundf((size.y - Paw.SIZE.y * PAW_PIXEL) / 2.0)
	for i in Settings.MAX_VOLUME:
		var color := PAW_COLOR if i < level else EMPTY_COLOR
		Paw.draw(_canvas, Vector2(value_x + i * PAW_STEP, top), PAW_PIXEL, color)
