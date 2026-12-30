class_name ChapterTitle
extends Node2D
## The name of the chapter, over the first pictures, and what covers the screen between two
## pictures.

const NUMBER := "CAPÍTULO 1"
const NAME := "LUCES AL OTRO LADO DEL RÍO"
const DARK := Color("120c1c")
const GOLD := Color("ffd25a")
const PAPER := Color("fff4dc")
const MIDDLE := Vector2(240, 118)
const SIZE := Vector2(480, 270)

## From nothing to everything black.
var cover := 1.0
var shown := 0.0
## Light that comes from the other side of the river.
var flash := 0.0


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if flash > 0.0:
		for i in 9:
			var size := Vector2(300.0 - i * 30.0, 64.0 - i * 6.0)
			var corner := Vector2(312.0 - size.x / 2.0, SIZE.y - size.y)
			draw_rect(Rect2(corner, size), Color(1.0, 0.93, 0.66, flash * 0.1))
	if cover > 0.0:
		draw_rect(Rect2(Vector2.ZERO, SIZE), Color(DARK, cover))
	if shown <= 0.0:
		return
	var width := MenuText.get_width(NAME, 1.0) / 2.0 * shown
	draw_rect(Rect2(MIDDLE.x - width, MIDDLE.y + 1, width * 2.0, 1), Color(GOLD, shown))
	_write(NUMBER, MIDDLE - Vector2(0, 14), GOLD)
	_write(NAME, MIDDLE + Vector2(0, 16), PAPER)


func _write(text: String, middle: Vector2, color: Color) -> void:
	for x in range(-1, 2):
		for y in range(-1, 3):
			MenuText.draw(self, text, middle + Vector2(x, y), 1.0, Color(DARK, shown * shown))
	MenuText.draw(self, text, middle, 1.0, Color(color, shown))
