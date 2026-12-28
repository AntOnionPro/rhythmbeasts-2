class_name PandaFrames
extends RefCounted
## Frames of the moves that are only of the panda, after the ones of [FighterFrames].

const SIT := FighterFrames.OWN
const SEATED := 56
const SEATED_BLINK := 60
## Three frames for each arm: it takes the fan back, throws it and lowers the arm.
const THROW_NEAR := 61
const THROW_FAR := 64
const DANCE := 67

const DANCE_COUNT := 6
## Seconds still before it sits, and that each frame of doing it lasts.
const SIT_WAIT := 1.0
const SIT_TIME := 0.08
## Steps left of the end in which the arm starts to go down.
const FOLLOW_REST := 10


## Returns -1 if it is not doing any of them.
static func get_frame(fighter: FighterState, beat: float) -> int:
	match fighter.status:
		FighterState.Status.SPECIAL:
			var is_near := fighter.special_key == SpecialMove.Hand.FIRST
			var first := THROW_NEAR if is_near else THROW_FAR
			if not fighter.special_rest:
				return first
			return first + 1 if fighter.special_rest > FOLLOW_REST else first + 2
		FighterState.Status.DANCING:
			return DANCE + posmod(floori(beat * 2.0), DANCE_COUNT)
	return -1


## Changes a frame of being still for the one of being so on the floor. [param time] is how long
## it has been still. The gestures are already drawn seated.
static func get_seated_frame(frame: int, time: float) -> int:
	var seated_time := time - SIT_WAIT
	if seated_time < 0.0 or frame > FighterFrames.BLINK:
		return frame
	if seated_time < SIT_TIME * 2.0:
		return SIT + floori(seated_time / SIT_TIME)
	return SEATED_BLINK if frame == FighterFrames.BLINK else SEATED + frame
