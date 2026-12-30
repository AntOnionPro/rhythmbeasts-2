class_name LaunchEvent
extends RefCounted
## Something that happened in a step of a launch fight and that has to be shown.

enum Type {
	## An attack was pressed. It has [member timing] and [member offset_ms].
	PRESS,
	HIT,
	## The hit sent the rival flying.
	LAUNCH,
	BLOCK,
	GUARD_BREAK,
	## The fighter left the stage and lost a life.
	OUT,
	COME_BACK,
	FIGHT_START,
	## The hole starts to pull towards a side. Nobody caused it.
	PULL,
	## Everything goes back to its place.
	CALM,
	## A small hole comes out at a side. Nobody caused it.
	VISIT,
	## The big one took it.
	MERGE,
	## The fighter won.
	END,
}

var type: Type
## Who caused it.
var fighter: int
var attack := 0
var damage := 0
var is_weak := false
var timing := BeatJudge.Timing.ON_TIME
var offset_ms := 0


func _init(event_type: Type, event_fighter: int) -> void:
	type = event_type
	fighter = event_fighter
