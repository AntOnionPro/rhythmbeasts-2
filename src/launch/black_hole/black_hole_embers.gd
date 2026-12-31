class_name BlackHoleEmbers
extends Node2D
## Embers and dust in a spiral towards the hole. They are faster and longer when they are close.

const DUST := Color("060509")
const FAR := Color("ff8cc8")
const NEAR := Color("b8fbe8")
const SHINE := Color("fffdf6")

@export var first := 0
@export var count := 150
@export var is_front := false

var _time := 0.0
var _pull := 0.0
var _side := 1.0


func show_state(time: float, pull: float, side: float) -> void:
	_time = time
	_pull = pull
	_side = side
	queue_redraw()


func _draw() -> void:
	for i in range(first, first + count):
		_draw_ember(i)


func _draw_ember(index: int) -> void:
	var age := _time / (5.0 + Threads.get_noise(index, 1) * 7.0) + Threads.get_noise(index, 2)
	var part := fposmod(age, 1.0)
	if part < 0.06:
		return
	var radius := lerpf(520.0, 150.0, pow(part, 1.5))
	var angle := Threads.get_noise(index, 3) * TAU + floorf(age) * 2.4 + 2.2 * pow(part, 2.2)
	var way := Vector2.from_angle(angle)
	var at := BlackHoleLens.HOLE + way * radius
	at.x += _side * _pull * (30.0 + 90.0 * Threads.get_noise(index, 6)) * (0.4 + part)
	if not Rect2(-5, -5, 650, 370).has_point(at):
		return
	var color := FAR if radius > 260.0 else NEAR
	if index % 5 == 0:
		color = DUST
	elif sin(_time * 9.0 + index * 3.0) > 0.5:
		color = SHINE
	var trail := (way.orthogonal() * -0.8 - way * 0.6).lerp(Vector2(-_side * 1.5, 0), _pull)
	var size := 2 if index % 7 == 0 or (is_front and index % 3 == 0) else 1
	for k in 1 + int(part * 7.0 + _pull * 12.0):
		var corner := (at - trail * k * size).floor()
		draw_rect(Rect2(corner, Vector2.ONE * size), Color(color, 1.0 - minf(k * 0.07, 0.9)))
