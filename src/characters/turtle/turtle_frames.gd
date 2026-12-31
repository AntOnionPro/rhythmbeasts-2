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
## First frame of the combos of always the same keys and of the attacks of the air. The sheets of
## the water around the body start here.
const MOVES := SHELL + SHELL_COUNT
## Rolls in its shell when it jumps while running.
const TURN := MOVES + 25
const AIR_ATTACKS: Array[int] = [TURN + 5, TURN + 10]
## Last step of each frame. The hit is always in the first step in which it can connect.
const AIR_ENDS: Array[Array] = [[5, 8, 11, 14], [4, 9, 14, 20]]
## The same for each combo of the turtle, in its order.
const COMBOS: Array[int] = [MOVES, MOVES + 8, MOVES + 15]
const COMBO_ENDS: Array[Array] = [
	[4, 9, 13, 17, 21, 25, 30],
	[5, 10, 14, 17, 22, 28],
	[4, 8, 11, 14, 17, 20, 23, 26, 32],
]
## Number of the combo whose water runs under the floor. See [TurtleEffects].
const GEYSER := 2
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


## Returns the frame of the last hit of a combo or of an attack of the air, or -1.
static func get_move_frame(fighter: FighterState) -> int:
	if fighter.finisher:
		var i := fighter.finisher - 1
		return COMBOS[i] + FighterFrames.count_ended(COMBO_ENDS[i], fighter.attack_step)
	if fighter.attack and fighter.attack_in_air:
		var i := fighter.attack - 1
		return AIR_ATTACKS[i] + FighterFrames.count_ended(AIR_ENDS[i], fighter.attack_step)
	return -1


static func _get_water_frame(fighter: FighterState, beat: float, swum: float) -> int:
	if not fighter.is_in_water:
		return -1
	if fighter.velocity_y < -LEAP_SPEED * FightSimulation.JUMP_SPEED:
		@warning_ignore("integer_division")
		return SHELL + posmod(fighter.y / FightSimulation.UNITS_PER_PIXEL / 40, SHELL_COUNT)
	var strokes := swum / SWIM_CYCLE + beat * REST_STROKES
	return SWIM + posmod(floori(strokes * SWIM_COUNT), SWIM_COUNT)
