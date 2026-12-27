class_name Drift
extends Node2D
## Small things that the air takes: petals, leaves, sparks or water. Its units are pixels
## of the art.

@export var count := 60
@export var area := Vector2(660, 350)
## Pixels per second. Each one goes at its own speed, up to a half slower.
@export var velocity := Vector2(-14, 22)
@export var sway := 7.0
@export var colors: Array[Color] = [Color.WHITE]
@export var size := Vector2i(2, 1)
## Whether it turns while it moves.
@export var turns := true

var _time := 0.0
## Position, speed and moment of the turn of each one.
var _things: Array[Vector4] = []


func _ready() -> void:
	for i in count:
		_things.append(
			Vector4(randf() * area.x, randf() * area.y, randf_range(0.5, 1.0), randf() * TAU)
		)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	for i in _things.size():
		var thing := _things[i]
		var at := Vector2(thing.x, thing.y) + velocity * thing.z * _time
		at.x += sway * sin(_time * 1.3 + thing.w)
		at = at.posmodv(area).floor()
		var is_turned := turns and sin(_time * 3.0 + thing.w) > 0.0
		var shape := Vector2(size.y, size.x) if is_turned else Vector2(size)
		draw_rect(Rect2(at, shape), colors[i % colors.size()])
