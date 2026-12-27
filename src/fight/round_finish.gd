class_name RoundFinish
extends RefCounted
## The last hit of a round: everything goes slowly and only the fighters keep their color. Then
## the loser flies away. The simulation is the same, it is only shown slower.

## Seconds of slow motion, and the steps that the simulation takes in each real one. The loser
## stays in the place of the hit during its first steps.
const SLOW_TIME := 1.1
const SLOW_RATE := 0.16
## The hit that wins the match.
const FINAL_SLOW_TIME := 1.9
const FINAL_SLOW_RATE := 0.095
const ENTER_TIME := 0.14
const LEAVE_TIME := 0.45
## They keep the pixels of the art whole: five or six of the screen instead of three.
const ZOOM := 5.0 / 3.0
const FINAL_ZOOM := 2.0
## Part of the screen that both fighters can take.
const MAX_WIDTH := 0.7
## Pixels that the bodies take around their feet.
const BODY_ROOM := 300.0
const BODY_CENTER := Vector2(0, -130)

var is_final := false
## Middle of both fighters, in pixels of the simulation.
var focus := Vector2.ZERO
var zoom := 1.0

var _time := 0.0
var _steps := 0.0


## [param view_width] is the one of the screen.
func _init(state: FightState, view_width: float) -> void:
	is_final = state.fighters.any(
		func(fighter: FighterState) -> bool: return fighter.rounds_won == MatchRules.ROUNDS_TO_WIN
	)
	var first := _get_feet(state.fighters[0])
	var second := _get_feet(state.fighters[1])
	focus = (first + second) / 2.0 + BODY_CENTER
	var distance := (first - second).abs()
	var needed := maxf(distance.x, distance.y * 16.0 / 9.0) + BODY_ROOM
	var limit := view_width * MAX_WIDTH / (needed * StageCamera.WORLD_SCALE)
	zoom = clampf(limit, 1.0, FINAL_ZOOM if is_final else ZOOM)


func advance(delta: float) -> void:
	_time += delta


## Returns whether the simulation has to advance in this step of the engine.
func take_step() -> bool:
	if not is_slow():
		return true
	_steps += FINAL_SLOW_RATE if is_final else SLOW_RATE
	if _steps < 1.0:
		return false
	_steps -= 1.0
	return true


## Returns how far it is between the last two steps of the simulation.
func get_step_part() -> float:
	return minf(_steps, 1.0)


func is_slow() -> bool:
	return _time < _get_slow_time()


func is_finished() -> bool:
	return _time >= _get_slow_time() + LEAVE_TIME


## Strength of the camera and of the gray, from 0 to 1.
func get_amount() -> float:
	var enter := smoothstep(0.0, ENTER_TIME, _time)
	return enter * (1.0 - smoothstep(0.0, LEAVE_TIME, _time - _get_slow_time()))


func _get_slow_time() -> float:
	return FINAL_SLOW_TIME if is_final else SLOW_TIME


func _get_feet(fighter: FighterState) -> Vector2:
	return Vector2(fighter.x, fighter.y) / FightSimulation.UNITS_PER_PIXEL
