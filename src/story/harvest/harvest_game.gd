class_name HarvestGame
extends RefCounted
## Judges the kicks of the harvest. It cannot be lost: a cane that is missed only hits back.
## Other fights of the story give it their own notes.

enum Result { PENDING, PERFECT, GOOD, EARLY, LATE, WRONG }

## Seconds around the moment of a cane.
const PERFECT_WINDOW := 0.06
const GOOD_WINDOW := 0.13
## A kick this early fails. Before that, it is not for that cane.
const EARLY_WINDOW := 0.24

var results: Array[Result] = []
## Beat in which each cane was cut or missed.
var moments: Array[float] = []
var streak := 0
var best_streak := 0

## Beat and key of each one.
var notes: Array[Vector2i]

var _bpm: float


func _init(bpm: float, new_notes := HarvestChart.NOTES) -> void:
	_bpm = bpm
	notes = new_notes
	results.resize(notes.size())
	moments.resize(notes.size())


## Returns the cane that it was for, or -1 if there was none close enough.
func press(kick: HarvestChart.Kick, beat: float) -> int:
	var index := get_next()
	if index < 0:
		return -1
	var note := notes[index]
	var offset := (beat - note.x) * BeatClock.seconds_per_beat(_bpm)
	if offset < -EARLY_WINDOW:
		return -1
	if offset < -GOOD_WINDOW:
		_decide(index, Result.EARLY, beat)
	elif kick != note.y:
		_decide(index, Result.WRONG, beat)
	elif absf(offset) <= PERFECT_WINDOW:
		_decide(index, Result.PERFECT, beat)
	else:
		_decide(index, Result.GOOD, beat)
	return index


## Returns the cane that has just been missed because nobody kicked it, or -1.
func pass_time(beat: float) -> int:
	var index := get_next()
	if index < 0:
		return -1
	var limit := GOOD_WINDOW / BeatClock.seconds_per_beat(_bpm)
	if beat <= notes[index].x + limit:
		return -1
	_decide(index, Result.LATE, beat)
	return index


## Returns the first cane that has not been decided, or -1 at the end.
func get_next() -> int:
	return results.find(Result.PENDING)


func is_cut(index: int) -> bool:
	return results[index] in [Result.PERFECT, Result.GOOD]


func count_cut() -> int:
	return (
		results
		. filter(func(one: Result) -> bool: return one in [Result.PERFECT, Result.GOOD])
		. size()
	)


func count_perfect() -> int:
	return results.count(Result.PERFECT)


func _decide(index: int, result: Result, beat: float) -> void:
	results[index] = result
	moments[index] = beat
	streak = streak + 1 if is_cut(index) else 0
	best_streak = maxi(best_streak, streak)
