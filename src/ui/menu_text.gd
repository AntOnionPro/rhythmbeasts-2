class_name MenuText
extends RefCounted
## Writes with the font of the menu from the code that draws. Its pixels stay whole.

const FONT := preload("res://assets/fonts/menu/menu_font.fnt")
const FONT_SIZE := 14
## Height of the letters.
const HEIGHT := 14.0


static func get_width(text: String, scale: float) -> float:
	return FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x * scale


## [param middle] is the middle of the text.
static func draw(
	canvas: CanvasItem, text: String, middle: Vector2, scale: float, color := Color.WHITE
) -> void:
	var corner := middle - Vector2(get_width(text, scale), HEIGHT * scale) / 2.0
	canvas.draw_set_transform(corner.round(), 0.0, Vector2.ONE * scale)
	canvas.draw_string(
		FONT, Vector2(0, HEIGHT), text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, color
	)
	canvas.draw_set_transform(Vector2.ZERO)
