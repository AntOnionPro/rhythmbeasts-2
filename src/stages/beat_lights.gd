class_name BeatLights
extends Node2D
## Lights of the lamps and torches of a stage, that shine on each beat.

const RINGS := 4
const SHINE := 0.16
const REST := 0.4

## Middle of each light, and its radius as the third value.
@export var lights: Array[Vector3i] = []
@export var color := Color("ffb347")

var _strength := -1.0


func show_beat(beat: float) -> void:
	# Few levels, so that it is not redrawn on every frame.
	var strength := snappedf(1.0 - (1.0 - REST) * fposmod(beat, 1.0), 0.1)
	if strength != _strength:
		_strength = strength
		queue_redraw()


func _draw() -> void:
	for light in lights:
		for ring in RINGS:
			_draw_disc(Vector2(light.x, light.y), light.z * (ring + 1.0) / RINGS)


## Made of rows, to have the pixels of the art.
func _draw_disc(center: Vector2, radius: float) -> void:
	for y in range(-floori(radius), floori(radius) + 1):
		var half := floorf(sqrt(radius * radius - y * y))
		var row := Rect2(center.x - half, center.y + y, 2.0 * half + 1.0, 1.0)
		draw_rect(row, Color(color, SHINE * _strength))
