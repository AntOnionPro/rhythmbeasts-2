class_name WeakSpark
extends Node2D
## Gray chips that jump from a hit off the beat, to see that it was a weak one.

const TIME := 0.22
const PIXEL := 6.0
const COLORS: Array[Color] = [Color("e6e2ec"), Color("b4aec0"), Color("8b8598")]
## Around each chip, to see it over a gray fighter.
const EDGE := Color("0c0916")
const DIRECTIONS: Array[Vector2] = [
	Vector2(-1.0, -0.5),
	Vector2(-0.5, -1.0),
	Vector2(0.3, -1.1),
	Vector2(1.0, -0.6),
	Vector2(0.9, 0.4),
	Vector2(-0.9, 0.3),
]
const START := 24.0
const REACH := 84.0
## Height of the hit, from the feet.
const HEIGHT := 120.0

var _left := 0.0


func _process(delta: float) -> void:
	if _left <= 0.0:
		return
	_left = maxf(_left - delta, 0.0)
	visible = _left > 0.0
	queue_redraw()


## [param feet] is the place of who was hit, and [param side] where the hit came from.
func open(feet: Vector2, side: int) -> void:
	var edge := FightSimulation.BODY_WIDTH / 2.0 / FightSimulation.UNITS_PER_PIXEL
	position = feet + Vector2(side * edge, -HEIGHT)
	_left = TIME
	show()
	queue_redraw()


func _draw() -> void:
	var age := 1.0 - _left / TIME
	var distance := START + REACH * sqrt(age)
	var width := PIXEL * (4.0 if age < 0.35 else 3.0 if age < 0.7 else 2.0)
	for i in DIRECTIONS.size():
		var at := (DIRECTIONS[i] * distance / PIXEL).round() * PIXEL
		var chip := Rect2(at - Vector2.ONE * width / 2.0, Vector2.ONE * width)
		draw_rect(chip.grow(PIXEL / 2.0), EDGE)
		draw_rect(chip, COLORS[i % 3])
