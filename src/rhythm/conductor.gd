class_name Conductor
extends AudioStreamPlayer
## Plays a song and tells where it is, based on the audio that is being heard.

## Emitted once per beat, for lights and animations. Hits must not be judged with it,
## because it can only be emitted once per frame.
signal beat(index: int)

@export var bpm := 120.0
## Second of the song where the first beat falls.
@export var first_beat := 0.0

var _clock: SongClock
var _last_beat := -1


func _process(_delta: float) -> void:
	var index := floori(get_beat_position())
	if index > _last_beat and playing:
		beat.emit(index)
	_last_beat = index


## Returns the second of the song that is being heard, or 0.0 if it is not playing.
func get_song_position() -> float:
	return _clock.get_position() if _update_clock() else 0.0


## Returns how many beats have passed since the first one, also when the song repeats.
## The decimals are the beat progress.
func get_beat_position() -> float:
	return _clock.get_beat() if _update_clock() else 0.0


func _update_clock() -> bool:
	if not playing:
		return false
	if not _clock:
		var song := stream as AudioStreamOggVorbis
		var loop_start := song.loop_offset if song else 0.0
		_clock = SongClock.new(stream.get_length(), loop_start, first_beat, bpm)
	var delay := AudioServer.get_output_latency() - AudioServer.get_time_since_last_mix()
	_clock.update(get_playback_position(), delay)
	return true
