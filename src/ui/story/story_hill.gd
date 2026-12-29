class_name StoryHill
extends Control
## Between the lands and the name of the game: the four beasts come to the sword of the park, in
## the storm, and a lightning turns it on. Then the camera goes up to the sky.

## When each lightning falls, how long its light lasts and how strong it is. The first one falls
## in the strongest moment of the song, and the last one, in the sword.
const FLASHES: Array[Vector3] = [
	Vector3(43.42, 0.62, 0.9), Vector3(44.95, 0.45, 0.7), Vector3(46.45, 0.8, 1.0)
]
const STRIKE_TIME := 46.45
const STRIKE_LENGTH := 0.42
const STRIKE_TOP := -40.0
const BOLT_LENGTH := 0.32
const RISE_TIME := 47.75
const RISE_END := 49.3
const RISE_DEPTH := 440.0
## They arrive walking during this time, from this far.
const WALK_START := 41.8
const WALK_TIME := 3.0
const WALK_WAY := 150.0
## After the strike they take the pose of their special move.
const POSE_TIME := STRIKE_TIME + 0.18
const FRAME_SIZE := Vector2(112, 96)
const FRAME_COLUMNS := 8
const SCALE := 2.0
const SKY_FLASH := Color("d1e6ff")
const DARK_SKY := 0.34
const SKY := preload("res://assets/story/intro/storm_sky.png")
const BOLTS: Array[Texture2D] = [
	preload("res://assets/story/intro/bolt_1.png"), preload("res://assets/story/intro/bolt_0.png")
]
const BOLT_PLACES: Array[float] = [330.0, 40.0]
const PHOENIX: Array[Texture2D] = [
	preload("res://assets/story/intro/phoenix_dark.png"),
	preload("res://assets/story/intro/phoenix_lit.png"),
]
const HILL: Array[Texture2D] = [
	preload("res://assets/story/intro/hill_dark.png"),
	preload("res://assets/story/intro/hill_lit.png"),
]
const SWORD: Array[Texture2D] = [
	preload("res://assets/story/intro/sword_dark.png"),
	preload("res://assets/story/intro/sword_lit.png"),
]
const EAGLE := preload("res://assets/characters/eagle/eagle.png")
const WOLF := preload("res://assets/characters/wolf/wolf.png")
const PANDA := preload("res://assets/characters/panda/panda.png")
const PIG := preload("res://assets/characters/pig/pig.png")

var _time := 0.0

@onready var _glow: TextureRect = %SwordGlow
@onready var _strike: TextureRect = %SwordStrike
@onready var _beasts: Control = %HillBeasts
@onready var _scenery: Control = %HillScenery


func _ready() -> void:
	_scenery.draw.connect(_draw_scenery)
	_beasts.draw.connect(_draw_beasts)


func show_time(time: float) -> void:
	_time = time
	visible = time >= StoryIntro.HILL_TIME and time < StoryIntro.TITLE_TIME
	if not visible:
		return
	var depth := _get_depth()
	var glow := get_glow(time)
	_glow.position.y = roundf(depth)
	_glow.modulate.a = glow
	var struck := (time - STRIKE_TIME) / STRIKE_LENGTH
	_strike.visible = struck >= 0.0 and struck < 1.0
	_strike.position.y = roundf(depth) + STRIKE_TOP
	_strike.modulate.a = 1.0 - struck * struck
	(_beasts.material as ShaderMaterial).set_shader_parameter("light", maxf(get_flash(time), glow))
	_scenery.queue_redraw()
	_beasts.queue_redraw()


## Light of the lightnings, from 0 to 1. Each one blinks once before it goes out.
static func get_flash(time: float) -> float:
	var light := 0.0
	for flash in FLASHES:
		var way := (time - flash.x) / flash.y
		if way >= 0.0 and way < 1.0:
			var left := 0.45 if way > 0.16 and way < 0.26 else pow(1.0 - way, 1.3)
			light = maxf(light, flash.z * left)
	return light


## Light of the sword, that stays on since the strike.
static func get_glow(time: float) -> float:
	return smoothstep(0.0, 0.25, time - STRIKE_TIME) * (0.62 + 0.08 * sin(time * 9.0))


static func _get_ground(x: float) -> float:
	var side := pow(absf(x - 320.0) / 320.0, 1.7)
	return 256.0 + 42.0 * side + 2.5 * sin(x / 23.0) + 1.5 * sin(x / 9.0)


func _get_rise() -> float:
	return pow(smoothstep(RISE_TIME, RISE_END, _time), 1.15)


## How much lower everything is seen.
func _get_depth() -> float:
	var arrived := smoothstep(0.0, 3.5, _time - StoryIntro.HILL_TIME)
	return _get_rise() * RISE_DEPTH + (1.0 - arrived) * 12.0


func _draw_scenery() -> void:
	var flash := get_flash(_time)
	var glow := get_glow(_time)
	var sky := 1.0 - DARK_SKY * (1.0 - _get_rise()) * (1.0 - flash * 0.8)
	_scenery.draw_texture(SKY, Vector2(-160, 0), Color(sky, sky, sky))
	for i in BOLTS.size():
		var way := (_time - FLASHES[i].x) / BOLT_LENGTH
		if way >= 0.0 and way < 1.0:
			var light := Color(1, 1, 1, 1.0 - way * way)
			_scenery.draw_texture(BOLTS[i], Vector2(BOLT_PLACES[i], 0), light)
	StoryStorm.draw_clouds(_scenery, _time - StoryIntro.TITLE_TIME, Vector2.ZERO)
	var strength := 0.4 * flash * Settings.get_flash_strength()
	_scenery.draw_rect(Rect2(Vector2.ZERO, size), Color(SKY_FLASH, strength))
	var depth := _get_depth()
	_draw_lit(PHOENIX, depth * 0.94, maxf(flash * 0.85, glow * 0.42))
	_draw_lit(HILL, depth, maxf(flash * 0.8, glow * 0.5))
	_draw_lit(SWORD, depth, maxf(flash, glow * 1.25))


func _draw_lit(textures: Array[Texture2D], y: float, light: float) -> void:
	var place := Vector2(0, roundf(y))
	_scenery.draw_texture(textures[0], place)
	_scenery.draw_texture(textures[1], place, Color(1, 1, 1, minf(light, 1.0)))


func _draw_beasts() -> void:
	# From the back to the front, with the pixel of the drawing where it stands.
	_draw_beast(EAGLE, 3, 546.0, Vector2(55.5, 90), [62, 63])
	_draw_beast(WOLF, 0, 92.0, Vector2(55, 89), [56, 56])
	_draw_beast(PANDA, 2, 434.0, Vector2(58.5, 89), [35, 36])
	_draw_beast(PIG, 1, 204.0, Vector2(59, 90), [62, 63])


func _draw_beast(
	texture: Texture2D, index: int, end: float, foot: Vector2, pose: Array[int]
) -> void:
	# The ones of the right look to the left.
	var side := -1.0 if end > 320.0 else 1.0
	var start := WALK_START + index % 2 * 0.12
	var left := 1.0 - smoothstep(0.0, WALK_TIME, _time - start)
	var frame := FighterFrames.IDLE + int(_time * 4.0 + index) % FighterFrames.IDLE_COUNT
	if _time >= POSE_TIME:
		frame = pose[int(_time * 7.0) % pose.size()]
	elif left > 0.004:
		frame = FighterFrames.WALK + int(_time * 9.0 + index * 3) % FighterFrames.STEP_COUNT
	var x := end - side * left * WALK_WAY
	var y := _get_ground(x) + 5.0 + _get_depth() * 1.12
	var cell := Vector2(frame % FRAME_COLUMNS, floorf(float(frame) / FRAME_COLUMNS))
	_beasts.draw_set_transform(Vector2(x, y).round(), 0.0, Vector2(side, 1.0) * SCALE)
	var part := Rect2(cell * FRAME_SIZE, FRAME_SIZE)
	_beasts.draw_texture_rect_region(texture, Rect2(-foot, FRAME_SIZE), part)
