class_name BeatJudge
extends RefCounted
## Decides whether a hit was on the beat. Only uses integers, so that every computer
## gets the same result.

enum Timing { EARLY, ON_TIME, LATE }

## The BPM are counted in tenths, because some songs do not have a whole number.
const BPM_PARTS := 10
const BEAT := 60_000 * BPM_PARTS
const HALF_BEAT := BEAT / 2
## A hit between two beats cannot be farther from its moment, or it would be of a beat.
const QUARTER_BEAT := BEAT / 4

## Tenths of BPM.
var _bpm: int
var _first_beat_ms: int
var _window_ms: int


func _init(bpm: float, first_beat_ms: int, window_ms: int) -> void:
	_bpm = roundi(bpm * BPM_PARTS)
	_first_beat_ms = first_beat_ms
	_window_ms = window_ms


## Returns the milliseconds between a moment of the song and its closest beat.
## It is negative before the beat and positive after it. [param on_half] measures to the closest
## middle of two beats.
func get_offset_ms(song_ms: int, on_half := false) -> int:
	var offset := _get_scaled_offset(song_ms, on_half)
	@warning_ignore("integer_division")
	return signi(offset) * ((absi(offset) * 2 + _bpm) / (_bpm * 2))


func judge(song_ms: int, on_half := false) -> Timing:
	var offset := _get_scaled_offset(song_ms, on_half)
	var window := _window_ms * _bpm
	if on_half:
		window = mini(window, QUARTER_BEAT)
	if absi(offset) <= window:
		return Timing.ON_TIME
	return Timing.EARLY if offset < 0 else Timing.LATE


func get_beat(song_ms: int) -> int:
	return _divide((song_ms - _first_beat_ms) * _bpm + HALF_BEAT, BEAT)


## Returns the closest half of a beat. The even ones are beats.
func get_half_beat(song_ms: int) -> int:
	return _divide((song_ms - _first_beat_ms) * _bpm + QUARTER_BEAT, HALF_BEAT)


## Always down, also before the first beat.
func _divide(value: int, unit: int) -> int:
	@warning_ignore("integer_division")
	return (value - posmod(value, unit)) / unit


## Offset multiplied by the BPM: a beat lasts exactly [constant BEAT] of these units, while in
## milliseconds it usually has decimals.
func _get_scaled_offset(song_ms: int, on_half: bool) -> int:
	var start := HALF_BEAT if on_half else 0
	var offset := posmod((song_ms - _first_beat_ms) * _bpm - start, BEAT)
	return offset - BEAT if offset * 2 > BEAT else offset
