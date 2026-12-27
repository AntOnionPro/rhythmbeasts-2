class_name HintArrows
extends Node2D
## Faint arrows over objects of a stage that can be used. Its units are pixels of the art.

const COLOR := Color("f4ffc8")
const EDGE_COLOR := Color("2c1830")
const ALPHA := 0.7
const HALF_WIDTH := 4
## Pixels that the arrows move in each cycle, and the beats that it takes.
const TRAVEL := 5.0
const CYCLE_BEATS := 2.0

## Where the point of each arrow starts.
@export var arrows: Array[Vector2i] = []
@export var points_down := false

var _beat := 0.0
var _hidden: Array[int] = []


## Hides the arrows of the objects that cannot be used now.
func show_beat(beat: float, hidden: Array[int] = []) -> void:
	_beat = beat
	_hidden = hidden
	queue_redraw()


func _draw() -> void:
	var cycle := fposmod(_beat, CYCLE_BEATS) / CYCLE_BEATS
	var alpha := ALPHA * sin(cycle * PI)
	var direction := 1 if points_down else -1
	for i in arrows.size():
		if i in _hidden:
			continue
		var tip := arrows[i] + Vector2i(0, direction * roundi(cycle * TRAVEL))
		for x in range(-HALF_WIDTH, HALF_WIDTH + 1):
			var y := tip.y - direction * absi(x)
			draw_rect(Rect2(tip.x + x, y - 1, 1, 1), Color(EDGE_COLOR, alpha))
			draw_rect(Rect2(tip.x + x, y, 1, 2), Color(COLOR, alpha))
			draw_rect(Rect2(tip.x + x, y + 2, 1, 1), Color(EDGE_COLOR, alpha))
