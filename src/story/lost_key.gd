class_name LostKey
extends Sprite2D
## A key that somebody lost. It opens any chest that is locked.

const SHEET := preload("res://assets/story/nohara/market.png")
const PART := Rect2(332, 138, 18, 27)
const REACH := 20.0
const GOLD := Color("fff4a8")

var id := ""

var _time := 0.0


func _ready() -> void:
	texture = SHEET
	region_enabled = true
	region_rect = PART
	centered = false
	offset = Vector2(-9, -28)
	visible = not Progress.has_found_key(id)


func _process(delta: float) -> void:
	_time += delta
	offset.y = -28.0 + roundf(sin(_time * 2.6) * 2.0)
	queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, 6.0, Color(0.05, 0.1, 0.12, 0.3))
	draw_set_transform(Vector2.ZERO)
	for i in 3:
		var part := fmod(_time * 0.6 + i / 3.0, 1.0)
		var place := Vector2(sin(i * 2.4) * 9.0, -4.0 - part * 24.0).round()
		var size := roundf(sin(part * PI) * 2.0)
		draw_rect(Rect2(place - Vector2(size, 0), Vector2(size * 2.0 + 1.0, 1)), GOLD)
		draw_rect(Rect2(place - Vector2(0, size), Vector2(1, size * 2.0 + 1.0)), GOLD)
