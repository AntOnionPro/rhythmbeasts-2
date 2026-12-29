class_name SelectStyles
extends Node2D
## Each fighter paints its side of the hall with its style as soon as it comes in. It is between
## the hall and the fighters, and only watches them.

const OBJECT := preload("res://src/styles/styled_object.gdshader")
## Pixels of the screen per pixel of the hall.
const HALL_SCALE := 3.0
## They are closer than in a fight, and everything that they paint is bigger.
const SIZE := 1.7
const BODY_Y := -300.0
const HEAD_Y := -80.0
const FOOT_Y := -30.0
## Drops per second while running, and the ones of hitting.
const MOVING_DROPS := 60.0
const HIT_DROPS := 26.0
const HIT_REACH := 230.0
const HIT_POWER := 1.7
const MIN_SPEED := 240.0

var _figures: Array[SelectFigure] = []
var _canvas: StyleCanvas
var _drops := StyleDrops.new()
var _brushes: Array[StyleBrush] = []
var _last: Array[Vector2] = []


func _ready() -> void:
	add_child(_drops)


func watch(hall: TextureRect, figures: Array[SelectFigure]) -> void:
	_figures = figures
	var values := {"pixels_per_unit": Vector2.ONE / HALL_SCALE}
	_canvas = StyleCanvas.new(hall.texture.get_size(), ArtStyle.Kind.PIXEL)
	_canvas.add_item(hall, hall.texture, OBJECT, values)
	hall.add_child(_canvas)
	for figure in figures:
		_brushes.append(StyleBrush.new())
		_last.append(figure.position)
		figure.hit.connect(_splash_hit.bind(figure))


## [param hall_x] is where the hall starts.
func advance(delta: float, hall_x: float) -> void:
	for i in _figures.size():
		var figure := _figures[i]
		var character := figure.get_shown_character()
		var moved := absf(figure.position.x - _last[i].x)
		_last[i] = figure.position
		if not character:
			continue
		var middle := figure.position + Vector2(-hall_x, BODY_Y)
		_brushes[i].kind = character.art_style as ArtStyle.Kind
		_brushes[i].advance(delta, _canvas, middle / HALL_SCALE, SIZE)
		if moved > MIN_SPEED * delta:
			_drops.splash(figure.position + Vector2(0, FOOT_Y), MOVING_DROPS * delta, character)


func _splash_hit(figure: SelectFigure) -> void:
	var hand := figure.position + Vector2(figure.facing * HIT_REACH, BODY_Y + HEAD_Y)
	_drops.splash(hand, HIT_DROPS, figure.get_shown_character(), HIT_POWER)
