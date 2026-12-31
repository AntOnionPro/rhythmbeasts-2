class_name FightEvent
extends RefCounted
## Something that happened in a step and that the presentation may want to show.

enum Type {
	## An attack was pressed. It has [member attack], [member timing] and [member offset_ms].
	PRESS,
	## An attack connected. It has [member damage].
	HIT,
	## The hit completed a combo of the song. It has [member pattern] and its extra
	## [member damage].
	SONG_COMBO,
	## An attack was blocked. It has [member damage].
	BLOCK,
	## The hay of the rival stopped an attack.
	HAY,
	## The attack that was blocked broke the guard of the rival.
	GUARD_BREAK,
	## The lava burnt the fighter. It has [member damage].
	BURN,
	## The petals of the fighter reached the rival. It has [member damage].
	PETALS,
	## The fighter fell from the sky over the rival. It has [member damage].
	HUNT,
	## The drum of the stage sounded, hit on the beat or in the dance of the fighter.
	DRUM,
	## The fighter lost all the health and flies away from the stage.
	KNOCKOUT,
	## Both fighters clash. Nobody caused it.
	CLASH_START,
	## A hit of a clash.
	CLASH_HIT,
	## The fighter won the clash, or nobody. It has the [member damage] that each loser received.
	CLASH_END,
	## A round other than the first one started. Nobody caused it.
	ROUND_START,
	## The fighter won the match.
	MATCH_END,
	## The acid of the fighter rained over the rival. It has [member damage].
	ACID,
	## The hit completed a combo of always the same keys. It has [member combo] and its extra
	## [member damage].
	FIXED_COMBO,
	## The fire that the fighter left on the rival hurt them again. It has [member damage].
	SCORCH,
}

var type: Type
## Index of the fighter that caused it.
var fighter: int
var attack: int
var timing: BeatJudge.Timing
var offset_ms: int
var damage: int
## Whether it was off the beat in a musical fight, so it hurts less and does not stop the rival.
var is_weak := false
## Combo of the song that was completed, or null.
var pattern: SongPattern
## Combo of always the same keys that was completed, or null.
var combo: ComboData


func _init(event_type: Type, event_fighter: int) -> void:
	type = event_type
	fighter = event_fighter
