class_name MenuOption
extends Button
## Main menu option that grows while it is selected with the mouse or keyboard.
##
## Growth follows the focus, so only one option can be selected at a time.

## Whole numbers keep the pixels of the font even.
const REST_SCALE := 3.0
const SELECTED_SCALE := 4.0
const ANIMATION_TIME := 0.18

var _tween: Tween


func _ready() -> void:
	scale = Vector2.ONE * REST_SCALE
	mouse_entered.connect(grab_focus)
	mouse_exited.connect(release_focus)
	focus_entered.connect(_animate_scale.bind(SELECTED_SCALE))
	focus_exited.connect(_animate_scale.bind(REST_SCALE))


## Places the option so that the middle of its right edge is at [param anchor].
## It grows from that point, so it never moves past it.
func place_at(anchor: Vector2) -> void:
	size = get_combined_minimum_size()
	pivot_offset = Vector2(size.x, size.y / 2.0)
	position = anchor - pivot_offset


## Places the middle of the option, that grows to every side.
func place_middle_at(middle: Vector2) -> void:
	size = get_combined_minimum_size()
	pivot_offset = size / 2.0
	position = middle - pivot_offset


## Its color goes from blue, with 0, to green, with 1. The unavailable ones are always gray.
func set_tint(tint: float) -> void:
	material = material.duplicate()
	(material as ShaderMaterial).set_shader_parameter("tint", tint)


func _animate_scale(target: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "scale", Vector2.ONE * target, ANIMATION_TIME)
