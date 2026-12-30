class_name OrbitFloors
extends Node2D
## Draws the floors that turn around the hole, that are the letters of RHYTHM: they are made of
## pieces, and leave as threads.

const SHEET := preload("res://assets/stages/blackhole/orbit.png")
const SIZE := Vector2(112, 84)
## Middle of its top in the drawing.
const TOP := Vector2(54, 8)
const PIECE := 8
const SWALLOW := Vector2(60, 90)
const PULL_TARGETS: Array[Vector2] = [Vector2(-60, 150), Vector2(700, 150)]
## Thousandths of a beat that the pull takes to swallow one.
const PULL_TIME := 4200.0

var _clock := 0
var _side := 1
var _beat := 0.0
var _light := 0.0


func show_state(clock: int, side: int, beat: float, light: float) -> void:
	_beat = beat
	_light = light
	_clock = clock
	_side = side
	queue_redraw()


func _draw() -> void:
	for id in LaunchStage.get_floors(_clock):
		var part := Rect2(Vector2(LaunchStage.get_kind(id) * SIZE.x, 0), SIZE)
		var place := Vector2(LaunchStage.get_place(id, _clock)) / LaunchStage.ART
		var corner := (place - TOP).round()
		var made := float(_clock - LaunchStage.get_birth(id)) / LaunchStage.MAKE_TIME
		var pulled := _get_pulled(id)
		var left := float(LaunchStage.LEAVE_ANGLE - LaunchStage.get_angle(id, _clock))
		var gone := left / (LaunchStage.LEAVE_ANGLE - LaunchStage.END_ANGLE)
		if pulled > 0.0:
			var target := PULL_TARGETS[1 if _side > 0 else 0]
			Threads.draw(self, SHEET, part, corner, pulled, target)
		elif gone > 0.0:
			Threads.draw(self, SHEET, part, corner, gone, BlackHoleLens.HOLE + SWALLOW)
		elif made < 1.0:
			_draw_pieces(id, part, corner, made)
		else:
			_draw_letters(id, part, place)


## Radians. They swing while they turn.
static func get_tilt(id: int, clock: int) -> float:
	var swing := sin(clock / 1000.0 * 0.8 + id * 2.1) * 3.5
	return deg_to_rad(swing + (Threads.get_noise(id, 9) - 0.5) * 5.0)


func _draw_letters(id: int, part: Rect2, place: Vector2) -> void:
	var glow := 0.55 + 0.45 * pow(1.0 - fposmod(_beat, 1.0), 1.5)
	draw_set_transform(place.round(), get_tilt(id, _clock))
	draw_texture_rect_region(SHEET, Rect2(-TOP, SIZE), part, Color(glow, 1, 1, 1))
	if _light > 0.0:
		part.position.y = SIZE.y
		draw_texture_rect_region(SHEET, Rect2(-TOP, SIZE), part, Color(1, 1, 1, _light))
	draw_set_transform(Vector2.ZERO)


func _get_pulled(id: int) -> float:
	var time := _clock % LaunchStage.ERA - LaunchStage.PULL - LaunchStage.BREAK_TIME
	if _clock < 0 or time <= 0:
		return 0.0
	return time / PULL_TIME - Threads.get_noise(id, 8) * 0.15


func _draw_pieces(id: int, part: Rect2, corner: Vector2, made: float) -> void:
	for x in range(0, int(SIZE.x), PIECE):
		for y in range(0, int(SIZE.y), PIECE):
			var one := x * 7 + y * 13 + id
			var near := clampf(made * 1.7 - Threads.get_noise(one, 1) * 0.7, 0.0, 1.0)
			if near < 0.02:
				continue
			var away := (1.0 - near) * (30.0 + 50.0 * Threads.get_noise(one, 3))
			var way := Vector2.from_angle(Threads.get_noise(one, 2) * TAU)
			var at := (corner + Vector2(x, y) + way * away).round()
			var size := Vector2(PIECE, minf(PIECE, SIZE.y - y))
			draw_texture_rect_region(
				SHEET, Rect2(at, size), Rect2(part.position + Vector2(x, y), size)
			)
