class_name Conductor
extends AudioStreamPlayer
## Plays a song and tells where it is, based on the audio that is being heard.

@export var bpm := 120.0
## Second of the song where the first beat falls.
@export var first_beat := 0.0


## Returns the second of the song that is being heard, or 0.0 if it is not playing.
func get_song_position() -> float:
	if not playing:
		return 0.0
	var latency := AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
	return maxf(get_playback_position() + latency, 0.0)


## Returns how many beats have passed since the first one. The decimals are the beat progress.
func get_beat_position() -> float:
	var beat_length := BeatClock.seconds_per_beat(bpm)
	if beat_length <= 0.0:
		return 0.0
	return (get_song_position() - first_beat) / beat_length
