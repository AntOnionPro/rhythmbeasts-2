class_name FightEvent
extends RefCounted
## Something that happened in a step and that the presentation may want to show.

enum Type {
	## An attack was pressed. It has [member attack], [member timing] and [member offset_ms].
	PRESS,
	## An attack connected. It has [member damage].
	HIT,
	## An attack was blocked. It has [member damage].
	BLOCK,
	## The attack that was blocked broke the guard of the rival.
	GUARD_BREAK,
	## A round other than the first one started. Nobody caused it.
	ROUND_START,
	## The fighter won the match.
	MATCH_END,
}

var type: Type
## Index of the fighter that caused it.
var fighter: int
var attack: int
var timing: BeatJudge.Timing
var offset_ms: int
var damage: int


func _init(event_type: Type, event_fighter: int) -> void:
	type = event_type
	fighter = event_fighter
