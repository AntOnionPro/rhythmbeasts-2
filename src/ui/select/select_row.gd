class_name SelectRow
extends Control
## Row of pictures to choose one of them. The cursor is moved by its owner or by the mouse.

signal hovered(index: int)
signal chosen(index: int)

const BORDER := 6.0
const LOCKED_TINT := Color(0.5, 0.5, 0.56)
const REST_TINT := Color(0.78, 0.78, 0.82)
const EDGE_COLOR := Color("a8652c")
const DARK := Color("0c0916")

## All the pictures, one after the other.
@export var atlas: Texture2D
## Size of each picture inside the texture.
@export var picture_size := Vector2(52, 52)
@export var picture_scale := 3.0
@export var gap := 18.0

var is_available: Array[bool] = []
## Cursors by name, with the picture where each one is.
var cursors: Dictionary[String, int] = {}
var colors: Dictionary[String, Color] = {}
var beat := 0.0

## The pictures with the style of each one. It has its own filter, to not change the texts.
var _styled := CanvasTexture.new()


func _ready() -> void:
	_styled.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_styled.diffuse_texture = ArtStyle.find_mixed(atlas)


func _process(_delta: float) -> void:
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouse:
		return
	var index := _find_picture((event as InputEventMouse).position)
	if index < 0:
		return
	if event is InputEventMouseMotion:
		hovered.emit(index)
	elif event.is_action_pressed(&"select_click"):
		accept_event()
		chosen.emit(index)


func get_picture_rect(index: int) -> Rect2:
	var picture := picture_size * picture_scale
	var width := is_available.size() * (picture.x + gap) - gap
	return Rect2(Vector2((size.x - width) / 2.0 + index * (picture.x + gap), 0.0), picture)


func _find_picture(at: Vector2) -> int:
	for i in is_available.size():
		if get_picture_rect(i).has_point(at):
			return i
	return -1


func _draw() -> void:
	for i in is_available.size():
		var rect := get_picture_rect(i)
		draw_rect(rect.grow(BORDER + 3.0), DARK)
		draw_rect(rect.grow(BORDER), EDGE_COLOR)
		var tint := REST_TINT if is_available[i] else LOCKED_TINT
		if i in cursors.values():
			tint = Color.WHITE if is_available[i] else REST_TINT
		var region := Rect2(Vector2(i * picture_size.x, 0.0), picture_size)
		if _styled.diffuse_texture:
			region = Rect2(region.position * ArtStyle.DETAIL, region.size * ArtStyle.DETAIL)
			draw_texture_rect_region(_styled, rect, region, tint)
		else:
			draw_texture_rect_region(atlas, rect, region, tint)
		if not is_available[i]:
			_draw_lock(rect.end - Vector2(33, 36))
	for cursor in cursors:
		_draw_cursor(cursor)
	# Over every cursor.
	for cursor in cursors:
		if cursor:
			_draw_tag(cursor)


## It grows a little on each beat.
func _draw_cursor(cursor: String) -> void:
	var pulse := roundf(6.0 * pow(1.0 - fposmod(beat, 1.0), 2.0))
	var rect := get_picture_rect(cursors[cursor]).grow(BORDER + pulse)
	draw_rect(rect, colors[cursor], false, 9.0)
	draw_rect(rect.grow(6.0), DARK, false, 3.0)


## Name of the cursor.
func _draw_tag(cursor: String) -> void:
	var rect := get_picture_rect(cursors[cursor]).grow(BORDER)
	# With both cursors on the same picture, each name goes to one side.
	var width := 72.0
	var is_right: bool = cursor == cursors.keys().back() and cursors.size() > 1
	var tag := Rect2(rect.end.x - width if is_right else rect.position.x, rect.end.y - 6, width, 36)
	draw_rect(tag.grow(3.0), DARK)
	draw_rect(tag, colors[cursor])
	MenuText.draw(self, cursor, tag.get_center(), 2.0)


func _draw_lock(at: Vector2) -> void:
	draw_rect(Rect2(at + Vector2(6, 0), Vector2(15, 15)), DARK, false, 6.0)
	draw_rect(Rect2(at + Vector2(0, 12), Vector2(27, 21)), DARK)
	draw_rect(Rect2(at + Vector2(6, 0), Vector2(15, 15)), Color("f7cc62"), false, 3.0)
	draw_rect(Rect2(at + Vector2(3, 15), Vector2(21, 15)), Color("f7cc62"))
	draw_rect(Rect2(at + Vector2(12, 18), Vector2(3, 9)), DARK)
