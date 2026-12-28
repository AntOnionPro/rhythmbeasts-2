class_name LavaSpill
extends Node2D
## Lava that waves behind the edge of a gap of the floor, and spills when it falls. Its
## units are pixels of the art.

const COLORS: Array[Color] = [
	Color("fff3b0"), Color("ffd25a"), Color("fda23a"), Color("f57a2a"), Color("e2502a")
]
## Height of the waves and how much the lava rises, for each phase of the fall.
const WAVES := {
	LavaFalls.Phase.WAITING: Vector2(0.9, 0.0),
	LavaFalls.Phase.WARNING: Vector2(1.6, 2.0),
	LavaFalls.Phase.FALLING: Vector2(1.3, 1.0),
}
## Rows from the surface to the edge of rock.
const DEPTH := 4
const CHANGE_SPEED := 6.0

@export var width := 30
## How far from each side the lava falls.
@export var margin := 3

var _time := 0.0
var _wave: Vector2 = WAVES[LavaFalls.Phase.WAITING]
## How much of the edge is covered by the lava that falls, from 0 to 1.
var _spill := 0.0


func show_phase(phase: LavaFalls.Phase) -> void:
	var delta := get_process_delta_time()
	var step := minf(delta * CHANGE_SPEED, 1.0)
	_time += delta
	_wave = _wave.lerp(WAVES[phase], step)
	var falls := phase == LavaFalls.Phase.FALLING
	_spill = move_toward(_spill, 1.0 if falls else 0.0, delta * CHANGE_SPEED * 2.0)
	queue_redraw()


func _draw() -> void:
	for x in width:
		var wave := sin(x * 0.42 + _time * 3.1) * 0.6 + sin(x * 0.23 - _time * 2.2) * 0.6
		var top := roundi(wave * _wave.x - _wave.y)
		var bottom := DEPTH + _get_fall(x)
		for y in range(top, bottom):
			draw_rect(Rect2(x, y, 1, 1), _get_color(x, y - top))


## Rows that the lava covers under the edge, uneven to join the fall without a straight cut.
func _get_fall(x: int) -> int:
	var side := mini(x, width - 1 - x) - margin
	if side < 0:
		return 0
	var length := 6.0 + 2.5 * sin(x * 1.9 + _time * 5.0) + minf(side, 3.0)
	return roundi(length * _spill)


func _get_color(x: int, depth: int) -> Color:
	if depth < 2:
		return COLORS[depth]
	# Threads that go down.
	var thread := sin(x * 2.3) + sin(x * 0.9 + depth * 0.5 - _time * 9.0)
	if _spill > 0.5 and depth > DEPTH - 1:
		return COLORS[clampi(roundi(1.6 - thread), 0, 3)]
	return COLORS[clampi(depth + roundi(thread * 0.5), 1, COLORS.size() - 1)]
