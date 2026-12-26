class_name SongData
extends Resource
## A song and the moments of it that the fight needs.

@export var stream: AudioStream
@export var bpm := 120.0
## Second of the song where the first beat falls.
@export var first_beat := 0.0
## Beat in which the fight of the first round starts.
@export var first_round_beat := 4
## Beat in which the fight of the other rounds starts, usually a drop.
@export var next_rounds_beat := 4
## Beats in which each intense part starts and ends, in order. The rest of the song is calm.
@export var intense_parts: Array[Vector2i] = []


func get_beat_time(beat: int) -> float:
	return first_beat + beat * BeatClock.seconds_per_beat(bpm)
