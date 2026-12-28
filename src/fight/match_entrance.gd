class_name MatchEntrance
extends RefCounted
## The fighters run to their places over the stage that was chosen, while the camera moves
## away. The fight has not started yet: only what is shown moves.

const TIME := 1.7
const RUN_TIME := 1.3
## Pixels of the simulation.
const RUN_DISTANCE := 1200.0
## Part of the time in which the health and the rest of the texts appear.
const TEXTS_START := 0.65

var _elapsed := 0.0


func advance(delta: float) -> void:
	_elapsed += delta


func is_finished() -> bool:
	return _elapsed >= TIME


## Returns the beat of the lights, since the music has not started.
func get_beat(bpm: float) -> float:
	return _elapsed / BeatClock.seconds_per_beat(bpm)


func get_zoom() -> float:
	return lerpf(StageCamera.CLOSE_ZOOM, 1.0, smoothstep(0.0, 1.0, _elapsed / TIME))


## From 0 to 1.
func get_texts_amount() -> float:
	return smoothstep(TEXTS_START, 1.0, _elapsed / TIME)


## Returns the fighter in its way to the place where it starts.
func get_fighter(fighter: FighterState) -> FighterState:
	return _get_fighter_at(fighter, _elapsed)


## Returns where it was a step before, to know how fast it goes.
func get_previous_fighter(fighter: FighterState) -> FighterState:
	return _get_fighter_at(fighter, _elapsed - 1.0 / FightSimulation.STEPS_PER_SECOND)


func _get_fighter_at(fighter: FighterState, time: float) -> FighterState:
	var left := 1.0 - clampf(time / RUN_TIME, 0.0, 1.0)
	var distance := RUN_DISTANCE * left * left * FightSimulation.UNITS_PER_PIXEL
	var moved := fighter.copy()
	moved.x -= fighter.facing * roundi(distance)
	moved.running = true
	return moved
