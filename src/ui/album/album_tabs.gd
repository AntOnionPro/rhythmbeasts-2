class_name AlbumTabs
extends Control
## Tabs of the album. The open one stands out.

signal chosen(index: int)

const STEP := 77.3
const TAB := Vector2(75, 19)
const OPEN_TAB := Vector2(75, 28)
## Height that the open one stands out.
const RISE := 7.0
const ICON := Vector2(7, 7)
const ICON_ROOM := 10.0
const TEXT_TOP := 6.0
const COLOR := Color("ecd6c0")
const OPEN_COLOR := Color("fffaf0")

@export var tabs: Texture2D
@export var icons: Texture2D
@export var news: Texture2D

var sections: Array[AlbumSection] = []
var current := 0:
	set(value):
		current = value
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if not click or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT:
		return
	for i in sections.size():
		if get_tab_rect(i).has_point(click.position):
			accept_event()
			chosen.emit(i)


func get_tab_rect(index: int) -> Rect2:
	var corner := Vector2(floorf(index * STEP), 0.0 if index == current else RISE)
	return Rect2(corner, OPEN_TAB if index == current else TAB)


func _draw() -> void:
	for i in sections.size():
		var rect := get_tab_rect(i)
		var is_open := i == current
		draw_texture_rect_region(
			tabs, rect, Rect2(Vector2(i * TAB.x, 28 * int(is_open)), rect.size)
		)
		var text := sections[i].title.capitalize()
		var width := ICON_ROOM + AlbumText.get_width(text)
		var at := (
			(rect.position + Vector2((TAB.x - width) / 2.0, TEXT_TOP + int(is_open) * 2)).round()
		)
		var color := OPEN_COLOR if is_open else COLOR
		draw_texture_rect_region(icons, Rect2(at, ICON), Rect2(Vector2(i * ICON.x, 0), ICON), color)
		AlbumText.draw(self, text, at + Vector2(ICON_ROOM, 0), color)
		if sections[i].has_new() and not is_open:
			draw_texture(news, rect.position + Vector2(TAB.x - 8.0, -3.0))
