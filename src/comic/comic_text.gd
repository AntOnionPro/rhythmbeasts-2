class_name ComicText
extends RefCounted
## Writes with the comic letters from the code that draws.

## Pixels of the screen in each one of the art.
const PIXEL := 3.0
const INK := Color("160c22")
const CREAM := Color("fff3d0")
## The lines of a phrase that start with it are the big ones.
const BIG_MARK := "*"


static func get_width(text: String, look: ComicLook) -> float:
	var width := 0
	for letter in text:
		width += look.font.get_advance(letter)
	return width * PIXEL


## [param middle] is the middle of the text.
static func draw(canvas: CanvasItem, text: String, middle: Vector2, look: ComicLook) -> void:
	var part := ComicFont.Part
	if look.has_rim:
		_draw_part(canvas, text, middle, look, part.RIM, CREAM)
	if look.has_outline:
		_draw_part(canvas, text, middle, look, part.OUTLINE, INK)
		_draw_part(canvas, text, middle, look, part.SIDE, look.side_color)
	if look.is_fire:
		_draw_part(canvas, text, middle, look, part.FIRE, Color.WHITE)
	else:
		_draw_part(canvas, text, middle, look, part.FILL, look.color)


## Writes several lines around [param middle].
static func draw_phrase(
	canvas: CanvasItem, phrase: String, middle: Vector2, big: ComicLook, small: ComicLook
) -> void:
	var lines := phrase.split("\n")
	var y := middle.y - get_phrase_height(phrase, big, small) / 2.0
	for line in lines:
		var look := big if line.begins_with(BIG_MARK) else small
		var height := look.font.height * PIXEL * look.line_height
		draw(canvas, line.trim_prefix(BIG_MARK), Vector2(middle.x, y + height / 2.0), look)
		y += height


static func get_phrase_height(phrase: String, big: ComicLook, small: ComicLook) -> float:
	var height := 0.0
	for line in phrase.split("\n"):
		var look := big if line.begins_with(BIG_MARK) else small
		height += look.font.height * PIXEL * look.line_height
	return height


static func _draw_part(
	canvas: CanvasItem,
	text: String,
	middle: Vector2,
	look: ComicLook,
	part: ComicFont.Part,
	color: Color
) -> void:
	var font := look.font
	var size := Vector2(get_width(text, look), font.height * PIXEL)
	var start := ((middle - size / 2.0) / PIXEL).round()
	var climbed := look.rise * (text.length() - 1) / 2.0
	for letter in text:
		var region := font.get_region(letter, part)
		if region.has_area():
			var corner := start + Vector2(-font.origin.x, roundf(climbed) - font.origin.y)
			var place := Rect2(corner * PIXEL, region.size * PIXEL)
			canvas.draw_texture_rect_region(font.texture, place, region, color)
		start.x += font.get_advance(letter)
		climbed -= look.rise
