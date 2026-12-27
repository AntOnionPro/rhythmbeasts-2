class_name DrumHint
extends Node2D
## Faint waves at the sides of the drum when it can be played. Its units are pixels of the art.

const COLOR := Color("ffe0a0")
const ALPHA := 0.55
const RADIUS := 21.0
const GROWTH := 6.0
const ANGLE := 0.6

var _part := 0.0


func show_state(is_drum_ready: bool, beat: float) -> void:
	visible = is_drum_ready
	_part = fposmod(beat, 1.0)
	queue_redraw()


func _draw() -> void:
	var color := Color(COLOR, ALPHA * (1.0 - _part))
	var radius := RADIUS + roundf(_part * GROWTH)
	var reach := roundi(radius * sin(ANGLE))
	for y in range(-reach, reach + 1):
		var x := roundi(sqrt(radius * radius - y * y))
		draw_rect(Rect2(x, y, 1, 1), color)
		draw_rect(Rect2(-x - 1, y, 1, 1), color)
