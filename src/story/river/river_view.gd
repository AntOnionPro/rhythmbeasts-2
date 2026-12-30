class_name RiverView
extends Node2D
## The river at night, from the side. The scene moves the raft and tells each one what to do.

const SKY := preload("res://assets/story/river/sky.png")
const WATER := preload("res://assets/story/river/water.png")
const SHORE := preload("res://assets/story/river/shore.png")
const PIER := preload("res://assets/story/river/pier.png")
const RAFT := preload("res://assets/story/river/raft.png")
const REEDS := preload("res://assets/story/river/reeds.png")
const CREW := preload("res://assets/story/river/people.png")
const COUNCIL := preload("res://assets/story/council/people.png")
const PANDA := preload("res://assets/characters/panda/panda.png")
const SIZE := Vector2(480, 270)
const HORIZON := 112.0
const SHORE_LEFT := -72.0
const LIGHT := Vector2(492, 6)
const LIGHT_COLOR := Color(1.0, 0.93, 0.66)
const LAMP_COLOR := Color(1.0, 0.72, 0.34)
const PIER_PLACE := Vector2(-62, 138)
const PIER_FLOOR := 168.0
const RAFT_PLACE := Vector2(136, 106)
const RAFT_DECK := 66.0
const RAFT_LAMP := Vector2(25, 26)
## From the left of the raft.
const MEI_SEAT := 54.0
const BO_SEAT := 100.0
const KIM_SEAT := 182.0
const STRIP := 4.0
const STRIDE := 6.0
## Everybody is in the moonlight.
const MOON := Color(0.74, 0.78, 0.98)
const DARK := Color("06081a")
const BLACK := Color("120c1c")
const GOLD := Color("ffd25a")
const PAPER := Color("fff4dc")
const THE_END := "FIN DEL CAPÍTULO 1"
## Drawing, frames, and how many are shown per second.
const POSES: Dictionary[StringName, Array] = {
	&"kim": [PANDA, [0, 1, 2, 3], 3.0],
	&"kim_walks": [PANDA, [12, 13, 14, 15, 16, 17, 18, 19], 0.0],
	&"kim_looks": [CREW, [0, 0, 0, 1], 2.0],
	&"kim_lifts": [CREW, [2], 1.0],
	&"kim_knocks": [CREW, [3], 1.0],
	&"kim_sad": [CREW, [4], 1.0],
	&"mei": [COUNCIL, [21, 21, 21, 22], 2.0],
	&"mei_rows": [CREW, [5, 6, 7, 8], 2.6],
	&"mei_points": [COUNCIL, [24], 1.0],
	&"mei_doubts": [COUNCIL, [25], 1.0],
	&"bo": [COUNCIL, [15, 16, 17, 16, 17], 2.2],
	&"bo_stops": [COUNCIL, [20], 1.0],
}

var kim := &"kim_walks"
var mei := &"mei"
var bo := &"bo"
## Feet of Kim, while he is not on the raft.
var kim_place := Vector2(-30, PIER_FLOOR)
var is_kim_aboard := false
## How far the raft has gone, in pixels of the closest water.
var travel := 0.0
## How far to the right it is on the screen.
var drift := 0.0
## The raft sinks a little when somebody jumps on it.
var dip := 0.0
var is_flashing := false
## From 0 to 1, what the night hides.
var night := 0.0
## From 0 to 1, the words of the end.
var the_end := 0.0
var can_leave := false

var _time := 0.0
var _ripples: Array[Vector2] = []


## The staff on the raft moves the water.
func add_ripple() -> void:
	_ripples.append(Vector2(get_raft_corner().x + KIM_SEAT + 23.0, 0.0))


func get_raft_corner() -> Vector2:
	var bob := sin(_time * 1.5) * 1.4 + dip
	return (RAFT_PLACE + Vector2(drift, bob)).round()


func get_light() -> Vector2:
	return Vector2(roundf(SHORE_LEFT - travel * 0.05), HORIZON - 58.0) + LIGHT


func _process(delta: float) -> void:
	_time += delta
	for i in _ripples.size():
		_ripples[i].y += delta
	_ripples = _ripples.filter(func(one: Vector2) -> bool: return one.y < 1.4)
	queue_redraw()


func _draw() -> void:
	draw_texture(SKY, Vector2.ZERO)
	draw_texture(SHORE, get_light() - LIGHT)
	_draw_water()
	_draw_pier()
	_draw_ripples()
	_draw_raft()
	draw_texture(REEDS, Vector2(-roundf(travel * 1.5), 190))
	if night > 0.0:
		draw_rect(Rect2(Vector2.ZERO, SIZE), Color(DARK, night))
	_draw_light()
	if the_end > 0.0:
		_draw_end()


## Each strip moves at its own speed, so the closest water goes faster.
func _draw_water() -> void:
	var rows := ceili(WATER.get_height() / STRIP)
	for i in rows:
		var near := float(i) / rows
		var speed := lerpf(0.08, 1.15, near)
		var wave := sin(_time * 1.1 + i * 0.9) * (0.6 + near * 2.0) + _time * (2.0 + near * 5.0)
		var shift := posmod(roundi(travel * speed + wave), 480)
		var part := Rect2(0, i * STRIP, 480, STRIP)
		var top := HORIZON + i * STRIP
		draw_texture_rect_region(WATER, Rect2(-shift, top, 480, STRIP), part)
		draw_texture_rect_region(WATER, Rect2(480 - shift, top, 480, STRIP), part)
	# The moon.
	for i in 20:
		var width := 3.0 + i * 0.5 + 3.0 * sin(_time * 2.3 + i * 2.1)
		if width > 3.0:
			var place := Vector2(92.0 - width + 3.0 * sin(_time * 1.7 + i), HORIZON + 3.0 + i * 4.0)
			draw_rect(Rect2(place.round(), Vector2(roundf(width * 2.0), 1)), Color(PAPER, 0.42))


func _draw_pier() -> void:
	var left := PIER_PLACE.x - roundf(travel)
	if left < -200.0:
		return
	draw_texture(PIER, Vector2(left, PIER_PLACE.y), Color(0.8, 0.8, 0.95))
	_glow(Vector2(left + 166.0, PIER_PLACE.y + 14.0), LAMP_COLOR, 34.0, 0.3)
	if not is_kim_aboard and kim_place.y >= PIER_FLOOR - 1.0:
		_draw_shadow(kim_place)


func _draw_raft() -> void:
	var corner := get_raft_corner()
	draw_rect(Rect2(corner + Vector2(2, 88), Vector2(208, 4)), Color(DARK, 0.5))
	draw_texture(RAFT, corner, Color(0.86, 0.88, 1.0))
	for i in 7:
		# Its lamp in the water.
		var width := 5.0 + 3.0 * sin(_time * 2.9 + i * 1.7)
		var place := corner + Vector2(RAFT_LAMP.x - width, 96 + i * 5)
		draw_rect(Rect2(place.round(), Vector2(width * 2.0, 1)), Color(LAMP_COLOR, 0.5 - i * 0.05))
	_glow(corner + RAFT_LAMP, LAMP_COLOR, 48.0, 0.4)
	var deck := corner.y + RAFT_DECK + 2.0
	if not is_kim_aboard:
		_draw_person(kim, kim_place)
	else:
		_draw_person(kim, Vector2(corner.x + kim_place.x, deck))
	_draw_person(bo, Vector2(corner.x + BO_SEAT, deck))
	_draw_person(mei, Vector2(corner.x + MEI_SEAT, deck))


func _draw_person(pose: StringName, feet: Vector2) -> void:
	var look := POSES[pose]
	var frames: Array = look[1]
	var moment := floori(_time * look[2] + feet.x * 0.01)
	if pose == &"kim_walks":
		moment = floori(feet.x / STRIDE)
	var frame: int = frames[posmod(moment, frames.size())]
	var sheet: Texture2D = look[0]
	var size := CouncilHouse.FRAME
	var columns := floori(sheet.get_width() / size.x)
	@warning_ignore("integer_division")
	var part := Rect2(Vector2(frame % columns, frame / columns) * size, size)
	draw_texture_rect_region(sheet, Rect2((feet - CouncilHouse.FEET).round(), size), part, MOON)


func _draw_shadow(feet: Vector2) -> void:
	draw_rect(Rect2(roundf(feet.x) - 20.0, feet.y - 1.0, 40, 2), Color(DARK, 0.4))


func _draw_ripples() -> void:
	for one in _ripples:
		var part := one.y / 1.4
		var half := roundf(10.0 + part * 60.0)
		var top := RAFT_PLACE.y + 92.0 + roundf(part * 5.0)
		var color := Color(PAPER, 0.6 * (1.0 - part))
		draw_rect(Rect2(one.x - half, top, half * 0.7, 1), color)
		draw_rect(Rect2(one.x + half * 0.3, top, half * 0.7, 1), color)


## It is seen even when everything else is hidden.
func _draw_light() -> void:
	if not is_flashing:
		return
	var place := get_light()
	_glow(place, LIGHT_COLOR, 44.0, 0.75)
	draw_rect(Rect2(place - Vector2(4, 3), Vector2(8, 6)), PAPER)
	for i in 16:
		var width := 3.0 + i * 0.45 + 2.0 * sin(_time * 9.0 + i * 2.4)
		var corner := Vector2(place.x - width, HORIZON + 2.0 + i * 4.0).round()
		draw_rect(
			Rect2(corner, Vector2(roundf(width * 2.0), 1)), Color(LIGHT_COLOR, 0.8 - i * 0.045)
		)


func _glow(place: Vector2, color: Color, size: float, strength: float) -> void:
	for i in range(1, 9):
		draw_circle(place, roundf(size * i / 8.0), Color(color, strength / 8.0))


func _draw_end() -> void:
	var middle := Vector2(240, 128)
	var width := (MenuText.get_width(ChapterTitle.NAME, 1.0) / 2.0) * the_end
	draw_rect(Rect2(middle.x - width, middle.y + 1, width * 2.0, 1), Color(GOLD, the_end))
	_write(THE_END, middle - Vector2(0, 14), GOLD)
	_write(ChapterTitle.NAME, middle + Vector2(0, 16), PAPER)
	if can_leave and fmod(_time, 1.2) < 0.8:
		AlbumText.draw_centered(self, Controls.fill("{accept}  Seguir"), Vector2(240, 238), PAPER)


func _write(text: String, middle: Vector2, color: Color) -> void:
	for x in range(-1, 2):
		for y in range(-1, 3):
			MenuText.draw(self, text, middle + Vector2(x, y), 1.0, Color(BLACK, the_end * the_end))
	MenuText.draw(self, text, middle, 1.0, Color(color, the_end))
