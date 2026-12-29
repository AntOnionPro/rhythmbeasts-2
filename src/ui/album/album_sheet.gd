class_name AlbumSheet
extends Control
## Right page of the album: the photo of a stamp and what is known about it.

const PHOTO_CORNER := Vector2(353, 52)
const PICTURE_CORNER := Vector2(362, 61)
const TAPE_CORNER := Vector2(340, 44)
const STAMP_CORNER := Vector2(549, 283)
const MIDDLE := 457.0
const TEXT_TOP := 208.0
const TEXT_WIDTH := 224.0
const FACTS_X := 352.0
const VALUES_X := 414.0
const FACTS_GAP := 6.0
const FACT_HEIGHT := 12.0
const HINT_TITLE := "PISTA"
const NOTHING_TEXT := "Todavía no se sabe nada de esta estampa."
## The outlines are brown, and this turns them purple.
const SHADOW := Color(0.36, 0.33, 1.02)

@export var frame: Texture2D
@export var tape: Texture2D
@export var paw_stamp: Texture2D
@export var question: Texture2D

## Null for the ones that do not exist yet.
var stamp: StampData:
	set(value):
		stamp = value
		queue_redraw()


func is_unlocked() -> bool:
	return stamp != null and Progress.is_unlocked(stamp.id)


func _draw() -> void:
	draw_texture(frame, PHOTO_CORNER)
	if is_unlocked():
		draw_texture(stamp.photo, PICTURE_CORNER)
		draw_texture(paw_stamp, STAMP_CORNER)
		_draw_facts(_draw_text(stamp.description, TEXT_TOP) + FACTS_GAP)
	else:
		var middle := PICTURE_CORNER + Vector2(95, 54)
		if stamp and stamp.shape:
			draw_texture(stamp.shape, (middle - stamp.shape.get_size() / 2.0).round(), SHADOW)
		draw_texture(question, (middle - question.get_size() / 2.0).round())
		var top := TEXT_TOP
		if stamp and stamp.hint:
			AlbumText.draw_centered(self, HINT_TITLE, Vector2(MIDDLE, top), AlbumText.RED)
			top += AlbumText.LINE_HEIGHT + 2
		_draw_text(stamp.hint if stamp else NOTHING_TEXT, top)
	draw_texture(tape, TAPE_CORNER)


## Returns where it ends.
func _draw_text(text: String, top: float) -> float:
	for line in AlbumText.wrap(text, TEXT_WIDTH):
		AlbumText.draw_centered(self, line, Vector2(MIDDLE, top))
		top += AlbumText.LINE_HEIGHT
	return top


func _draw_facts(top: float) -> void:
	for fact in stamp.facts:
		AlbumText.draw(self, fact, Vector2(FACTS_X, top), AlbumText.RED)
		var x := FACTS_X + AlbumText.get_width(fact) + 4.0
		while x < VALUES_X - 4.0:
			draw_rect(Rect2(roundf(x), top + 6.0, 1, 1), AlbumText.SOFT)
			x += 3.0
		AlbumText.draw(self, stamp.facts[fact], Vector2(VALUES_X, top))
		top += FACT_HEIGHT
