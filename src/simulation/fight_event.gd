class_name FightEvent
extends RefCounted
## Something that happened in a step and that the presentation may want to show.

enum Type { ATTACK }

var type: Type
## Index of the fighter that caused it.
var fighter: int
var attack: int
var timing: BeatJudge.Timing
var offset_ms: int
