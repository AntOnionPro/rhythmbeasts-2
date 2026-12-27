class_name OptionList
extends Control
## Options like the ones of the main menu, one under the other and centered. Each one is a bit
## greener than the one over it.

const SPACING := 84.0


func _ready() -> void:
	for i in get_child_count():
		var option: MenuOption = get_child(i)
		option.place_middle_at(Vector2(size.x / 2.0, i * SPACING))
		option.material = option.material.duplicate()
		var tint := float(i) / maxi(get_child_count() - 1, 1)
		(option.material as ShaderMaterial).set_shader_parameter("tint", tint)


## The mouse may leave every option without the focus.
func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or get_viewport().gui_get_focus_owner():
		return
	if event.is_action_pressed(&"ui_down") or event.is_action_pressed(&"ui_accept"):
		_select(0)
	elif event.is_action_pressed(&"ui_up"):
		_select(-1)


func open() -> void:
	show()
	_select(0)


func _select(index: int) -> void:
	(get_child(index) as MenuOption).grab_focus()
	get_viewport().set_input_as_handled()
