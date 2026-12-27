class_name WolfSkin
extends Node2D
## Draws the wolf. It reads the state on every frame and keeps nothing that the fight needs.

const FLASH_STRENGTH := 0.55
## Seconds still before each gesture, at least and at most.
const GESTURE_WAIT := Vector2(3.5, 8.0)
const BLINK_WAIT := Vector2(1.5, 5.0)
const BLINK_TIME := 0.12
## Steps in which the marks of the claws are still seen after the attack.
const TRAIL_FADE := 4
## Frames of the marks of each attack: on the beat first and then off it.
const TRAIL_COUNT := 3
## First row of the marks of the special move: one for each arm.
const SPECIAL_TRAIL := 2
## Steps of the special move until each frame of the marks ends.
const SPECIAL_TRAIL_ENDS: Array[int] = [2, 6, 9]

var _distance := 0.0
var _still_time := 0.0
var _gesture_at := GESTURE_WAIT.y
var _gesture := WolfFrames.Gesture.STRETCH
var _blink_in := BLINK_WAIT.y

@onready var _sprite: Sprite2D = %Sprite
@onready var _trail: Sprite2D = %Trail
@onready var _fists: Sprite2D = %Fists


func _ready() -> void:
	_choose_gesture()


## [param moved] is how far it went in the last step, in pixels.
func show_state(fighter: FighterState, attack: AttackData, moved: float, beat: float) -> void:
	var delta := get_process_delta_time()
	var speed := moved * fighter.facing
	_distance += speed * delta * FightSimulation.STEPS_PER_SECOND
	var frame := WolfFrames.get_frame(fighter, attack, beat, speed, _distance)
	if _is_still(fighter, moved):
		frame = _get_still_frame(frame, delta)
	elif _still_time:
		_choose_gesture()
	_sprite.frame = frame
	_fists.frame = frame
	_fists.visible = fighter.hot_meter > 0
	scale.x = absf(scale.x) * fighter.facing
	_show_trail(fighter, attack)


func set_flash(color: Color) -> void:
	var strength := FLASH_STRENGTH if color.a else 0.0
	(_sprite.material as ShaderMaterial).set_shader_parameter("flash", Color(color, strength))


## Uses other colors, to tell apart two fighters that are the same.
func set_alternate(is_alternate: bool) -> void:
	(_sprite.material as ShaderMaterial).set_shader_parameter("alternate", is_alternate)


func _is_still(fighter: FighterState, moved: float) -> bool:
	return fighter.status == FighterState.Status.FREE and fighter.on_floor and not moved


func _get_still_frame(idle_frame: int, delta: float) -> int:
	_still_time += delta
	if _still_time > _gesture_at + WolfFrames.GESTURE_TIME:
		_choose_gesture()
	elif _still_time > _gesture_at:
		return WolfFrames.get_gesture_frame(_gesture, _still_time - _gesture_at)
	_blink_in -= delta
	if _blink_in < -BLINK_TIME:
		_blink_in = randf_range(BLINK_WAIT.x, BLINK_WAIT.y)
	# The blink is only drawn with the body up.
	var is_up := idle_frame == WolfFrames.IDLE
	return WolfFrames.BLINK if _blink_in < 0.0 and is_up else idle_frame


## Never the same one twice in a row.
func _choose_gesture() -> void:
	var count := WolfFrames.Gesture.size()
	_gesture = (_gesture + randi_range(1, count - 1)) % count as WolfFrames.Gesture
	_gesture_at = randf_range(GESTURE_WAIT.x, GESTURE_WAIT.y)
	_still_time = 0.0


## Marks left by the claws. They are orange on the beat and gray off it.
func _show_trail(fighter: FighterState, attack: AttackData) -> void:
	if fighter.status == FighterState.Status.SPECIAL:
		_show_special_trail(fighter)
		return
	var age := fighter.attack_step - attack.startup_steps if attack else 0
	_trail.visible = age > 0 and age <= attack.active_steps + TRAIL_FADE
	if not _trail.visible:
		return
	var column := 0
	if age > 1:
		column = 1 if age <= attack.active_steps else 2
	if not fighter.attack_on_time:
		column += TRAIL_COUNT
	_trail.frame_coords = Vector2i(column, fighter.attack - 1)


## The marks are on fire while there is heat of the lava left.
func _show_special_trail(fighter: FighterState) -> void:
	var column := 0
	while column < TRAIL_COUNT and fighter.special_step >= SPECIAL_TRAIL_ENDS[column]:
		column += 1
	_trail.visible = fighter.special_swipes > 0 and column < TRAIL_COUNT
	if not _trail.visible:
		return
	if fighter.hot_meter:
		column += TRAIL_COUNT
	_trail.frame_coords = Vector2i(column, SPECIAL_TRAIL + WolfFrames.get_arm(fighter))
