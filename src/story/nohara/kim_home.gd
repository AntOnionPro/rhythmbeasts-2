class_name KimHome
extends Node2D
## The house of Kim at dawn. The scene that wakes him changes these values, and this draws them.

const ROOM := preload("res://assets/story/nohara/room.png")
const DOOR := preload("res://assets/story/nohara/door.png")
const KIM := preload("res://assets/story/nohara/home.png")
const FACE := preload("res://assets/story/nohara/face.png")
const VISITOR := preload("res://assets/story/nohara/portraits.png")
const SIZE := Vector2(480, 270)
const FRAME := Vector2(112, 96)
const FEET := Vector2(55, 86)
const FACE_FRAME := Vector2(260, 220)
const FACE_PLACE := Vector2(104, 34)
const FACE_COLUMNS := 6
## The first frames of the face are a loop: the bamboo goes up and down as he breathes.
const FACE_NAP := 0
const NAP_FRAMES := 4
const NAP_SPEED := 1.7
const FLOOR := 216.0
const BED := 164.0
const DOOR_PLACE := Vector2(350, 60)
const DOOR_WAY := 96.0
## The sun is behind the visitor, so the shadow is twice as big. It ends before the floor.
const SHADOW_PART := Rect2(32, 20, 48, 54)
const SHADOW_PLACE := Vector2(448, 62)
const SHADOW_COLOR := Color(0.1, 0.06, 0.2)
const NIGHT := Color(0.42, 0.45, 0.72)
const DAY := Color(1, 1, 1)
const SUN := Color(1.0, 0.86, 0.55)
const DARK := Color("120c1c")
const PAPER := Color("fff4dc")
const BARS := 26.0
## Frames of the sheet.
const NAP := 0
const STARTLE := 2
const PEEK := 3
const CHEW := 4
const HAPPY := 6
const RISE := 7
const STRETCH := 8
const STAND := 9
const WALK := 10
const WALK_FRAMES := 8
const STRIDE := 6.0

var pose := NAP
var kim_x := BED
## From closed to open.
var door := 0.0
## From the night to the day.
var light := 0.0
var has_visitor := false
var is_asleep := true
## From 0, the whole room, to 1, only the face.
var is_close := false
var face := 0
var zoom_time := 0.0

var _time := 0.0
var _knock := 0.0
var _knocks: Array[Vector3] = []


func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	_knock = maxf(_knock - delta * 6.0, 0.0)
	zoom_time += delta
	for i in _knocks.size():
		_knocks[i].z += delta
	queue_redraw()


func knock() -> void:
	_knock = 1.0
	var side := (_knocks.size() % 3) * 26.0
	_knocks.append(Vector3(322 + side, 74 - (_knocks.size() % 2) * 16.0, 0.0))


func set_close(is_near: bool, frame := 0) -> void:
	is_close = is_near
	face = frame
	zoom_time = 0.0


func get_walk_pose() -> int:
	return WALK + posmod(floori(kim_x / STRIDE), WALK_FRAMES)


func _draw() -> void:
	if is_close:
		_draw_close()
	else:
		_draw_room()


func _draw_room() -> void:
	var tint := NIGHT.lerp(DAY, light)
	draw_texture(ROOM, Vector2.ZERO, tint)
	var shake := roundf(sin(_time * 90.0) * 1.6 * _knock)
	if has_visitor:
		# Only the shadow can be seen through the paper.
		var place := SHADOW_PLACE - Vector2(roundf(_knock * 6.0), 0)
		draw_set_transform(place, 0.0, Vector2(-1, 1))
		draw_texture_rect_region(
			VISITOR, Rect2(Vector2.ZERO, SHADOW_PART.size * 2.0), SHADOW_PART, SHADOW_COLOR
		)
		draw_set_transform(Vector2.ZERO)
	var gap := roundf(DOOR_WAY * door)
	var shown := Vector2(DOOR.get_width() - gap, DOOR.get_height())
	# It goes into the wall.
	var part := Rect2(0, 0, shown.x, shown.y)
	draw_texture_rect_region(DOOR, Rect2(DOOR_PLACE + Vector2(gap + shake, 0), shown), part, tint)
	_draw_sun()
	var frame := pose
	if is_asleep:
		frame = NAP + (1 if fmod(_time, 2.6) > 1.3 else 0)
	var corner := Vector2(roundf(kim_x), FLOOR) - FEET
	draw_set_transform(Vector2(roundf(kim_x), FLOOR), 0.0, Vector2(1, 0.25))
	draw_circle(Vector2.ZERO, 22.0, Color(0.08, 0.06, 0.16, 0.35))
	draw_set_transform(Vector2.ZERO)
	var from := Rect2(Vector2(frame % 6, floorf(frame / 6.0)) * FRAME, FRAME)
	draw_texture_rect_region(KIM, Rect2(corner, FRAME), from, tint)
	if is_asleep:
		_draw_sleep()
	for one in _knocks:
		if one.z < 0.7:
			_write("TOC", Vector2(one.x, one.y - one.z * 10.0), PAPER)


func _draw_sleep() -> void:
	for i in 3:
		var part := fmod(_time / 2.6 + i / 3.0, 1.0)
		var place := Vector2(kim_x + 18 + part * 24.0 + sin(part * 9.0) * 3.0, 160 - part * 44.0)
		var shown := sin(part * PI)
		var text := "Z" if part > 0.45 else "z"
		if part > 0.45:
			MenuText.draw(self, text, place, 1.0, Color(PAPER, shown))
		else:
			AlbumText.draw(self, text, place, Color(PAPER, shown))


## It comes in through the window, and then through the door.
func _draw_sun() -> void:
	var glow := Color(SUN, 0.2 * light)
	var window: PackedVector2Array = [
		Vector2(150, 70), Vector2(206, 66), Vector2(290, 270), Vector2(178, 270)
	]
	draw_colored_polygon(window, glow)
	if door > 0.02:
		var right := 350.0 + DOOR_WAY * door
		var way: PackedVector2Array = [
			Vector2(350, 204), Vector2(right, 204), Vector2(right - 60, 270), Vector2(230, 270)
		]
		draw_colored_polygon(way, Color(SUN, 0.4 * door))
	for i in 16:
		var part := fmod(_time * 0.05 + i * 0.137, 1.0)
		var place := Vector2(
			168 + i * 6.0 + part * 40.0, 90 + fmod(i * 47.0, 150.0) + sin(_time + i) * 5.0
		)
		draw_rect(Rect2(place.round(), Vector2.ONE), Color(1, 0.95, 0.8, 0.7 * light))


func _draw_close() -> void:
	# The same room, too close to see it well.
	var tint := NIGHT.lerp(DAY, light) * Color(0.72, 0.68, 0.74)
	draw_texture_rect_region(ROOM, Rect2(Vector2.ZERO, SIZE), Rect2(96, 118, 120, 67.5), tint)
	var near := 1.0 - pow(1.0 - minf(zoom_time * 5.0, 1.0), 3.0)
	var shown := face
	if face == FACE_NAP:
		shown = floori(_time * NAP_SPEED) % NAP_FRAMES
	var place := FACE_PLACE + Vector2(0, roundf((1.0 - near) * 40.0))
	var from := Rect2(
		Vector2(shown % FACE_COLUMNS, floorf(shown / float(FACE_COLUMNS))) * FACE_FRAME, FACE_FRAME
	)
	# The body goes on under the picture.
	draw_set_transform(place + Vector2(118, 226), 0.0, Vector2(1.7, 0.7))
	draw_circle(Vector2.ZERO, 74.0, Color("2a2742") * NIGHT.lerp(DAY, light))
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect_region(
		FACE, Rect2(place, FACE_FRAME), from, NIGHT.lerp(DAY, 0.35 + light * 0.65)
	)
	draw_rect(Rect2(0, 0, SIZE.x, BARS), DARK)
	draw_rect(Rect2(0, SIZE.y - BARS, SIZE.x, BARS), DARK)


func _write(text: String, middle: Vector2, color: Color) -> void:
	for x in range(-1, 2):
		for y in range(-1, 3):
			MenuText.draw(self, text, middle + Vector2(x, y), 1.0, DARK)
	MenuText.draw(self, text, middle, 1.0, color)
