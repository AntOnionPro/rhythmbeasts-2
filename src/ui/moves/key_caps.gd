class_name KeyCaps
extends RefCounted
## Draws the keys or the buttons of a move, each one as a key, and the words between them.

const SCALE := 2.0
const HEIGHT := 40.0
const MARGIN := 10.0
const GAP := 8.0
const EDGE := 4.0
const DARK := Color("0a0610")
const TOP := Color("57418a")
const LIGHT := Color("8f74cc")
const SHADE := Color("2c1c4c")
const WORD_COLOR := Color("b9a6d6")
const SHAPE_SIZE := 20.0
const SHAPE_WIDTH := 4.0
## The buttons of a PlayStation are known by their shape, and their names are too long.
const SHAPES: Dictionary[String, Color] = {
	"CRUZ": Color("8ab4ff"),
	"CÍRCULO": Color("ff8a8a"),
	"CUADRADO": Color("ff9ae0"),
	"TRIÁNGULO": Color("7af0c0"),
}


static func get_width(keys: String) -> float:
	var width := -GAP
	for word in keys.split(" ", false):
		width += _get_word_width(word) + GAP
	return maxf(width, 0.0)


## [param right] is the middle of the right edge.
static func draw(canvas: CanvasItem, keys: String, right: Vector2) -> void:
	var x := roundf(right.x - get_width(keys))
	for word in keys.split(" ", false):
		var width := _get_word_width(word)
		var middle := Vector2(x + width / 2.0, right.y)
		if StringName(word) in Controls.TITLES:
			_draw_key(canvas, Controls.get_text(word), middle, width)
		else:
			MenuText.draw(canvas, word, middle, SCALE, WORD_COLOR)
		x += width + GAP


static func _get_word_width(word: String) -> float:
	if StringName(word) not in Controls.TITLES:
		return MenuText.get_width(word, SCALE)
	var text := Controls.get_text(word)
	var width := SHAPE_SIZE if text in SHAPES else MenuText.get_width(text, SCALE)
	return maxf(width + MARGIN * 2.0, HEIGHT)


static func _draw_key(canvas: CanvasItem, text: String, middle: Vector2, width: float) -> void:
	var key := Rect2(middle - Vector2(width, HEIGHT) / 2.0, Vector2(width, HEIGHT))
	canvas.draw_rect(key, DARK)
	canvas.draw_rect(key.grow(-EDGE / 2.0), SHADE)
	var top := key.grow(-EDGE / 2.0)
	top.size.y -= EDGE
	canvas.draw_rect(top, LIGHT)
	canvas.draw_rect(top.grow_individual(-2.0, -2.0, -2.0, 0.0), TOP)
	var center := middle - Vector2(0, EDGE / 2.0)
	if text in SHAPES:
		_draw_shape(canvas, text, center)
	else:
		MenuText.draw(canvas, text, center, SCALE)


static func _draw_shape(canvas: CanvasItem, text: String, center: Vector2) -> void:
	var half := SHAPE_SIZE / 2.0
	var color := SHAPES[text]
	match text:
		"CRUZ":
			for side: int in [-1, 1]:
				var corner := Vector2(half, half * side)
				canvas.draw_line(center - corner, center + corner, color, SHAPE_WIDTH)
		"CÍRCULO":
			canvas.draw_arc(center, half, 0.0, TAU, 24, color, SHAPE_WIDTH)
		"CUADRADO":
			var corner := center - Vector2(half, half)
			canvas.draw_rect(Rect2(corner, Vector2.ONE * SHAPE_SIZE), color, false, SHAPE_WIDTH)
		"TRIÁNGULO":
			var points: PackedVector2Array = []
			for i in 4:
				points.append(center + Vector2(0, -half * 1.1).rotated(TAU * i / 3.0))
			canvas.draw_polyline(points, color, SHAPE_WIDTH)
