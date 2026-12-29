class_name AlbumGrid
extends Control
## Left page of the album: the stamps of a section, by pages.

signal hovered(index: int)
signal chosen(index: int)
signal page_turned(direction: int)

const UNKNOWN := "? ? ?"
const COLUMNS: Dictionary[AlbumSection.Layout, int] = {
	AlbumSection.Layout.SMALL: 4,
	AlbumSection.Layout.WIDE: 3,
	AlbumSection.Layout.BIG: 2,
}
const ROWS: Dictionary[AlbumSection.Layout, int] = {
	AlbumSection.Layout.SMALL: 3,
	AlbumSection.Layout.WIDE: 4,
	AlbumSection.Layout.BIG: 2,
}
## Place of the first one and how far the next ones are.
const PLACES: Dictionary[AlbumSection.Layout, Rect2] = {
	AlbumSection.Layout.SMALL: Rect2(57, 77, 62, 80),
	AlbumSection.Layout.WIDE: Rect2(59, 77, 82, 60),
	AlbumSection.Layout.BIG: Rect2(66, 80, 120, 121),
}
const NAME_GAP := 6.0
## The cursor is around the stamp.
const CURSOR_ROOM := 5.0
const COUNTER_CORNER := Vector2(260, 51)
const COUNTER_COLOR := Color("f8d873")
const DOTS_MIDDLE := Vector2(180, 314)
const DOTS_STEP := 12.0
const ARROW_ROOM := 14.0

@export var slots: Dictionary[AlbumSection.Layout, Texture2D] = {}
@export var cursors: Dictionary[AlbumSection.Layout, Texture2D] = {}
@export var question: Texture2D
@export var big_question: Texture2D
@export var new_badge: Texture2D
@export var counter: Texture2D
@export var dot: Texture2D
@export var open_dot: Texture2D

var section: AlbumSection
## Stamp under the cursor, counted from the first one of the section.
var index := 0


func _gui_input(event: InputEvent) -> void:
	var mouse := event as InputEventMouse
	if not mouse or not section:
		return
	var click := event as InputEventMouseButton
	var is_click := click and click.pressed and click.button_index == MOUSE_BUTTON_LEFT
	var first := get_page() * get_page_size()
	for i in range(first, mini(first + get_page_size(), section.slots)):
		if get_slot_rect(i).has_point(mouse.position):
			if is_click:
				chosen.emit(i)
			elif event is InputEventMouseMotion:
				hovered.emit(i)
			return
	if is_click and get_page_count() > 1:
		for direction: int in [-1, 1]:
			if _get_arrow_rect(direction).has_point(mouse.position):
				page_turned.emit(direction)


func show_section(new_section: AlbumSection, new_index: int) -> void:
	section = new_section
	index = new_index
	queue_redraw()


func get_page_size() -> int:
	return COLUMNS[section.layout] * ROWS[section.layout]


func get_page() -> int:
	@warning_ignore("integer_division")
	return index / get_page_size()


func get_page_count() -> int:
	return ceili(float(section.slots) / get_page_size())


## Returns the stamp that is reached from the cursor. The sides turn the page.
func get_next(step: Vector2i) -> int:
	var columns := COLUMNS[section.layout]
	var rows := ROWS[section.layout]
	var place := index % get_page_size()
	@warning_ignore("integer_division")
	var cell := Vector2i(place % columns, place / columns) + step
	var page := get_page()
	if cell.x < 0 or cell.x >= columns:
		page = posmod(page + step.x, get_page_count())
	cell = Vector2i(posmod(cell.x, columns), posmod(cell.y, rows))
	return mini(page * get_page_size() + cell.y * columns + cell.x, section.slots - 1)


## Returns the first stamp of the page that is next to this one.
func get_next_page(direction: int) -> int:
	return posmod(get_page() + direction, get_page_count()) * get_page_size()


func get_slot_rect(slot: int) -> Rect2:
	var place := slot % get_page_size()
	var columns := COLUMNS[section.layout]
	var places := PLACES[section.layout]
	@warning_ignore("integer_division")
	var cell := Vector2(place % columns, place / columns)
	return Rect2(places.position + cell * places.size, slots[section.layout].get_size())


func _draw() -> void:
	if not section:
		return
	var first := get_page() * get_page_size()
	for i in range(first, mini(first + get_page_size(), section.slots)):
		_draw_slot(section.get_stamp(i), get_slot_rect(i))
	var room := Vector2.ONE * CURSOR_ROOM
	draw_texture(cursors[section.layout], get_slot_rect(index).position - room)
	for i in range(first, mini(first + get_page_size(), section.stamps.size())):
		if Progress.is_new(section.stamps[i].id):
			var corner := Vector2(get_slot_rect(i).end.x + 3.0, get_slot_rect(i).position.y - 6.0)
			draw_texture(new_badge, corner - Vector2(new_badge.get_width(), 0))
	if section.stamps:
		draw_texture(counter, COUNTER_CORNER)
		var text := "%d/%d" % [section.count_unlocked(), section.stamps.size()]
		var middle := COUNTER_CORNER + Vector2(counter.get_width() / 2.0, 3)
		AlbumText.draw_centered(self, text, middle, COUNTER_COLOR)
	if get_page_count() > 1:
		_draw_pages()


func _draw_slot(stamp: StampData, rect: Rect2) -> void:
	var is_unlocked := stamp and Progress.is_unlocked(stamp.id)
	var middle := rect.get_center()
	if is_unlocked:
		draw_texture(stamp.picture, rect.position)
	else:
		draw_texture(slots[section.layout], rect.position)
		if stamp and stamp.shape:
			draw_texture(stamp.shape, (middle - stamp.shape.get_size() / 2.0).round())
		var mark := big_question if section.layout == AlbumSection.Layout.BIG else question
		draw_texture(mark, (middle - mark.get_size() / 2.0).round())
	var below := Vector2(middle.x, rect.end.y + NAME_GAP)
	var text := stamp.short_title if is_unlocked else UNKNOWN
	AlbumText.draw_centered(self, text, below, AlbumText.INK if is_unlocked else AlbumText.SOFT)


func _draw_pages() -> void:
	var left := DOTS_MIDDLE.x - get_page_count() * DOTS_STEP / 2.0
	for i in get_page_count():
		draw_texture(
			open_dot if i == get_page() else dot, Vector2(left + i * DOTS_STEP, DOTS_MIDDLE.y)
		)
	for direction: int in [-1, 1]:
		var middle := _get_arrow_rect(direction).get_center()
		var text := "<" if direction < 0 else ">"
		AlbumText.draw_centered(self, text, Vector2(middle.x, DOTS_MIDDLE.y), AlbumText.INK)


func _get_arrow_rect(direction: int) -> Rect2:
	var distance := get_page_count() * DOTS_STEP / 2.0 + ARROW_ROOM / 2.0
	var middle := DOTS_MIDDLE + Vector2(direction * distance, 4)
	return Rect2(middle - Vector2.ONE * ARROW_ROOM / 2.0, Vector2.ONE * ARROW_ROOM)
