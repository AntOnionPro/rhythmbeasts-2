class_name AlbumHints
extends Control
## Keys or buttons of the album, each one as a key, centered.

const TOP := 341.0
const KEY_HEIGHT := 13.0
const KEY_MARGIN := 4.0
const GAP := 14.0
const DARK := Color("0a0610")
const LIGHT := Color("d8c8b8")
const EDGE := Color("8c7a78")
const TEXT_COLOR := Color("e8d8c8")

## A dark edge around what they do, to read it over anything.
@export var has_edge := false

var _hints: Array[PackedStringArray] = []


## Each one has its keys and what they do.
func show_hints(hints: Array[PackedStringArray]) -> void:
	_hints = hints
	queue_redraw()


func _draw() -> void:
	var width := -GAP
	for hint in _hints:
		width += _get_width(hint) + GAP
	var x := roundf((size.x - width) / 2.0)
	for hint in _hints:
		var key := Rect2(x, TOP, AlbumText.get_width(hint[0]) + KEY_MARGIN * 2.0, KEY_HEIGHT)
		draw_rect(key, DARK)
		draw_rect(key.grow(-1.0), LIGHT)
		draw_rect(
			Rect2(key.position + Vector2(1, KEY_HEIGHT - 3.0), Vector2(key.size.x - 2.0, 2)), EDGE
		)
		AlbumText.draw(self, hint[0], key.position + Vector2(KEY_MARGIN, 2))
		var text_corner := Vector2(key.end.x + KEY_MARGIN, TOP + 3.0)
		if has_edge:
			for side in 9:
				var edge := Vector2(side % 3 - 1, floorf(side / 3.0) - 1.0)
				AlbumText.draw(self, hint[1], text_corner + edge, DARK)
		AlbumText.draw(self, hint[1], text_corner, TEXT_COLOR)
		x += _get_width(hint) + GAP


func _get_width(hint: PackedStringArray) -> float:
	return AlbumText.get_width(hint[0]) + KEY_MARGIN * 3.0 + AlbumText.get_width(hint[1])
