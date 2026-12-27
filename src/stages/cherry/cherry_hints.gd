class_name CherryHints
extends Node2D
## Faint signs over the objects of the stage: arrows where a jump is higher, and waves at the
## sides of the drum when it can be played. Its units are pixels of the art.

const ARROW_COLOR := Color("f4ffc8")
const ARROW_ALPHA := 0.6
const ARROW_HALF_WIDTH := 4
## Pixels that the arrow goes up in each cycle, and the beats that it takes.
const ARROW_RISE := 5.0
const ARROW_BEATS := 2.0
const WAVE_COLOR := Color("ffe0a0")
const WAVE_ALPHA := 0.55
const WAVE_RADIUS := 21.0
const WAVE_GROWTH := 6.0
const WAVE_ANGLE := 0.6

## Bottom of each arrow.
@export var arrows: Array[Vector2i] = []
@export var drum := Vector2i.ZERO

var _beat := 0.0
var _is_drum_ready := false


func show_state(is_drum_ready: bool, beat: float) -> void:
	_is_drum_ready = is_drum_ready
	_beat = beat
	queue_redraw()


func _draw() -> void:
	var cycle := fposmod(_beat, ARROW_BEATS) / ARROW_BEATS
	for arrow in arrows:
		_draw_arrow(arrow - Vector2i(0, roundi(cycle * ARROW_RISE)), sin(cycle * PI))
	if _is_drum_ready:
		_draw_waves(fposmod(_beat, 1.0))


func _draw_arrow(at: Vector2i, strength: float) -> void:
	var color := Color(ARROW_COLOR, ARROW_ALPHA * strength)
	for x in range(-ARROW_HALF_WIDTH, ARROW_HALF_WIDTH + 1):
		draw_rect(Rect2(at.x + x, at.y - ARROW_HALF_WIDTH + absi(x), 1, 2), color)


func _draw_waves(part: float) -> void:
	var color := Color(WAVE_COLOR, WAVE_ALPHA * (1.0 - part))
	var radius := WAVE_RADIUS + roundf(part * WAVE_GROWTH)
	var reach := roundi(radius * sin(WAVE_ANGLE))
	for y in range(-reach, reach + 1):
		var x := roundi(sqrt(radius * radius - y * y))
		draw_rect(Rect2(drum.x + x, drum.y + y, 1, 1), color)
		draw_rect(Rect2(drum.x - x - 1, drum.y + y, 1, 1), color)
