class_name TownLights
extends Node2D
## The lights of the town at night. They are added to what is behind them.

## Color of the night, and of each light.
const NIGHT := Color(0.4, 0.46, 0.8)
const LIGHT := Color(1.0, 0.66, 0.28)
const LAMP_TOP := Vector2(0, -33)
const DOOR_TOP := Vector2(0, -16)
## Many soft circles, so that no edge is seen.
const RINGS := 12
const SIZE := 58.0
const STRENGTH := 0.034

var _places: Array[Vector3] = []
var _time := 0.0


func _ready() -> void:
	material = CanvasItemMaterial.new()
	(material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	for thing in NoharaLayout.MAP.things:
		if int(thing.z) == NoharaLayout.LAMP:
			_add(thing, LAMP_TOP, 1.0)
	for house in NoharaLayout.MAP.houses:
		_add(house, DOOR_TOP, 0.75)
	for pagoda in NoharaLayout.MAP.pagodas:
		_add(pagoda, DOOR_TOP, 1.1)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _add(base: Vector3, top: Vector2, size: float) -> void:
	_places.append(Vector3(base.x + top.x, base.y + top.y, size))


func _draw() -> void:
	# The town is dark, and these have to keep their color.
	var color := Color(LIGHT.r / NIGHT.r, LIGHT.g / NIGHT.g, LIGHT.b / NIGHT.b)
	for i in _places.size():
		var place := Vector2(_places[i].x, _places[i].y)
		var glow := 1.0 + 0.08 * sin(_time * 4.0 + i * 1.7)
		for ring in range(1, RINGS + 1):
			var size := SIZE * _places[i].z * ring / RINGS
			draw_circle(place, roundf(size), Color(color, STRENGTH * glow))
