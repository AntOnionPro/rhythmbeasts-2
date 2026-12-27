class_name Paw
extends RefCounted
## Paw print of the interface, made of squares.

const SHAPE: Array[String] = ["#.#.#", "#.#.#", ".....", ".###.", "#####", "#####"]
const SIZE := Vector2(5, 6)


## [param pixel] is the size of each square.
static func draw(canvas: CanvasItem, corner: Vector2, pixel: float, color: Color) -> void:
	for y in SHAPE.size():
		for x in SHAPE[y].length():
			if SHAPE[y][x] == "#":
				var at := corner + Vector2(x, y) * pixel
				canvas.draw_rect(Rect2(at, Vector2.ONE * pixel), color)
