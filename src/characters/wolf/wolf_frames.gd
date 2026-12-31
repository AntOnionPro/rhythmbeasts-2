class_name WolfFrames
extends RefCounted
## Frames of the moves that are only of the wolf, after the ones of [FighterFrames].

const SPECIAL := FighterFrames.OWN
## Steps in which an arm goes down in each swipe of the special move.
const SWIPE_STEPS := 3
## First frame of the combos of always the same keys and of the attacks of the air. The sheets of
## the air around the body start here.
const MOVES := SPECIAL + 6
const STALK := MOVES + 7
const AIR_ATTACKS: Array[int] = [MOVES + 27, MOVES + 31]
## Last step of each frame. The hit is always in the first step in which it can connect.
const AIR_ENDS: Array[Array] = [[4, 8, 13], [2, 5, 8, 12, 18]]
## The same for each combo of the wolf, in its order.
const COMBOS: Array[int] = [MOVES, STALK, MOVES + 18]
const COMBO_ENDS: Array[Array] = [
	[4, 7, 10, 14, 19, 25],
	[3, 6, 9, 12, 15, 18, 21, 24, 28, 34],
	[4, 8, 10, 13, 16, 19, 22, 26],
]
## Turns of the jump over the rival, also seen when it jumps while running.
const TURN := STALK + 2


## One arm in each swipe. It is prepared before the first one and tired at the end.
static func get_special_frame(fighter: FighterState) -> int:
	if fighter.special_rest:
		return SPECIAL + 5
	if not fighter.special_swipes:
		return SPECIAL
	var first := SPECIAL + 1 + 2 * get_arm(fighter)
	return first if fighter.special_step < SWIPE_STEPS else first + 1


## Returns 0 if the last swipe was with the far arm and 1 if it was with the near one.
static func get_arm(fighter: FighterState) -> int:
	return posmod(fighter.special_swipes - 1, 2)


## Returns the frame of the last hit of a combo or of an attack of the air, or -1.
static func get_move_frame(fighter: FighterState) -> int:
	if fighter.finisher:
		var i := fighter.finisher - 1
		return COMBOS[i] + FighterFrames.count_ended(COMBO_ENDS[i], fighter.attack_step)
	if fighter.attack and fighter.attack_in_air:
		var i := fighter.attack - 1
		return AIR_ATTACKS[i] + FighterFrames.count_ended(AIR_ENDS[i], fighter.attack_step)
	return -1
