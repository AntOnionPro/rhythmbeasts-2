class_name Conductor
extends AudioStreamPlayer
## Plays a song and tells where it is, based on the audio that is being heard.

## Emitted once per beat, for lights and animations. Hits must not be judged with it,
## because it can only be emitted once per frame.
signal beat(index: int)

const CROSSFADE_TIME := 0.3
const SILENCE_DB := -40.0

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


## Prepares another song, without playing it. If it does not repeat, [signal finished] is
## emitted at the end.
func set_song(song: SongData, repeats := true) -> void:
	stop()
	stream = song.stream
	var ogg := stream as AudioStreamOggVorbis
	if ogg and ogg.loop != repeats:
		# The original is shared with everybody who uses the song.
		ogg = ogg.duplicate()
		ogg.loop = repeats
		stream = ogg
	_clock = null
	_last_beat = -1
	bpm = song.bpm
	first_beat = song.first_beat


## Plays from the very beginning. Unlike [method play], it forgets where the song was: stopping
## near the end and playing again would count as a repetition.
func play_from_start() -> void:
	_clock = null
	_last_beat = -1
	play()


## Jumps to a beat of the song. What was playing fades out quickly over it.
func play_from_beat(index: int) -> void:
	if playing:
		_fade_out_copy()
	_clock = null
	_last_beat = index - 1
	play(first_beat + index * BeatClock.seconds_per_beat(bpm))


func _fade_out_copy() -> void:
	var tail := AudioStreamPlayer.new()
	tail.stream = stream
	tail.volume_db = volume_db
	tail.bus = bus
	add_child(tail)
	tail.play(get_playback_position())
	var tween := tail.create_tween()
	tween.tween_property(tail, "volume_db", SILENCE_DB, CROSSFADE_TIME)
	tween.tween_callback(tail.queue_free)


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
