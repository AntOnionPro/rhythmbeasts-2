class_name TurtleFrames
extends RefCounted
## Frames of the moves that are only of the turtle, after the ones of [FighterFrames].

const SWIM := FighterFrames.OWN
const CAST := 60
## It takes the hands back, throws the water and lowers them.
const BUBBLE := 63
const WAVE := 66
const SHELL := 69

const SWIM_COUNT := 6
const SHELL_COUNT := 6
## Pixels that a whole stroke advances, and strokes per beat if it does not advance.
const SWIM_CYCLE := 420.0
const REST_STROKES := 0.5
## Speed up from which it leaves the water spinning in its shell, compared to the jump.
const LEAP_SPEED := 0.55
## Steps left of the end in which the arms start to go down.
const FOLLOW_REST := 9


## Returns -1 if it is not doing any of them. [param swum] is what it has swum, in pixels.
static func get_frame(fighter: FighterState, beat: float, swum: float) -> int:
	match fighter.status:
		FighterState.Status.FREE:
			return _get_water_frame(fighter, beat, swum)
		FighterState.Status.SPECIAL:
			var first := BUBBLE if fighter.special_key == WaterMove.BUBBLE_KEY else WAVE
			if not fighter.special_rest:
				return first
			return first + 1 if fighter.special_rest > FOLLOW_REST else first + 2
		FighterState.Status.CASTING:
			if fighter.status_steps > AcidStorm.CAST_STEPS - 6:
				return CAST
			return CAST + 1 + posmod(floori(beat * 4.0), 2)
	return -1


static func _get_water_frame(fighter: FighterState, beat: float, swum: float) -> int:
	if not fighter.is_in_water:
		return -1
	if fighter.velocity_y < -LEAP_SPEED * FightSimulation.JUMP_SPEED:
		@warning_ignore("integer_division")
		return SHELL + posmod(fighter.y / FightSimulation.UNITS_PER_PIXEL / 40, SHELL_COUNT)
	var strokes := swum / SWIM_CYCLE + beat * REST_STROKES
	return SWIM + posmod(floori(strokes * SWIM_COUNT), SWIM_COUNT)
