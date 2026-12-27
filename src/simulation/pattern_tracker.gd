class_name PatternTracker
extends RefCounted
## Follows the rhythms of the song in the last hits of a fighter. A hit between two beats is
## only on time if one of them expects it there.

## Steps that the burst of the stage lasts.
const BURST_STEPS := 48
## It throws the rival up, who cannot do anything until it is over.
const BURST_LIFT := 1900
const BURST_STUN_STEPS := 32
const NONE := -1


## The attack that is still on its way counts, because the next one can be pressed before it
## connects.
static func expects(fighter: FighterState, half_beat: int, patterns: Array[SongPattern]) -> bool:
	var hits: Array[int] = fighter.pattern_hits.duplicate()
	if (
		fighter.attack
		and fighter.attack_on_time
		and fighter.attack_contact == FighterState.Contact.NONE
	):
		hits.append(fighter.attack_half_beat)
	for pattern in patterns:
		for count in range(1, mini(hits.size(), pattern.notes.size() - 1) + 1):
			var start: int = hits[-count]
			if half_beat == start + pattern.notes[count] and _matches(hits, count, pattern):
				return true
	return false


## Must be called when an attack on time connects. Returns the pattern that it completes, or
## [constant NONE].
static func add_hit(fighter: FighterState, patterns: Array[SongPattern]) -> int:
	if patterns.is_empty():
		return NONE
	fighter.pattern_hits.append(fighter.attack_half_beat)
	var longest := 0
	for i in patterns.size():
		longest = maxi(longest, patterns[i].notes.size())
		if get_progress(fighter, patterns[i]) == patterns[i].notes.size():
			# The last one can also be the first of the next time.
			fighter.pattern_hits = [fighter.attack_half_beat]
			return i
	if fighter.pattern_hits.size() > longest:
		fighter.pattern_hits.pop_front()
	return NONE


## Returns how many hits of a pattern have been done.
static func get_progress(fighter: FighterState, pattern: SongPattern) -> int:
	for count in range(mini(fighter.pattern_hits.size(), pattern.notes.size()), 0, -1):
		if _matches(fighter.pattern_hits, count, pattern):
			return count
	return 0


## Whether the last hits are the first ones of the pattern. It always starts on a beat.
static func _matches(hits: Array[int], count: int, pattern: SongPattern) -> bool:
	var start: int = hits[-count]
	if posmod(start, 2):
		return false
	for i in count:
		if hits[i - count] - start != pattern.notes[i]:
			return false
	return true
