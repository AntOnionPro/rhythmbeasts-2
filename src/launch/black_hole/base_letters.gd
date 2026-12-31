class_name BaseLetters
extends Node2D
## The base of the stage: the word BEASTS, turned off and broken. Each letter hangs on its own, a
## little crooked, and moves with the music. The rules see a flat floor: whoever is on a letter is
## only drawn as high as it is.

const SHEET := preload("res://assets/stages/blackhole/letters.png")
const CELL := Vector2(112, 104)
## Corner of the letter in its cell.
const CORNER := Vector2(18, 10)
const LEFT := 136.0
const TOP := 268.0
## From the left of the word to each letter, and where the floor of each one starts and ends.
const OFFSETS: Array[float] = [0.0, 60.0, 115.0, 178.0, 252.0, 298.0]
const EDGES: Array[float] = [0.0, 78.0, 150.0, 205.0, 256.0, 325.0, 368.0]
## How high and how crooked each one is, in pixels and degrees.
const HEIGHTS: Array[float] = [2.0, -4.0, 4.0, -3.0, 3.0, -2.0]
const TILTS: Array[float] = [-2.6, 2.0, -1.6, 2.4, -2.2, 2.8]
const SWAY := 1.8
const SWAY_TILT := 0.9
const HOP := 3.0
const SINK := 4.0
const KICK := 9.0
const SPRING := 90.0
const DAMP := 9.0
const PULL_TILT := 5.0
## How much the small hole lifts and turns the closest letter.
const VISIT_LIFT := 22.0
const VISIT_TILT := 12.0
const VISIT_REACH := 85.0
const PULL_DROP := 5.0
## Pixels between two letters in which the feet go from one height to the other.
const BLEND := 7.0

var _time := 0.0
var _beat := 0.0
var _pull := 0.0
var _side := 1.0
var _light := 0.0
var _visitor := Vector2.ZERO
var _visitor_pull := 0.0
var _pushes: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _speeds: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _loads: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]


static func get_letter(x: float) -> int:
	for i in OFFSETS.size():
		if x - LEFT < EDGES[i + 1]:
			return i
	return OFFSETS.size() - 1


func show_state(lens: BlackHoleLens, beat: float, light: float, delta: float) -> void:
	_time = lens.time
	_beat = beat
	_pull = lens.pull
	_side = lens.side
	_light = light
	_visitor = lens.visitor
	_visitor_pull = lens.visitor_size / BlackHoleView.VISITOR_SIZE
	for i in _pushes.size():
		var goal := SINK * _loads[i]
		_speeds[i] += ((goal - _pushes[i]) * SPRING - _speeds[i] * DAMP) * delta
		_pushes[i] += _speeds[i] * delta
		_loads[i] = 0.0
	queue_redraw()


## Must be called on each frame for each fighter that stands there.
func press(x: float) -> void:
	_loads[get_letter(x)] = 1.0


## Somebody fell on it, or was hit there.
func kick(x: float, strength := 1.0) -> void:
	_speeds[get_letter(x)] += KICK * 10.0 * strength


## Returns how much lower than the flat floor it is, in pixels.
func get_drop(x: float) -> float:
	var index := get_letter(x)
	var drop := _get_drop_of(index, x)
	for side: int in [-1, 1]:
		var other := index + side
		if other < 0 or other >= OFFSETS.size():
			continue
		var edge := LEFT + (EDGES[index + 1] if side > 0 else EDGES[index])
		var near := absf(edge - x)
		if near < BLEND:
			drop = lerpf(_get_drop_of(other, x), drop, 0.5 + near / BLEND / 2.0)
	return drop


func _get_drop_of(index: int, x: float) -> float:
	return _get_height(index) + tan(_get_tilt(index)) * (x - _get_middle(index))


func _get_middle(index: int) -> float:
	return LEFT + (EDGES[index] + EDGES[index + 1]) / 2.0


func _get_height(index: int) -> float:
	var height := HEIGHTS[index] + sin(_time * 1.3 + index * 1.9) * SWAY + _pushes[index]
	# They jump one after the other, like the bars of a sound.
	var turn := posmod(floori(_beat), 4)
	if turn == posmod(index, 4):
		height -= HOP * pow(1.0 - fposmod(_beat, 1.0), 2.0)
	var far := (_get_middle(index) - LEFT) / 368.0
	height -= VISIT_LIFT * _get_attraction(index)
	return height - _pull * PULL_DROP * (far if _side > 0.0 else 1.0 - far)


func _get_tilt(index: int) -> float:
	var tilt := TILTS[index] + sin(_time * 0.9 + index * 2.3) * SWAY_TILT
	# The edge that is closer to it goes up.
	var way := signf(_get_middle(index) - _visitor.x)
	tilt += VISIT_TILT * _get_attraction(index) * way
	return deg_to_rad(tilt - _side * _pull * PULL_TILT * (0.5 + 0.5 * sin(_time * 5.0 + index)))


## From 0 to 1.
func _get_attraction(index: int) -> float:
	if _visitor_pull <= 0.0:
		return 0.0
	var away := Vector2(_get_middle(index), TOP) - _visitor
	return _visitor_pull * exp(-maxf(away.length() - 125.0, 0.0) / VISIT_REACH)


func _draw() -> void:
	for i in OFFSETS.size():
		var middle := Vector2(_get_middle(i), TOP + _get_height(i))
		var corner := Vector2(LEFT + OFFSETS[i], TOP) - CORNER - Vector2(_get_middle(i), TOP)
		draw_set_transform(middle.round(), _get_tilt(i))
		var part := Rect2(Vector2(i * CELL.x, 0), CELL)
		draw_texture_rect_region(SHEET, Rect2(corner, CELL), part, Color(_get_glow(i), 1, 1, 1))
		if _light > 0.0:
			part.position.y = CELL.y
			draw_texture_rect_region(SHEET, Rect2(corner, CELL), part, Color(1, 1, 1, _light))
	draw_set_transform(Vector2.ZERO)


## It beats with the song, and sometimes a tube fails.
func _get_glow(index: int) -> float:
	var pulse := pow(1.0 - fposmod(_beat, 1.0), 1.5)
	var glow := 0.55 + 0.45 * pulse
	var moment := floori(_time * 14.0)
	var is_failing := Threads.get_noise(floori(_time * 0.8) + index * 31, 12) > 0.86
	if is_failing and Threads.get_noise(moment + index * 7, 13) > 0.5:
		glow = 0.05
	return glow
