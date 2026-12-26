class_name BeatJudge
extends RefCounted
## Decides whether a hit was on the beat. Only uses integers, so that every computer
## gets the same result.

enum Timing { EARLY, ON_TIME, LATE }

const MS_PER_MINUTE := 60_000

var _bpm: int
var _first_beat_ms: int
var _window_ms: int


func _init(bpm: int, first_beat_ms: int, window_ms: int) -> void:
	_bpm = bpm
	_first_beat_ms = first_beat_ms
	_window_ms = window_ms


## Returns the milliseconds between a moment of the song and its closest beat.
## It is negative before the beat and positive after it.
func get_offset_ms(song_ms: int) -> int:
	var offset := _get_scaled_offset(song_ms)
	@warning_ignore("integer_division")
	return signi(offset) * ((absi(offset) * 2 + _bpm) / (_bpm * 2))


func judge(song_ms: int) -> Timing:
	var offset := _get_scaled_offset(song_ms)
	if absi(offset) <= _window_ms * _bpm:
		return Timing.ON_TIME
	return Timing.EARLY if offset < 0 else Timing.LATE


## Offset multiplied by the BPM: a beat lasts exactly 60000 of these units, while in
## milliseconds it usually has decimals.
func _get_scaled_offset(song_ms: int) -> int:
	var offset := posmod((song_ms - _first_beat_ms) * _bpm, MS_PER_MINUTE)
	return offset - MS_PER_MINUTE if offset * 2 > MS_PER_MINUTE else offset
