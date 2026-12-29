class_name StoryMap
extends Control
## Map of the story, in pixels of the art. Its lands come out of the sea, and then they can be
## looked at one by one.

const RISE_DELAY := 0.5
const RISE_TIME := 0.55
const RISE_DEPTH := 50.0
const RISE_JUMP := 7.0
const WATER_TIMES := Vector2(0.3, 0.9)
const BRIDGE_TIMES := Vector2(2.5, 3.0)
## Everything is in its place, and the padlocks and the weather appear.
const READY_TIME := 3.1
const SELECTED_RISE := 4.0
const FRAMES_PER_SECOND := 6.0
const WEATHER_RATE := 12.0
const SNOW_FALL := 1.5
const RAIN_FALL := Vector2(-2.5, 6.5)
const FOG_WAY := 7.0
const DARK := Color(0.5, 0.5, 0.575)
const DARK_SEA := Color(0.7, 0.7, 0.8)
const LOCK_CORNER := Vector2(11, 21)
const LOCK := preload("res://assets/story/map/lock.png")
const ZONE_SHADER := preload("res://src/ui/story/map_zone.gdshader")
const LOCKED_TITLE := "ZONA BLOQUEADA"
const LOCKED_TEXT := "Todavía no puedes viajar a este lugar."
const ASK_TEXT := "ELIGE DÓNDE COMENZAR"
const ASK_TOP := 326.0
const NAME_TOP := 303.0
const GOLD_RAMP := 8
const BOX := Rect2(130, 312, 381, 43)
const BOX_COLORS: Array[Color] = [
	Color("1a0c12"), Color("7a4218"), Color("f8d873"), Color("b8711f"), Color("0b0914")
]
const TEXT_WIDTH := 350.0
const TEXT_COLOR := Color("f4e8d6")
## Going sideways counts more, to keep the direction that was pressed.
const SIDE_WEIGHT := 2.0

## From the back to the front.
@export var zones: Array[StoryZone] = []
@export var water: Array[Texture2D] = []
@export var smoke: Array[Texture2D] = []
@export var snow_zone: StoryZone
@export var rain_zone: StoryZone
@export var swamp_zone: StoryZone

## The lands can be looked at.
var is_open := false:
	set(value):
		is_open = value
		_show_selection()
var selected: StoryZone

var _sprites: Dictionary[StoryZone, Sprite2D] = {}
var _images: Dictionary[StoryZone, Image] = {}
var _middles: Dictionary[StoryZone, Vector2] = {}
var _locks: Array[Sprite2D] = []

@onready var _sea: Sprite2D = %Sea
@onready var _water: Sprite2D = %Water
@onready var _lands: Node2D = %Lands
@onready var _bridges: Sprite2D = %Bridges
@onready var _weather: Node2D = %Weather
@onready var _snow: Sprite2D = %Snow
@onready var _rain: Sprite2D = %Rain
@onready var _fog: Sprite2D = %Fog
@onready var _swamp_fog: Sprite2D = %SwampFog
@onready var _smoke: Sprite2D = %Smoke
@onready var _padlocks: Node2D = %Padlocks
@onready var _box: Control = %Box
@onready var _name: Label = %ZoneName


func _ready() -> void:
	_create_zones()
	_box.draw.connect(_draw_box)
	mouse_exited.connect(select.bind(null))
	_show_selection()
	show_time(0.0)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and is_open:
		select(get_zone_at((event as InputEventMouseMotion).position))


## Before zero there is only the sea.
func show_time(time: float) -> void:
	_set_shown(_water, _get_part(time, WATER_TIMES))
	_set_shown(_bridges, _get_part(time, BRIDGE_TIMES))
	_water.texture = water[posmod(int(time * FRAMES_PER_SECOND), water.size())]
	for zone in zones:
		var way := clampf((time - zone.rise_time - RISE_DELAY) / RISE_TIME, 0.0, 1.0)
		var depth := pow(1.0 - way, 2.0) * RISE_DEPTH - sin(way * PI) * RISE_JUMP
		var lift := SELECTED_RISE if zone == selected else 0.0
		_sprites[zone].position.y = roundf(depth - lift)
		_set_shown(_sprites[zone], minf(way * 2.5, 1.0))
	_weather.visible = time >= READY_TIME
	_padlocks.visible = time >= READY_TIME
	_show_weather(time)


func select(zone: StoryZone) -> void:
	if zone == selected or (zone and not is_open):
		return
	selected = zone
	if zone:
		UiSounds.play(UiSounds.move)
	_show_selection()


## With nothing selected yet, any direction starts in the first town.
func move(direction: Vector2) -> void:
	select(get_next(direction))


func get_next(direction: Vector2) -> StoryZone:
	if not selected:
		for zone in zones:
			if not zone.is_locked:
				return zone
	var best := selected
	var least := INF
	for zone in zones:
		var way := _middles[zone] - _middles[selected]
		var ahead := way.dot(direction)
		var aside := absf(way.dot(direction.orthogonal()))
		var cost := ahead + aside * SIDE_WEIGHT
		if zone != selected and ahead > aside * 0.5 and cost < least:
			best = zone
			least = cost
	return best


## [param place] is in pixels of the map. The lands at the front go first.
func get_zone_at(place: Vector2) -> StoryZone:
	for i in range(zones.size() - 1, -1, -1):
		var image := _images[zones[i]]
		var pixel := Vector2i(place)
		if Rect2i(Vector2i.ZERO, image.get_size()).has_point(pixel):
			if image.get_pixelv(pixel).a > 0.5:
				return zones[i]
	return null


func _create_zones() -> void:
	var zone_material := ShaderMaterial.new()
	zone_material.shader = ZONE_SHADER
	_water.material = zone_material
	_bridges.material = zone_material
	for zone in zones:
		var sprite := Sprite2D.new()
		sprite.texture = zone.texture
		sprite.centered = false
		sprite.material = zone_material
		sprite.set_instance_shader_parameter(&"locked", float(zone.is_locked))
		_lands.add_child(sprite)
		_sprites[zone] = sprite
		_images[zone] = zone.texture.get_image()
		_middles[zone] = Rect2(_images[zone].get_used_rect()).get_center()
		if zone.is_locked:
			var padlock := Sprite2D.new()
			padlock.texture = LOCK
			padlock.centered = false
			padlock.position = zone.lock_place - LOCK_CORNER
			_padlocks.add_child(padlock)
			_locks.append(padlock)
	_snow.material.set_shader_parameter("land", snow_zone.texture)
	_rain.material.set_shader_parameter("land", rain_zone.texture)


func _show_weather(time: float) -> void:
	var step := floorf(time * WEATHER_RATE)
	_smoke.texture = smoke[posmod(int(time * FRAMES_PER_SECOND), smoke.size())]
	var wind := roundf(sin(step / 10.0) * 4.0) - floorf(step / 2.0)
	_snow.material.set_shader_parameter("fallen", Vector2(wind, floorf(step * SNOW_FALL)))
	_rain.material.set_shader_parameter("fallen", (step * RAIN_FALL).floor())
	_fog.position.x = roundf(sin(step / 18.0) * FOG_WAY)
	_swamp_fog.position.x = roundf(sin(step / 22.0 + 2.0) * FOG_WAY)


func _show_selection() -> void:
	if not is_node_ready():
		return
	var is_dark := selected != null
	_sea.modulate = DARK_SEA if is_dark else Color.WHITE
	for other: CanvasItem in [_water, _bridges]:
		other.set_instance_shader_parameter(&"dimmed", float(is_dark))
	for zone in zones:
		var sprite := _sprites[zone]
		sprite.z_index = int(zone == selected)
		sprite.position.y = -SELECTED_RISE if zone == selected else 0.0
		sprite.set_instance_shader_parameter(&"outlined", float(zone == selected))
		sprite.set_instance_shader_parameter(&"dimmed", float(is_dark and zone != selected))
	_smoke.modulate = DARK if is_dark else Color.WHITE
	_place_weather(_snow, snow_zone)
	_place_weather(_rain, rain_zone)
	_fog.modulate = Color(_get_light(snow_zone), _fog.modulate.a)
	_swamp_fog.modulate = Color(_get_light(swamp_zone), _swamp_fog.modulate.a)
	_show_name()


func _place_weather(sprite: Sprite2D, zone: StoryZone) -> void:
	sprite.position.y = -SELECTED_RISE if zone == selected else 0.0
	var is_dark := selected != null and zone != selected
	(sprite.material as ShaderMaterial).set_shader_parameter("dimmed", float(is_dark))


func _get_light(zone: StoryZone) -> Color:
	return Color.WHITE if selected == null or zone == selected else DARK


func _show_name() -> void:
	_name.visible = is_open
	_box.visible = is_open and selected != null
	_box.queue_redraw()
	_name.position.y = NAME_TOP if selected else ASK_TOP
	_name.text = ASK_TEXT
	var ramp := GOLD_RAMP
	if selected:
		_name.text = LOCKED_TITLE if selected.is_locked else selected.title
		ramp = GOLD_RAMP if selected.is_locked else selected.ramp
	_name.set_instance_shader_parameter(&"row", ramp)


func _draw_box() -> void:
	if not selected:
		return
	for i in BOX_COLORS.size():
		_box.draw_rect(BOX.grow(-i), BOX_COLORS[i])
	var lines := AlbumText.wrap(LOCKED_TEXT if selected.is_locked else selected.text, TEXT_WIDTH)
	var top := BOX.position + Vector2(roundf(BOX.size.x / 2.0), 18 if lines.size() == 1 else 13)
	for i in lines.size():
		AlbumText.draw_centered(_box, lines[i], top + Vector2(0, i * 12), TEXT_COLOR)


func _set_shown(sprite: Sprite2D, amount: float) -> void:
	sprite.visible = amount > 0.0
	sprite.set_instance_shader_parameter(&"shown", amount)


static func _get_part(time: float, times: Vector2) -> float:
	return clampf((time - times.x) / (times.y - times.x), 0.0, 1.0)
