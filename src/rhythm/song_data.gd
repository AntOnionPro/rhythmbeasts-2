class_name SongData
extends Resource
## A song and the moments of it that the fight needs.

@export var stream: AudioStream
## Its stamp in the album. It must not change. Empty if it is only heard in the menu, because the
## stamps of the songs are won in the fights.
@export var stamp: StringName
## Build up of the clash, with the same BPM and [constant Clash.BEATS] beats. Without it, the song
## goes on.
@export var clash_stream: AudioStream
@export var bpm := 120.0
## Second of the song where the first beat falls.
@export var first_beat := 0.0
## Beat in which the fight of each round starts, usually a drop.
@export var fight_beat := 4
## Beats in which each intense part starts and ends, in order. The rest of the song is calm.
@export var intense_parts: Array[Vector2i] = []


func get_beat_time(beat: int) -> float:
	return first_beat + beat * BeatClock.seconds_per_beat(bpm)
