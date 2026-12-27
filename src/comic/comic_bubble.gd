class_name ComicBubble
extends Control
## What a fighter says before the fight.

const SIZE := Vector2(290, 166) * ComicText.PIXEL
## Middle of the text and end of the tail, for the first player.
const TEXT_MIDDLE := Vector2(143, 71) * ComicText.PIXEL
const TAIL := Vector2(203, 154) * ComicText.PIXEL
const POP_TIME := 0.2

@export var texture: Texture2D
@export var big_look: ComicLook
@export var small_look: ComicLook
@export_range(0, 1) var player := 0

var _phrase := ""
var _tween: Tween


func _ready() -> void:
	size = SIZE
	hide()


## [param mouth] is the place of the screen to which it points.
func open(phrase: String, mouth: Vector2) -> void:
	_phrase = phrase
	var tail := TAIL
	if player:
		tail.x = TEXT_MIDDLE.x * 2.0 - TAIL.x
	pivot_offset = tail
	position = (mouth - tail).clamp(Vector2.ZERO, get_parent_area_size() - SIZE).round()
	show()
	queue_redraw()
	_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "scale", Vector2.ONE, POP_TIME).from(Vector2.ONE * 0.2)


func close() -> void:
	if _tween:
		_tween.kill()
	hide()


func _draw() -> void:
	var frame := Vector2(texture.get_width() / 2.0, texture.get_height())
	var region := Rect2(Vector2(frame.x * player, 0), frame)
	draw_texture_rect_region(texture, Rect2(Vector2.ZERO, SIZE), region)
	ComicText.draw_phrase(self, _phrase, TEXT_MIDDLE, big_look, small_look)
