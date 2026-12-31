class_name PigFrames
extends RefCounted
## Frames of the moves that are only of the pig, after the ones of [FighterFrames].

const CHARGE := FighterFrames.OWN
const THROW := 58
const TIRED := 60
const CAST := 61
const DIVE := 65
const EMERGE := 70

## First frame of the combos of always the same keys and of the attacks of the air. The sheets of
## the fire around the body start here.
const MOVES := EMERGE + 5
const METEOR := MOVES + 16
const AIR_ATTACKS: Array[int] = [MOVES + 28, MOVES + 32]
## Last step of each frame. The hit is always in the first step in which it can connect.
const AIR_ENDS: Array[Array] = [[5, 9, 14], [4, 9, 13, 18]]
## The same for each combo of the pig, in its order. The fist of the first one leaves before
## it hits.
const COMBOS: Array[int] = [MOVES, MOVES + 7, METEOR]
const COMBO_ENDS: Array[Array] = [
	[4, 8, 13, 21, 26, 30],
	[4, 8, 11, 14, 17, 20, 23, 27],
	[3, 6, 9, 12, 15, 18, 21, 24, 28, 33, 39],
]
## Turns of the meteor, also seen when it jumps while running.
const TURN := METEOR + 2
## The combo in which a fist flies away.
const ROCKET := 1

const CHARGE_COUNT := 4
const DIVE_COUNT := 5
const EMERGE_COUNT := 5
## Steps of each frame of the charge until the last two, that repeat.
const CHARGE_STEPS := 14
const CHARGE_LOOP_STEPS := 4
## Steps left of the end in which each frame of the throw starts to be seen.
const FOLLOW_REST := 17
const TIRED_REST := 11
const CAST_LOOP_STEPS := 5
const CAST_EDGE_STEPS := 5


## Returns -1 if it is not doing any of them.
static func get_frame(fighter: FighterState) -> int:
	match fighter.status:
		FighterState.Status.SPECIAL:
			return _get_special_frame(fighter)
		FighterState.Status.CASTING:
			return _get_cast_frame(fighter)
		FighterState.Status.DIVING:
			return DIVE + _get_part(fighter, Burrow.DIVE_STEPS, DIVE_COUNT)
		FighterState.Status.EMERGING:
			return EMERGE + _get_part(fighter, Burrow.EMERGE_STEPS, EMERGE_COUNT)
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


## The fire grows between its fists until it is thrown.
static func _get_special_frame(fighter: FighterState) -> int:
	if fighter.special_rest:
		if fighter.special_rest > FOLLOW_REST:
			return THROW
		return THROW + 1 if fighter.special_rest > TIRED_REST else TIRED
	@warning_ignore("integer_division")
	var grown := fighter.charge_steps / CHARGE_STEPS
	if grown < CHARGE_COUNT - 1:
		return CHARGE + grown
	@warning_ignore("integer_division")
	return CHARGE + CHARGE_COUNT - 2 + fighter.charge_steps / CHARGE_LOOP_STEPS % 2


static func _get_cast_frame(fighter: FighterState) -> int:
	if fighter.status_steps > FloorFlames.CAST_STEPS - CAST_EDGE_STEPS:
		return CAST
	if fighter.status_steps <= CAST_EDGE_STEPS:
		return CAST + 3
	@warning_ignore("integer_division")
	return CAST + 1 + fighter.status_steps / CAST_LOOP_STEPS % 2


static func _get_part(fighter: FighterState, steps: int, count: int) -> int:
	@warning_ignore("integer_division")
	return clampi((steps - fighter.status_steps) * count / steps, 0, count - 1)
