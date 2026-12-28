class_name ControlOption
extends SettingOption
## An action with its key and its button of the pad.

const KEY_X := 190.0
const BUTTON_X := 280.0
const WAITING_COLOR := Color("ffd25a")

@export var action: StringName

var is_waiting := false:
	set(value):
		is_waiting = value
		_canvas.queue_redraw()


func _ready() -> void:
	super()
	text = Controls.TITLES[action]
	Controls.changed.connect(_canvas.queue_redraw)


func _draw_value() -> void:
	var y := size.y / 2.0
	if is_waiting:
		var middle := Vector2((KEY_X + BUTTON_X) / 2.0, y)
		MenuText.draw(_canvas, "...", middle, 1.0, WAITING_COLOR)
		return
	MenuText.draw(_canvas, Controls.get_text(action, false), Vector2(KEY_X, y), 1.0)
	MenuText.draw(_canvas, Controls.get_text(action, true), Vector2(BUTTON_X, y), 1.0)
