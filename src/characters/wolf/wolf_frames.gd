class_name WolfFrames
extends RefCounted
## Frames of the moves that are only of the wolf, after the ones of [FighterFrames].

const SPECIAL := FighterFrames.OWN
## Steps in which an arm goes down in each swipe of the special move.
const SWIPE_STEPS := 3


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
