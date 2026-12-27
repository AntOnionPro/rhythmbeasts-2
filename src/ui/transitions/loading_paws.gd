class_name LoadingPaws
extends Control
## Paw prints that appear one by one, with the beat, while something is loaded.

const COUNT := 4
const PIXEL := 5.0
const GAP := 45.0
const SHAPE: Array[String] = ["#.#.#", "#.#.#", ".....", ".###.", "#####", "#####"]
const COLOR := Color("f7cc62")
const REST_ALPHA := 0.18

var beat := 0.0:
	set(value):
		if floori(value) != floori(beat):
			queue_redraw()
		beat = value


func _draw() -> void:
	var shown := posmod(floori(beat), COUNT)
	for i in COUNT:
		var color := Color(COLOR, 1.0 if i <= shown else REST_ALPHA)
		# One foot is a bit over the other one.
		var origin := Vector2(i * GAP, PIXEL * (i % 2))
		for y in SHAPE.size():
			for x in SHAPE[y].length():
				if SHAPE[y][x] == "#":
					var at := origin + Vector2(x, y) * PIXEL
					draw_rect(Rect2(at, Vector2.ONE * PIXEL), color)
