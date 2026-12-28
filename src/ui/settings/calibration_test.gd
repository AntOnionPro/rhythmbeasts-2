class_name CalibrationTest
extends RefCounted
## Measures how far from the beat the player presses, to correct it afterwards.

const BPM := 100
const BEAT_MS := 60_000 / BPM
const FIRST_BEAT_MS := 600
## The first beats are only to catch the rhythm.
const LEAD_BEATS := 4
const BEATS := 12
const MIN_PRESSES := 8
## Usual distance to the result. With more than this there was no rhythm.
const MAX_SPREAD_MS := 60
const ROUNDING_MS := 5

var _offsets: Array[int] = []


## Returns whether it counts. [param song_ms] is what was being heard.
func add_press(song_ms: float) -> bool:
	var from_first := roundi(song_ms) - FIRST_BEAT_MS
	var beat := roundi(float(from_first) / BEAT_MS)
	if beat < LEAD_BEATS or _offsets.size() == BEATS:
		return false
	_offsets.append(from_first - beat * BEAT_MS)
	return true


func get_count() -> int:
	return _offsets.size()


func is_clear() -> bool:
	if _offsets.size() < MIN_PRESSES:
		return false
	var middle := _get_middle(_offsets)
	var distances: Array[int] = []
	distances.assign(_offsets.map(func(offset: int) -> int: return absi(offset - middle)))
	return _get_middle(distances) <= MAX_SPREAD_MS


## Some presses far from the others do not change it.
func get_result() -> int:
	return snappedi(_get_middle(_offsets), ROUNDING_MS)


func _get_middle(values: Array[int]) -> int:
	var sorted := values.duplicate()
	sorted.sort()
	@warning_ignore("integer_division")
	var half := sorted.size() / 2
	@warning_ignore("integer_division")
	return sorted[half] if sorted.size() % 2 else (sorted[half - 1] + sorted[half]) / 2
