class_name SoundData
extends Resource
## A sound effect. To replace it, put another file in [member stream]: no code has to change.

@export var stream: AudioStream
@export_range(-40.0, 12.0, 0.5, "suffix:dB") var volume_db := 0.0
## How much its pitch changes each time, so that it never sounds exactly the same.
@export_range(0.0, 0.5, 0.01) var pitch_variation := 0.05
## Times that it can sound at once. After that, the oldest one stops.
@export_range(1, 8) var voices := 3
