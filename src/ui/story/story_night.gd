class_name StoryNight
extends Control
## Start of the introduction: a heart beats in the dark and paints the sky, and its stars form
## the four beasts. Everything depends only on the time, in pixels of the art.

const BEAT_TIME := 60.0 / 70.0
const FIRST_BEAT := 10.5 - 12.0 * BEAT_TIME
## Beats that take the painting farther, and how much each one.
const WAVES: Array[int] = [3, 4, 5]
const WAVE_REACH := 190.0
const WAVE_TIME := 0.75
## Beat in which each beast lights up.
const WOLF_BEAT := 7
const PIG_BEAT := 8
const EAGLE_BEAT := 9
const PANDA_BEAT := 10
const STROKES := 11500
const STROKE_PARTS := 6
const MIDDLE := Vector2(320, 180)
const STARS := preload("res://data/story/night_stars.tres")
## One drawing for each size, from the smallest one.
const STAR := preload("res://assets/story/intro/stars.png")
const STAR_SIZE := 19.0
const BIGGEST_STAR := 8
const LOOSE_COLOR := Color("fffadc")
const WOLF_COLOR := Color("cddeff")
const PIG_COLOR := Color("ffced6")
const EAGLE_COLOR := Color("ffe8b0")
const PANDA_COLOR := Color("e2fae8")
## Brightness of the stars of a beast, by their size.
const SHINE: Array[float] = [0.8, 0.8, 0.9, 0.95]
## Before its beat a few stars of the beast are already seen.
const EARLY_TIME := 1.5
const EARLY_LIGHT := 0.45

var _time := 0.0
var _reach: Image

@onready var _viewport: SubViewport = %NightViewport
@onready var _ground: ShaderMaterial = %NightGround.material
@onready var _strokes: MultiMeshInstance2D = %NightStrokes
@onready var _paint: ShaderMaterial = _strokes.material
@onready var _stars: Control = %NightStars


func _ready() -> void:
	(%NightPainting as TextureRect).texture = _viewport.get_texture()
	_strokes.multimesh = _create_strokes()
	_reach = (_ground.get_shader_parameter("reach") as Texture2D).get_image()
	_stars.draw.connect(_draw_stars)


func show_time(time: float) -> void:
	_time = time
	visible = time < StoryIntro.FLIGHT_TIME
	_viewport.render_target_update_mode = (
		SubViewport.UPDATE_ALWAYS if visible else SubViewport.UPDATE_DISABLED
	)
	if not visible:
		return
	var pulse := get_pulse(time)
	var front := get_front(time)
	_ground.set_shader_parameter("front", front)
	_ground.set_shader_parameter("heart", _get_heart(pulse))
	_paint.set_shader_parameter("time", time)
	_paint.set_shader_parameter("front", front)
	_paint.set_shader_parameter("pulse", pulse)
	_stars.queue_redraw()


static func get_beat_time(beat: int) -> float:
	return FIRST_BEAT + beat * BEAT_TIME


## Returns 1.0 in each beat, and then it goes out.
static func get_pulse(time: float) -> float:
	if time < FIRST_BEAT:
		return 0.0
	return exp(-fmod(time - FIRST_BEAT, BEAT_TIME) * 5.0)


## Returns how far the sky is painted, in pixels.
static func get_front(time: float) -> float:
	var front := 0.0
	for beat in WAVES:
		var start := get_beat_time(beat)
		front += WAVE_REACH * smoothstep(start, start + WAVE_TIME, time)
	return front


## The first star goes out when the painting starts.
func _get_heart(pulse: float) -> float:
	var start := get_beat_time(WAVES[0])
	return pulse * (1.0 - clampf((_time - start) / 0.6, 0.0, 1.0))


## Each one is a strip that the shader puts in its place.
func _create_strokes() -> MultiMesh:
	var points := PackedVector2Array()
	for i in STROKE_PARTS + 1:
		for side: float in [-1.0, 1.0]:
			points.append(Vector2(float(i) / STROKE_PARTS, side))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(
		Mesh.PRIMITIVE_TRIANGLE_STRIP, arrays, [], {}, Mesh.ARRAY_FLAG_USE_2D_VERTICES
	)
	var strokes := MultiMesh.new()
	strokes.mesh = mesh
	strokes.instance_count = STROKES
	strokes.custom_aabb = AABB(Vector3.ZERO, Vector3(640, 360, 1))
	for i in STROKES:
		strokes.set_instance_transform_2d(i, Transform2D.IDENTITY)
	return strokes


func _draw_stars() -> void:
	var front := get_front(_time)
	if front > 0.0:
		for star in STARS.loose:
			if _get_reach(star) < front:
				var twinkle := 0.7 + 0.3 * sin(_time * (1.5 + star.w * 4.0) + star.x)
				_draw_star(Vector2(star.x, star.y), int(star.z), LOOSE_COLOR, star.w * twinkle)
	_draw_beast(STARS.wolf, WOLF_BEAT, WOLF_COLOR)
	_draw_beast(STARS.pig, PIG_BEAT, PIG_COLOR)
	_draw_beast(STARS.eagle, EAGLE_BEAT, EAGLE_COLOR)
	_draw_beast(STARS.panda, PANDA_BEAT, PANDA_COLOR)
	var heart := _get_heart(get_pulse(_time))
	if heart > 0.02:
		_draw_star(MIDDLE, 3 + int(5.0 * heart), LOOSE_COLOR, 0.35 + heart)


func _get_reach(star: Vector4) -> float:
	return _reach.get_pixel(int(star.x) + 20, int(star.y) + 20).r * 700.0


func _draw_beast(stars: PackedVector4Array, beat: int, color: Color) -> void:
	var time := _time - get_beat_time(beat)
	if time < -EARLY_TIME:
		return
	var pulse := get_pulse(_time) if time >= 0.0 else 0.0
	for i in stars.size():
		var star := stars[i]
		var size := int(star.z)
		var light := 0.0
		if size > 1:
			light = clampf((time + EARLY_TIME - star.w) * 2.0, 0.0, 1.0) * EARLY_LIGHT
		if time > 0.0:
			light = maxf(light, clampf((time - star.w * 0.45) * 5.0, 0.0, 1.0))
		if light <= 0.0:
			continue
		var twinkle := 0.86 + 0.14 * sin(_time * (2.0 + 3.0 * star.w) + i)
		light *= twinkle * SHINE[size] * 0.8 + 0.2 * pulse
		var shown := size + 1 if size and pulse > 0.5 else size
		var tone := color if size < 3 else color.lerp(Color.WHITE, 0.5)
		_draw_star(Vector2(star.x, star.y), shown, tone, light)


func _draw_star(place: Vector2, size: int, color: Color, light: float) -> void:
	var part := Rect2(mini(size, BIGGEST_STAR) * STAR_SIZE, 0, STAR_SIZE, STAR_SIZE)
	var corner := place.round() - Vector2.ONE * floorf(STAR_SIZE / 2.0)
	var tone := Color(color, clampf(light, 0.0, 1.0))
	_stars.draw_texture_rect_region(STAR, Rect2(corner, part.size), part, tone)
