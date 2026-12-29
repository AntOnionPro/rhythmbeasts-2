class_name AlbumText
extends RefCounted
## Writes with the small letters of the album.

const FONT := preload("res://assets/fonts/album/album_font.fnt")
const FONT_SIZE := 8
## From the top of the capital letters to the line where they stand.
const ASCENT := 7
const LINE_HEIGHT := 11
const INK := Color("3a2230")
const SOFT := Color("80604f")
const RED := Color("a03038")


static func get_width(text: String) -> float:
	return FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x


## [param corner] is the top left one of the capital letters.
static func draw(canvas: CanvasItem, text: String, corner: Vector2, color := INK) -> void:
	var start := corner.round() + Vector2(0, ASCENT)
	canvas.draw_string(FONT, start, text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, color)


static func draw_centered(canvas: CanvasItem, text: String, top: Vector2, color := INK) -> void:
	draw(canvas, text, top - Vector2(get_width(text) / 2.0, 0), color)


static func wrap(text: String, width: float) -> Array[String]:
	var lines: Array[String] = [""]
	for word in text.split(" ", false):
		var longer := (lines[-1] + " " + word).strip_edges()
		if get_width(longer) > width and lines[-1]:
			lines.append(word)
		else:
			lines[-1] = longer
	return lines
