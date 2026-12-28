class_name MenuTimeline
extends RefCounted
## Says how lit the menu is at each moment of a song.

const LIGHT_UP_TIME := 0.12
const FADE_OUT_TIME := 1.7
## Beats before an intense part in which the glow starts to grow.
const BUILD_UP_BEATS := 16
const FLASH_TIME := 0.5
## Seconds at the start and the end of the song in which everything fades.
const PRESENCE_TIME := 1.0

## Seconds in which each intense part of the song starts and ends.
var _parts: Array[Vector2] = []
var _build_up_time: float
var _length: float


func _init(song: SongData) -> void:
	for part in song.intense_parts:
		_parts.append(Vector2(song.get_beat_time(part.x), song.get_beat_time(part.y)))
	_build_up_time = BUILD_UP_BEATS * BeatClock.seconds_per_beat(song.bpm)
	_length = song.stream.get_length()


## Returns 0.0 when the menu is dark and 1.0 when it has all its color.
func get_light(position: float) -> float:
	var light := 0.0
	for part in _parts:
		var on := smoothstep(part.x, part.x + LIGHT_UP_TIME, position)
		var off := smoothstep(part.y, part.y + FADE_OUT_TIME, position)
		light = maxf(light, on - off)
	return light


## Returns how close the next intense part is, from 0.0 to 1.0.
func get_build_up(position: float) -> float:
	for part in _parts:
		if position < part.x:
			return clampf(1.0 - (part.x - position) / _build_up_time, 0.0, 1.0)
	return 0.0


## Returns the strength of the single flash that opens each intense part.
func get_flash(position: float) -> float:
	for part in _parts:
		if position >= part.x and position < part.x + FLASH_TIME:
			return 1.0 - (position - part.x) / FLASH_TIME
	return 0.0


## Returns 0.0 at both ends of the song and 1.0 in the rest.
func get_presence(position: float) -> float:
	var margin := minf(position, _length - position)
	return smoothstep(0.0, PRESENCE_TIME, margin)
