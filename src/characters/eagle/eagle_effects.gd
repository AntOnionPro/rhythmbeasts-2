class_name EagleEffects
extends FighterEffects
## Wind of the eagle: the whirl that lifts, the gust that stuns and the shadow of its hunt.

const WHIRL_STEPS := 4
const WARNING_FRAMES := 4
const WHIRL_FRAMES := 8
const GUST_STEPS := 3
const DIZZY_STEPS := 6
const LOCKED_STEPS := 4
## Over the head of who is stunned.
const DIZZY_Y := -205.0
## Steps in which the shadow appears.
const SHADOW_FADE := 10.0

@export var wind: WindData

@onready var _whirl: Sprite2D = $Whirl
@onready var _gust: Sprite2D = $Gust
@onready var _dizzy: Sprite2D = $Dizzy
@onready var _shadow: Sprite2D = $Shadow


func show_state(previous: FightState, current: FightState, index: int, weight: float) -> void:
	var before := previous.fighters[index].wind
	var rival := current.fighters[1 - index]
	var rival_before := previous.fighters[1 - index]
	var rival_at := _to_pixels(rival_before.x, rival_before.y).lerp(
		_to_pixels(rival.x, rival.y), weight
	)
	_show_whirl(current, index, rival_at.x)
	_show_gust(before, current.fighters[index].wind, weight)
	_dizzy.visible = rival.status == FighterState.Status.STUNNED
	_dizzy.position = rival_at + Vector2(0, DIZZY_Y)
	@warning_ignore("integer_division")
	_dizzy.frame = current.step / DIZZY_STEPS % _dizzy.hframes
	_show_shadow(previous, current, index, weight)


func _get_sprites() -> Array[Sprite2D]:
	return [_whirl, _gust, _dizzy, _shadow]


## It goes with who is in it.
func _show_whirl(state: FightState, index: int, rival_x: float) -> void:
	var blown := state.fighters[index].wind
	var rival := state.fighters[1 - index]
	var is_holding := rival.status == FighterState.Status.LIFTED and rival.status_steps > 0
	_whirl.visible = is_holding or (blown.whirl_steps > 0 and not blown.whirl_has_hit)
	if not _whirl.visible:
		return
	_whirl.position = _to_pixels(blown.whirl_x, blown.whirl_y)
	if is_holding:
		_whirl.position.x = rival_x
	@warning_ignore("integer_division")
	var frame := state.step / WHIRL_STEPS
	if not is_holding and blown.whirl_steps <= wind.whirl_delay_steps:
		_whirl.frame = frame % WARNING_FRAMES
	else:
		_whirl.frame = WARNING_FRAMES + frame % WHIRL_FRAMES


func _show_gust(before: WindState, after: WindState, weight: float) -> void:
	_gust.visible = after.gust_speed != 0
	if not _gust.visible:
		return
	var from := before if before.gust_speed else after
	var start := _to_pixels(from.gust_x, from.gust_y)
	_gust.position = start.lerp(_to_pixels(after.gust_x, after.gust_y), weight)
	_gust.flip_h = after.gust_speed < 0
	@warning_ignore("integer_division")
	_gust.frame = after.gust_steps / GUST_STEPS % _gust.hframes


func _show_shadow(previous: FightState, current: FightState, index: int, weight: float) -> void:
	_shadow.visible = current.hunt_owner == index
	if not _shadow.visible:
		return
	var fighter := current.fighters[index]
	var before := previous.fighters[index]
	_shadow.position = _to_pixels(before.x, before.y).lerp(_to_pixels(fighter.x, fighter.y), weight)
	_shadow.modulate.a = minf(1.0 - fighter.status_steps / SHADOW_FADE, 0.75)
	_shadow.frame = 0
	if SkyHunt.is_locked(current):
		_shadow.modulate.a = 0.95
		@warning_ignore("integer_division")
		_shadow.frame = 1 + current.step / LOCKED_STEPS % 2


func _to_pixels(x: int, y: int) -> Vector2:
	return Vector2(x, y) / FightSimulation.UNITS_PER_PIXEL
