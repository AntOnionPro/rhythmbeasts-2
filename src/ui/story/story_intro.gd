class_name StoryIntro
extends Control
## From the dark to the stars, the Earth, a flight over its lands and the name of the game.
## Everything depends only on the time, in pixels of the art.

const START_TIME := 2.0
const EARTH_TIME := 10.0
const FLIGHT_TIME := 18.0
const BIOME_TIME := 4.8
const TITLE_TIME := 42.0
const END_TIME := 48.5
## At the end the camera goes down from the storm to the map, for this time.
const FALL_TIME := 2.0
const MIDDLE := Vector2(320, 180)
## Half the width of the clouds that hide each change.
const CLOUDS_MIDDLE := 700.0
const CLOUDS_SPEED := 1500.0
const CLOUDS_TIME := 0.75
## How far each layer of a land goes while it is seen, how far it was before and how much it
## goes down when it arrives.
const LAYERS: Dictionary[String, Vector3] = {
	"sky": Vector3(36, 20, 0),
	"far": Vector3(80, 30, 22),
	"middle": Vector3(170, 40, 48),
	"near": Vector3(300, 10, 80),
}
## Where the light of the sun starts in the sky of the desert.
const SUN_GLOW := Vector2(132, -56)
const BIOMES: Array[String] = ["ocean", "ice", "desert", "savanna", "volcano"]
## The birds are dark over these ones.
const BRIGHT_BIOMES: Array[String] = ["ocean", "desert"]
## Where each fin starts and how fast it goes to the right.
const FAR_SHARKS: Array[Vector3] = [Vector3(225, 206, 13)]
const NEAR_SHARKS: Array[Vector3] = [Vector3(150, 272, 30), Vector3(105, 283, 27)]
## Row of the drawing where the water is, and half of what the fin goes down.
const FIN_LINE := 22.0
const FIN_DIVE := 2.5
const DARK_BIRDS := Color("1c1e3e")
const LIGHT_BIRDS := Color("fff0dc")
## When each lightning falls in the storm, where, and its drawing.
const LIGHTNINGS: Array[Vector3] = [
	Vector3(1.42, 40, 0), Vector3(2.4, 400, 1), Vector3(2.9, 205, 2), Vector3(5.0, 360, 0)
]
const LIGHTNING_TIME := 0.32
const LIGHTNING_COLOR := Color(0.82, 0.9, 1.0, 0.42)
const FOLDER := "res://assets/story/intro/%s.png"

var _time := 0.0
var _textures: Dictionary[String, Texture2D] = {}

@onready var _back: Control = %Back
@onready var _earth: ColorRect = %Earth
@onready var _front: Control = %Front
## Without dots, because their sides are blurred.
@onready var _clouds: Control = %TransitionClouds


func _ready() -> void:
	_back.draw.connect(_draw_back)
	_front.draw.connect(_draw_front)
	_clouds.draw.connect(_draw_clouds)


func show_time(time: float) -> void:
	_time = time
	var is_near := time >= EARTH_TIME and time < FLIGHT_TIME
	_earth.visible = is_near
	if is_near:
		var earth: ShaderMaterial = _earth.material
		earth.set_shader_parameter("center", _get_earth_place())
		earth.set_shader_parameter("radius", _get_earth_radius())
		earth.set_shader_parameter("turn", time * 0.09 + 2.2)
	_back.queue_redraw()
	_front.queue_redraw()
	_clouds.queue_redraw()


func _draw_back() -> void:
	if _time < START_TIME:
		return
	if _time < FLIGHT_TIME:
		_draw_space()
	elif _time < TITLE_TIME:
		var flight := _time - FLIGHT_TIME
		var index := _get_biome(flight)
		_draw_biome(index, flight - index * BIOME_TIME)


func _draw_front() -> void:
	if _time >= EARTH_TIME and _time < FLIGHT_TIME:
		_draw_moon()


func _draw_clouds() -> void:
	if _time >= TITLE_TIME:
		_draw_title(_time - TITLE_TIME)
	if _time >= FLIGHT_TIME and _time < TITLE_TIME:
		_draw_sun_glow(_time - FLIGHT_TIME)
	for i in BIOMES.size() + 1:
		var change := FLIGHT_TIME + i * BIOME_TIME
		if absf(_time - change) < CLOUDS_TIME:
			var x := MIDDLE.x - CLOUDS_MIDDLE - (_time - change) * CLOUDS_SPEED
			_put(_clouds, "clouds", Vector2(x, 0))


## The sun of the desert dazzles: its light goes over everything and beats slowly.
func _draw_sun_glow(flight: float) -> void:
	var index := _get_biome(flight)
	if BIOMES[index] != "desert":
		return
	var way := flight / BIOME_TIME - index
	var sky := LAYERS["sky"]
	var light := Color(1, 1, 1, 0.85 + sin(flight * 2.6) * 0.15)
	_put(_clouds, "sun_glow", SUN_GLOW - Vector2(sky.y + way * sky.x, 0), light)


func _draw_space() -> void:
	var way := smoothstep(START_TIME, FLIGHT_TIME, _time)
	var light := roundf(smoothstep(4.0, 7.5, _time) * 14.0) / 14.0
	_put(_back, "nebula", Vector2(-40.0 - way * 230.0, 0), Color(light, light, light))
	var far := Vector2(-30.0 - way * 250.0, 0)
	_put(_back, "far_stars_0", far, _fade(2.0, 4.0))
	# The other half of them twinkles until the Earth is near.
	if int(_time * 3.0) % 2 or _time > 12.0:
		_put(_back, "far_stars_1", far, _fade(3.0, 5.0))
	var galaxies := Color(1, 1, 1, smoothstep(4.5, 7.0, _time))
	_put(_back, "galaxies", Vector2(-10.0 - way * 290.0, 0), galaxies)
	_put(_back, "big_galaxy", Vector2(-70.0 - way * 360.0, 14), galaxies)
	var near := "near_stars_%d" % (int(_time * 2.0) % 2)
	_put(_back, near, Vector2(-way * 320.0, 0), _fade(2.5, 4.0))


func _get_earth_way() -> float:
	return clampf((_time - EARTH_TIME) / (FLIGHT_TIME - EARTH_TIME), 0.0, 1.0)


func _get_earth_radius() -> float:
	return 10.0 * exp(pow(_get_earth_way(), 1.25) * 3.75)


func _get_earth_place() -> Vector2:
	var way := _get_earth_way()
	return Vector2(
		430.0 - 110.0 * smoothstep(0.0, 1.0, way * 1.3),
		150.0 + 30.0 * smoothstep(0.0, 1.0, way) + maxf(way - 0.7, 0.0) * 120.0
	)


func _draw_moon() -> void:
	var radius := _get_earth_radius()
	var side := clampf(radius * 0.54, 5.0, 300.0)
	var place := _get_earth_place() + Vector2(radius * 1.75 + 14.0, -radius * 0.8)
	var rect := Rect2((place - Vector2.ONE * side / 2.0).round(), Vector2.ONE * roundf(side))
	_front.draw_texture_rect(_get_texture("moon"), rect, false, _fade(10.0, 11.0))


func _get_biome(flight: float) -> int:
	return mini(int(flight / BIOME_TIME), BIOMES.size() - 1)


func _draw_biome(index: int, time: float) -> void:
	var biome := BIOMES[index]
	var way := time / BIOME_TIME
	var fall := 1.0 - smoothstep(0.0, 2.4, time)
	for layer: String in LAYERS:
		var move := LAYERS[layer]
		if layer == "middle" and biome == "ocean":
			_draw_sharks(FAR_SHARKS, time, fall * LAYERS["far"].z)
		elif layer == "near" and biome == "ocean":
			_draw_sharks(NEAR_SHARKS, time, fall * move.z)
		elif layer == "far" and biome == "ice":
			var aurora := "aurora_%d" % (int(time * 3.0) % 2)
			_put(_back, aurora, Vector2(-10.0 - way * 50.0, 0))
		elif layer == "near" and biome == "ice":
			_put(_back, "ice_trees", Vector2(-25.0 - way * 230.0, fall * 62.0))
		_put(_back, "%s_%s" % [biome, layer], Vector2(-move.y - way * move.x, fall * move.z))
	if biome == "ice":
		_draw_snow("snowflakes_0", Vector2(-14, 26) * time, way * 120.0)
		_draw_snow("snowflakes_1", Vector2(-30, 52) * time, way * 300.0)
	if biome == "volcano":
		var risen := fmod(time * 46.0, 360.0)
		for y: float in [-risen, 360.0 - risen]:
			_put(_back, "embers", Vector2(-60.0 - way * 200.0, y))
	var birds := (time + index * BIOME_TIME) * Vector2(0.8, 1.3)
	var place := Vector2(235.0 + sin(birds.x) * 36.0, 70.0 + sin(birds.y) * 12.0)
	var color := DARK_BIRDS if biome in BRIGHT_BIOMES else LIGHT_BIRDS
	_put(_back, "birds_%d" % (int(time * 5.0 + index) % 2), place, color)


## It falls without an end: the drawing is repeated to every side.
func _draw_snow(texture: String, fallen: Vector2, way: float) -> void:
	var area := _get_texture(texture).get_size()
	var start := Vector2(fposmod(fallen.x - way, area.x), fposmod(fallen.y, area.y)) - area
	for x in 2:
		for y in 2:
			_put(_back, texture, start + area * Vector2(x, y))


## They cut the water, up and down a bit, each one at its own pace.
func _draw_sharks(sharks: Array[Vector3], time: float, fall: float) -> void:
	for shark in sharks:
		var fin := _get_texture("fin_%d" % (int(time * 6.0 + shark.x) % 2))
		var place := Vector2(shark.x + time * shark.z, shark.y + fall)
		var sunk := roundf((sin(time * 1.6 + shark.x) + 1.0) * FIN_DIVE)
		var line := Vector2(0, FIN_LINE)
		var wake := Rect2(line, Vector2(fin.get_width(), fin.get_height() - FIN_LINE))
		var above := Rect2(0, 0, fin.get_width(), FIN_LINE - sunk)
		place = place.round()
		_back.draw_texture_rect_region(fin, Rect2(place + Vector2(0, sunk), above.size), above)
		_back.draw_texture_rect_region(fin, Rect2(place + line, wake.size), wake)


## How much of the way from the storm to the map the camera has gone down, from 0 to 1.
static func get_fall(time: float) -> float:
	return smoothstep(END_TIME - FALL_TIME, END_TIME, time)


## How bright the lightning is now, from 0 to 1. It blinks once before it goes out.
static func get_lightning(time: float, lightning: Vector3) -> float:
	var way := (time - TITLE_TIME - lightning.x) / LIGHTNING_TIME
	if way < 0.0 or way >= 1.0:
		return 0.0
	return 0.35 if way > 0.25 and way < 0.4 else 1.0 - way * way


func _draw_title(time: float) -> void:
	var fall := get_fall(_time)
	var up := Vector2(0, -fall * MIDDLE.y * 2.0)
	_put(_clouds, "storm_sky", Vector2(-160, 0) + up)
	for lightning in LIGHTNINGS:
		var light := get_lightning(_time, lightning)
		if light > 0.0:
			var bolt := "bolt_%d" % int(lightning.z)
			_put(_clouds, bolt, Vector2(lightning.y, 0) + up, Color(1, 1, 1, light))
	for i in 2:
		var clouds := _get_texture("storm_clouds_%d" % i)
		var x := -fposmod(time * (7.0 + i * 9.0) + i * 300.0, clouds.get_width())
		for start: float in [x, x + clouds.get_width()]:
			_clouds.draw_texture(clouds, (Vector2(start, 0) + up).round())
	for lightning in LIGHTNINGS:
		var strength := get_lightning(_time, lightning) * Settings.get_flash_strength()
		var color := Color(LIGHTNING_COLOR, LIGHTNING_COLOR.a * strength)
		_clouds.draw_rect(Rect2(Vector2.ZERO, MIDDLE * 2.0), color)


func _fade(from: float, to: float) -> Color:
	return Color(1, 1, 1, clampf((_time - from) / (to - from), 0.0, 1.0))


func _put(canvas: CanvasItem, texture: String, place: Vector2, color := Color.WHITE) -> void:
	canvas.draw_texture(_get_texture(texture), place.round(), color)


func _get_texture(texture: String) -> Texture2D:
	return _textures[texture]


## They are loaded with the scene, so that nothing stops while it is seen.
func _enter_tree() -> void:
	for file in ResourceLoader.list_directory(FOLDER.get_base_dir()):
		if file.ends_with(".png"):
			_textures[file.get_basename()] = load(FOLDER % file.get_basename())
