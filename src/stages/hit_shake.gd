class_name HitShake
extends RefCounted
## Small shake of the camera when a hit connects: a sharp jolt to where the hit goes, that
## bounces a few times and fades. It only moves what is seen, so the rhythm is not affected.

## In seconds. It ends before the next beat of any song.
const TIME := 0.26
## Pixels of the art.
const DISTANCE := 3.0
## Part of the jolt that also goes up. Never down, because there is nothing over the stages.
const RISE := 0.6
## Bounces per second.
const SWINGS := 14.0
## Part of the shake of the hits off the beat and of the ones that come one after another.
const LIGHT := 0.5

var _elapsed := TIME
var _reach := Vector2.ZERO


## [param side] is where the hit goes, -1 or 1.
func start(side: int, is_light: bool) -> void:
	_elapsed = 0.0
	_reach = Vector2(side, -RISE) * DISTANCE * (LIGHT if is_light else 1.0)


## Returns where the camera is now, in whole pixels of the art, and moves on.
func advance(delta: float) -> Vector2:
	if _elapsed >= TIME or not Settings.has_shake:
		_elapsed = TIME
		return Vector2.ZERO
	var swing := cos(_elapsed * SWINGS * TAU) * (1.0 - _elapsed / TIME)
	_elapsed += delta
	return Vector2(_reach.x * swing, _reach.y * absf(swing)).round()
