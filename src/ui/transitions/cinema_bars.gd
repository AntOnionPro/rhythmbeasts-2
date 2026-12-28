class_name CinemaBars
extends Control
## Dark bars over and under a scene that cannot be played yet.

const HEIGHT := 120.0
const COLOR := Color("0c0916")
const EDGE_COLOR := Color("a8652c")
const EDGE_HEIGHT := 3.0

## From 0, out of the screen, to 1.
@export_range(0.0, 1.0) var amount := 0.0:
	set(value):
		amount = value
		queue_redraw()


func _draw() -> void:
	var height := roundf(HEIGHT * amount / EDGE_HEIGHT) * EDGE_HEIGHT
	if not height:
		return
	draw_rect(Rect2(0, 0, size.x, height), COLOR)
	draw_rect(Rect2(0, height, size.x, EDGE_HEIGHT), EDGE_COLOR)
	draw_rect(Rect2(0, size.y - height, size.x, height), COLOR)
	draw_rect(Rect2(0, size.y - height - EDGE_HEIGHT, size.x, EDGE_HEIGHT), EDGE_COLOR)
