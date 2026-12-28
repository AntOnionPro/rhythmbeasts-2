class_name EagleFrames
extends RefCounted
## Frames of the moves that are only of the eagle, after the ones of [FighterFrames].

const GLIDE := FighterFrames.OWN
const AIR_JUMP := 58
## It gathers the wind, raises it and keeps the wings up.
const LIFT := 61
## It takes the wings back, blows and lowers them.
const STUN := 64
const MEDITATE := 67
const MEDITATE_PEEK := 71
const TAKEOFF := 72
const DIVE := 74

const GLIDE_COUNT := 4
const FLAP_STEPS := 5
## Parts of the speed of the second jump in which its wings are still up, and going down.
const WINGS_UP := 0.85
const WINGS_DOWN := 0.4
## Steps left of the end of the gust in which the wings start to go down.
const FOLLOW_REST := 9
## Seconds still before it meditates.
const MEDITATE_WAIT := 2.5


## Returns -1 if it is not doing any of them. [param falls] is whether it is going down in the
## hunt.
static func get_frame(fighter: FighterState, beat: float, falls: bool) -> int:
	match fighter.status:
		FighterState.Status.FREE:
			return _get_air_frame(fighter, beat)
		FighterState.Status.SPECIAL:
			return _get_wind_frame(fighter)
		FighterState.Status.HUNTING:
			@warning_ignore("integer_division")
			var flap := fighter.altitude / SkyHunt.SHADOW_SPEED / FLAP_STEPS % 2
			return (DIVE if falls else TAKEOFF) + flap
	return -1


## Changes a frame of being still for the one of doing so with its eyes closed.
static func get_meditating_frame(frame: int, time: float) -> int:
	if time < MEDITATE_WAIT or frame > FighterFrames.BLINK:
		return frame
	return MEDITATE_PEEK if frame == FighterFrames.BLINK else MEDITATE + frame


static func _get_air_frame(fighter: FighterState, beat: float) -> int:
	if fighter.on_floor:
		return -1
	if fighter.is_gliding:
		return GLIDE + posmod(floori(beat * 2.0), GLIDE_COUNT)
	if not fighter.has_air_jumped or fighter.velocity_y >= 0:
		return -1
	var rise := -float(fighter.velocity_y) / Flight.JUMP_SPEED
	if rise > WINGS_UP:
		return AIR_JUMP
	return AIR_JUMP + 1 if rise > WINGS_DOWN else AIR_JUMP + 2


static func _get_wind_frame(fighter: FighterState) -> int:
	var first := LIFT if fighter.special_key == WindMove.LIFT_KEY else STUN
	if not fighter.special_rest:
		return first
	return first + 1 if fighter.special_rest > FOLLOW_REST else first + 2
