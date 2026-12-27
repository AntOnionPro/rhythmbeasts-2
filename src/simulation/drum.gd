class_name Drum
extends RefCounted
## Rules of the drum of a stage. Hit on the beat, it makes a wave that pushes the rival.

## Beats that it rests after sounding.
const REST_BEATS := 8
const WAVE_SPEED := 36 * FightSimulation.UNITS_PER_PIXEL
const WAVE_STEPS := 25
const PUSH_DISTANCE := 320 * FightSimulation.UNITS_PER_PIXEL
const PUSH_STEPS := 16


static func can_sound(state: FightState, stage: StageData) -> bool:
	return stage.drum.has_area() and not state.drum_beats


static func sound(state: FightState, fighter: int) -> void:
	state.drum_beats = REST_BEATS
	state.wave_steps = 1
	state.wave_owner = fighter
	state.wave_has_pushed = false


## Returns whether the wave reaches the rival in this step. It only does it once.
static func advance_wave(state: FightState, stage: StageData, rival: Vector2i) -> bool:
	var radius := state.wave_steps * WAVE_SPEED
	state.wave_steps = (state.wave_steps + 1) % (WAVE_STEPS + 1)
	if state.wave_has_pushed or not _is_near(stage, rival, radius):
		return false
	state.wave_has_pushed = true
	return true


## Returns whether the wave would reach a fighter before ending.
static func can_reach(stage: StageData, rival: Vector2i) -> bool:
	return _is_near(stage, rival, WAVE_STEPS * WAVE_SPEED)


## Returns the area of the drum in units of the simulation.
static func get_area(stage: StageData) -> Rect2i:
	return Rect2i(
		stage.drum.position * FightSimulation.UNITS_PER_PIXEL,
		stage.drum.size * FightSimulation.UNITS_PER_PIXEL
	)


static func _is_near(stage: StageData, rival: Vector2i, radius: int) -> bool:
	return (rival - get_area(stage).get_center()).length_squared() <= radius * radius
