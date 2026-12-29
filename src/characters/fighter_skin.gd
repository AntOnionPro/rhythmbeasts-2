class_name FighterSkin
extends Node2D
## Draws a fighter. Each character has its own one, that extends this.
##
## It reads the state on every frame and keeps nothing that the fight needs.

const FLASH_STRENGTH := 0.55
## Seconds still before each gesture, at least and at most.
const GESTURE_WAIT := Vector2(3.5, 8.0)
const BLINK_WAIT := Vector2(1.5, 5.0)
const BLINK_TIME := 0.12

var _character: CharacterData
var _is_alternate := false
var _outline := Color.TRANSPARENT
var _distance := 0.0
var _still_time := 0.0
var _gesture_at := GESTURE_WAIT.y
var _gesture := FighterFrames.Gesture.LONG
var _blink_in := BLINK_WAIT.y

@onready var _sprite: Sprite2D = %Sprite


func _ready() -> void:
	_choose_gesture()
	Settings.graphics_changed.connect(_show_look)


## [param moved] is how far it went in the last step, in pixels.
func show_state(fighter: FighterState, attack: AttackData, moved: float, beat: float) -> void:
	var delta := get_process_delta_time()
	var speed := moved * fighter.facing
	_distance += speed * delta * FightSimulation.STEPS_PER_SECOND
	var frame := _get_own_frame(fighter, beat)
	if frame < 0:
		frame = FighterFrames.get_frame(fighter, attack, beat, speed, _distance)
	if _is_still(fighter, moved):
		frame = _get_still_frame(frame, delta)
	elif _still_time:
		_choose_gesture()
	_sprite.frame = frame
	scale.x = absf(scale.x) * fighter.facing
	_show_details(fighter, attack)


func set_flash(color: Color) -> void:
	var strength := FLASH_STRENGTH * Settings.get_flash_strength() if color.a else 0.0
	for sprite in _get_bodies():
		(sprite.material as ShaderMaterial).set_shader_parameter("flash", Color(color, strength))


## [param is_alternate] is to tell apart two fighters that are the same, and [param outline]
## the color of the player, for who wants to see it around the fighter.
func set_look(character: CharacterData, is_alternate: bool, outline: Color) -> void:
	_character = character
	_is_alternate = is_alternate
	_outline = outline
	_show_look()


## The sprites that have the shape of the fighter. The first one is its body.
func _get_bodies() -> Array[Sprite2D]:
	return [_sprite]


func _show_look() -> void:
	if not _character:
		return
	for sprite in _get_bodies():
		FighterLook.dress(sprite, _character, _is_alternate)
	FighterLook.show_outline(_sprite, _outline)


## Returns the frame of a move that is only of this character, or -1.
func _get_own_frame(_fighter: FighterState, _beat: float) -> int:
	return -1


## Called after choosing the frame, to show what goes with it.
func _show_details(_fighter: FighterState, _attack: AttackData) -> void:
	pass


func _is_still(fighter: FighterState, moved: float) -> bool:
	return fighter.status == FighterState.Status.FREE and fighter.on_floor and not moved


func _get_still_frame(idle_frame: int, delta: float) -> int:
	_still_time += delta
	if _still_time > _gesture_at + FighterFrames.GESTURE_TIME:
		_choose_gesture()
	elif _still_time > _gesture_at:
		return FighterFrames.get_gesture_frame(_gesture, _still_time - _gesture_at)
	_blink_in -= delta
	if _blink_in < -BLINK_TIME:
		_blink_in = randf_range(BLINK_WAIT.x, BLINK_WAIT.y)
	# The blink is only drawn with the body up.
	var is_up := idle_frame == FighterFrames.IDLE
	return FighterFrames.BLINK if _blink_in < 0.0 and is_up else idle_frame


## Never the same one twice in a row.
func _choose_gesture() -> void:
	var count := FighterFrames.Gesture.size()
	_gesture = (_gesture + randi_range(1, count - 1)) % count as FighterFrames.Gesture
	_gesture_at = randf_range(GESTURE_WAIT.x, GESTURE_WAIT.y)
	_still_time = 0.0
