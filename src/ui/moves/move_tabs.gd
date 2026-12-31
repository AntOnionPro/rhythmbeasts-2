class_name MoveTabs
extends Control
## Faces of the characters. The one whose moves are shown is lit.

signal picked(index: int)

const FACE := 36.0
const REST_SCALE := 2.0
const SELECTED_SCALE := 3.0
const SPACING := 128.0
const BORDER := 4.0
const EDGE_COLOR := Color("0a0610")
const SELECTED_EDGE := Color("ffd25a")
const REST_TINT := Color(0.5, 0.46, 0.6)

var characters: Array[CharacterData] = []
var index := 0:
	set(value):
		index = value
		queue_redraw()


func _ready() -> void:
	texture_filter = TEXTURE_FILTER_NEAREST


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if not click or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT:
		return
	for i in characters.size():
		if i != index and _get_face(i).has_point(click.position):
			picked.emit(i)


func _draw() -> void:
	for i in characters.size():
		var face := _get_face(i)
		draw_rect(face.grow(BORDER), SELECTED_EDGE if i == index else EDGE_COLOR)
		draw_texture_rect(
			characters[i].portrait, face, false, Color.WHITE if i == index else REST_TINT
		)


func _get_face(i: int) -> Rect2:
	var side := FACE * (SELECTED_SCALE if i == index else REST_SCALE)
	# They go from the right edge to the left.
	var middle := Vector2(size.x - (characters.size() - 1 - i) * SPACING - FACE * 1.5, size.y / 2.0)
	return Rect2((middle - Vector2.ONE * side / 2.0).round(), Vector2.ONE * side)
