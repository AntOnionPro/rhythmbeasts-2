class_name QuickMap
extends Node2D
## A quick look at the town, with what is still unknown almost black. It can also show the whole
## world, where the other lands are still closed.

const VIEW := Vector2(640, 360)
const TOWN_PLACE := Rect2(84, 8, 472, 344)
const DARK := Color("120c1c")
const GOLD := Color("ffd25a")
const LIGHT := Color("fff4dc")
const SEA := Color("0a0a10")
const LOCK := preload("res://assets/story/map/lock.png")
const LOCK_CORNER := Vector2(11, 21)
const OPEN_SPEED := 7.0

@export var town_texture: Texture2D
@export var map_shader: Shader
@export var zones: Array[StoryZone] = []
## The one where Kim is.
@export var zone: StoryZone

var is_open := false
var shows_world := false:
	set(value):
		shows_world = value
		_town.visible = not value
		_world.visible = value
## What is known of it, from 0 to 1.
var explored_part := 0.0
var chests := Vector2i.ZERO
var kim_place := Vector2.ZERO
var goals: Array[Vector2] = []

var _time := 0.0
var _shown := 0.0
var _look := ShaderMaterial.new()
var _town := Sprite2D.new()
var _world := Node2D.new()
var _over := Node2D.new()

@onready var _picture: CanvasItem = get_viewport().get_parent()


func _ready() -> void:
	hide()
	_look.shader = map_shader
	_town.texture = town_texture
	_town.centered = false
	_town.position = TOWN_PLACE.position
	_town.material = _look
	add_child(_town)
	add_child(_world)
	var locked := ShaderMaterial.new()
	locked.shader = map_shader
	locked.set_shader_parameter(&"is_locked", true)
	for land in zones:
		var sprite := Sprite2D.new()
		sprite.texture = land.texture
		sprite.centered = false
		if land != zone:
			sprite.material = locked
		_world.add_child(sprite)
	for land in zones:
		if land != zone:
			var lock := Sprite2D.new()
			lock.texture = LOCK
			lock.centered = false
			lock.modulate = Color(0.45, 0.45, 0.5)
			lock.position = _get_middle(land) - LOCK_CORNER
			_world.add_child(lock)
	_over.draw.connect(_draw_over)
	add_child(_over)
	shows_world = false


func _process(delta: float) -> void:
	_time += delta
	_shown = move_toward(_shown, 1.0 if is_open else 0.0, delta * OPEN_SPEED)
	visible = _shown > 0.0
	# The whole picture fades at once, and not each land on its own.
	_picture.modulate.a = _shown
	if visible:
		_over.queue_redraw()


func open() -> void:
	is_open = true
	shows_world = false


func close() -> void:
	is_open = false


func set_explored(texture: Texture2D) -> void:
	_look.set_shader_parameter(&"explored", texture)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEW), SEA)


func _draw_over() -> void:
	if shows_world:
		_write("EL MUNDO", Vector2(14, 12), GOLD)
		_write("Las demás tierras siguen bloqueadas.", Vector2(14, 26), LIGHT)
		var place := _get_middle(zone)
		_draw_kim(place)
	else:
		_write(zone.title, Vector2(14, 12), GOLD)
		_write("Descubierto: %d %%" % floori(explored_part * 100.0), Vector2(14, 26), LIGHT)
		_write("Cofres: %d de %d" % [chests.x, chests.y], Vector2(14, 38), LIGHT)
		for goal in goals:
			var tip := _get_place(goal) - Vector2(0, 4.0 + roundf(absf(sin(_time * 4.5)) * 3.0))
			for layer: Array in [[5.0, DARK], [3.0, GOLD]]:
				var size: float = layer[0]
				var arrow: PackedVector2Array = [
					tip + Vector2(-size, -size), tip + Vector2(size, -size), tip + Vector2(0, size)
				]
				_over.draw_colored_polygon(arrow, layer[1])
		_draw_kim(_get_place(kim_place))
	var is_pad := Controls.is_pad
	var close_key := Controls.get_button_text(JOY_BUTTON_BACK) if is_pad else "M"
	var x := _draw_key(Vector2(14, 338), close_key, "Cerrar")
	_draw_key(Vector2(x, 338), Controls.fill("{attack_1}"), "Pueblo" if shows_world else "Mundo")


func _draw_kim(place: Vector2) -> void:
	var is_lit := fmod(_time, 0.8) < 0.5
	_over.draw_circle(place, 6.0, DARK)
	_over.draw_circle(place, 4.0, Color.WHITE if is_lit else Color("ff7a6a"))
	var top := place - Vector2(AlbumText.get_width("KIM") / 2.0, 17)
	_write("KIM", top, LIGHT)


## Returns where the next one goes.
func _draw_key(corner: Vector2, key: String, text: String) -> float:
	var width := AlbumText.get_width(key) + 8.0
	_over.draw_rect(Rect2(corner, Vector2(width, 13)), Color("8c7a78"))
	_over.draw_rect(Rect2(corner, Vector2(width, 11)), Color("d8c8b8"))
	AlbumText.draw(_over, key, corner + Vector2(4, 2))
	_write(text, corner + Vector2(width + 4.0, 3), LIGHT)
	return corner.x + width + AlbumText.get_width(text) + 18.0


func _write(text: String, corner: Vector2, color: Color) -> void:
	for side: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN, Vector2.ONE]:
		AlbumText.draw(_over, text, corner + side, DARK)
	AlbumText.draw(_over, text, corner, color)


func _get_place(part: Vector2) -> Vector2:
	return (TOWN_PLACE.position + part * TOWN_PLACE.size).round()


func _get_middle(land: StoryZone) -> Vector2:
	if land.lock_place:
		return land.lock_place
	return Rect2(land.texture.get_image().get_used_rect()).get_center().round()
