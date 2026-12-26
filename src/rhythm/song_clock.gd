class_name SongClock
extends RefCounted
## Follows the position of a song that may repeat, without ever going backwards.
##
## When the song repeats, the audio jumps back to its loop point. The clock counts that
## as a new pass, so the beats keep counting up.

## A jump back this close to the end of the song is a repetition and not a seek.
const LOOP_MARGIN := 1.0
## Smaller jumps back are noise in the audio clock.
const SEEK_THRESHOLD := 0.25

var _length: float
var _loop_start: float
var _first_beat: float
var _beat_length: float
var _passes := 0
var _last_playback := 0.0
var _heard := 0.0


func _init(length: float, loop_start: float, first_beat: float, bpm: float) -> void:
	_length = length
	_loop_start = loop_start
	_first_beat = first_beat
	_beat_length = BeatClock.seconds_per_beat(bpm)


## Takes the position being played and how long it takes to be heard, both in seconds.
func update(playback: float, delay: float) -> void:
	if playback < _last_playback - SEEK_THRESHOLD:
		if _last_playback > _length - LOOP_MARGIN:
			_passes += 1
		else:
			_passes = 0
			_heard = 0.0
	_last_playback = playback
	_heard = maxf(_heard, playback - delay + _passes * _get_pass_length())


## Returns the second of the song that is being heard.
func get_position() -> float:
	return _heard - _get_heard_passes() * _get_pass_length()


## Returns how many beats have been heard since the first one, counting repetitions.
func get_beat() -> float:
	if _beat_length <= 0.0:
		return 0.0
	var beats_per_pass := ceili((_length - _first_beat) / _beat_length)
	return _get_heard_passes() * beats_per_pass + (get_position() - _first_beat) / _beat_length


func _get_pass_length() -> float:
	return _length - _loop_start


## The end of a pass is still being heard for a moment after the next one starts playing.
func _get_heard_passes() -> int:
	if _heard < _length or _get_pass_length() <= 0.0:
		return 0
	return 1 + floori((_heard - _length) / _get_pass_length())
