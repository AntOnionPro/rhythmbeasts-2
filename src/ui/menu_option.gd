class_name MenuOption
extends Button
## Main menu option that grows while it is selected with the mouse or keyboard.
##
## Growth follows the focus, so only one option can be selected at a time.

## Whole numbers keep the pixels of the font even.
const REST_SCALE := 3.0
const SELECTED_SCALE := 4.0
const ANIMATION_TIME := 0.18
## The ones that leave fade sooner than they arrive, to not cover the option where they go.
const FADE_TIME := 0.09

var _tween: Tween
var _move_tween: Tween
var _is_quiet := false


func _ready() -> void:
	scale = Vector2.ONE * REST_SCALE
	mouse_entered.connect(grab_focus)
	mouse_exited.connect(release_focus)
	focus_entered.connect(_animate_scale.bind(SELECTED_SCALE))
	focus_entered.connect(_sound_move)
	focus_exited.connect(_animate_scale.bind(REST_SCALE))


## Selects it without any sound, when nobody moved to it.
func grab_focus_quietly() -> void:
	_is_quiet = true
	grab_focus()
	_is_quiet = false


## The ones that are not available yet do nothing else.
func _pressed() -> void:
	var is_available: bool = (material as ShaderMaterial).get_shader_parameter("available")
	UiSounds.play(UiSounds.choose if is_available else UiSounds.locked)


func _sound_move() -> void:
	if not _is_quiet:
		UiSounds.play(UiSounds.move)


## Places the option so that the middle of its right edge is at [param anchor].
## It grows from that point, so it never moves past it.
func place_at(anchor: Vector2) -> void:
	size = get_combined_minimum_size()
	pivot_offset = Vector2(size.x, size.y / 2.0)
	position = anchor - pivot_offset


## The same as [method place_at], but it slides there. It also appears or fades away.
func slide_to(anchor: Vector2, is_shown := true) -> void:
	if _move_tween:
		_move_tween.kill()
	show()
	# While it leaves, it cannot be chosen.
	focus_mode = Control.FOCUS_ALL if is_shown else Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_STOP if is_shown else Control.MOUSE_FILTER_IGNORE
	_move_tween = create_tween().set_parallel()
	_move_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_move_tween.tween_property(self, "position", anchor - pivot_offset, ANIMATION_TIME)
	var fade_time := ANIMATION_TIME if is_shown else FADE_TIME
	_move_tween.tween_property(self, "modulate:a", 1.0 if is_shown else 0.0, fade_time)
	if not is_shown:
		_move_tween.chain().tween_callback(hide)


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
