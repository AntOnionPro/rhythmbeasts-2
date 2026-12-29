class_name AcidStorm
extends RefCounted
## Combo of the song in which a cloud of acid follows the rival. It stops one beat before each
## rain, and whoever is still under it is hurt. It cannot be blocked, but any floor over the head
## is a roof.

## Beats that it lasts. It rains three beats after the start and then every two.
const RAINS := 4
const BEATS := 3 + (RAINS - 1) * 2
const RAIN_STEPS := 24
## Steps of the rain in which it already hurts.
const HIT_STEP := 5
## Slower than walking, but not than walking in the water.
const SPEED := 560
## Whoever walks when it stops has just enough time to leave.
const WIDTH := 290 * FightSimulation.UNITS_PER_PIXEL
const STUN_STEPS := 14
## Steps that the fighter who starts it keeps the arms up.
const CAST_STEPS := 36


static func start(state: FightState, owner: int, damage: int) -> void:
	state.storm_beats = BEATS
	state.storm_owner = owner
	state.storm_damage = damage
	state.storm_x = state.fighters[1 - owner].x
	state.storm_steps = 1
	state.rain_steps = 0
	state.rain_has_hit = false


static func stop(state: FightState) -> void:
	state.storm_owner = FightState.NOBODY
	state.storm_beats = 0
	state.storm_steps = 0
	state.rain_steps = 0


## Whether the cloud has already chosen where to rain.
static func is_locked(state: FightState) -> bool:
	return state.rain_steps > 0 or (state.storm_beats < BEATS - 1 and state.storm_beats % 2 == 1)


## Must be called when the beat changes.
static func advance_beat(state: FightState) -> void:
	if not state.storm_beats:
		return
	state.storm_beats -= 1
	if state.storm_beats <= (RAINS - 1) * 2 and state.storm_beats % 2 == 0:
		state.rain_steps = 1
		state.rain_has_hit = false


## Must be called on each step. Returns whether it has to hurt the rival in this one, whose
## [param body] is empty if nothing can hit it.
static func advance(state: FightState, stage: StageData, body: Rect2i) -> bool:
	state.storm_steps += 1
	if not is_locked(state):
		var distance := state.fighters[1 - state.storm_owner].x - state.storm_x
		state.storm_x += clampi(distance, -SPEED, SPEED)
	if not state.rain_steps:
		return false
	var has_reached := (
		state.rain_steps >= HIT_STEP and not state.rain_has_hit and _reaches(state, stage, body)
	)
	state.rain_has_hit = state.rain_has_hit or has_reached
	state.rain_steps += 1
	if state.rain_steps > RAIN_STEPS:
		state.rain_steps = 0
		if not state.storm_beats:
			stop(state)
	return has_reached


static func _reaches(state: FightState, stage: StageData, body: Rect2i) -> bool:
	if not body.has_area():
		return false
	var middle := body.get_center().x
	@warning_ignore("integer_division")
	var is_under := absi(middle - state.storm_x) <= (WIDTH + body.size.x) / 2
	return is_under and not stage.has_roof(middle, body.position.y)
