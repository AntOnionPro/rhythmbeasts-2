class_name TreasureChest
extends Sprite2D
## A chest with coins. It shines from time to time, so that it can be found among the trees.

const SHEET := preload("res://assets/story/nohara/treasure.png")
const FRAME := Vector2(48, 48)
const EMPTY := 3
## Where the drawings of the locked one start.
const LOCKED_TOP := 96.0
const RUBY := Rect2(84, 51, 16, 14)
const GOLD: Array[Color] = [Color("fff4a8"), Color("fcd058"), Color("dc9c34")]
const SPARKS := 46
const GRAVITY := 190.0
const SPARK_TIME := 1.1
const LIGHT_TIME := 1.7
const TWINKLE_EVERY := 2.4

var id := ""
var coins := 0
var rubies := 0
var is_locked := false
var is_open := false

var _time := 0.0
## Seconds since it was opened. Before that, it is negative.
var _open_time := -1.0
var _rays := Node2D.new()
var _sparks := Node2D.new()


func _ready() -> void:
	texture = SHEET
	region_enabled = true
	centered = false
	offset = Vector2(-24, -45)
	is_open = Progress.is_chest_open(id)
	_show_frame(EMPTY if is_open else 0)
	_rays.show_behind_parent = true
	_rays.draw.connect(_draw_rays)
	_sparks.draw.connect(_draw_sparks)
	add_child(_rays)
	add_child(_sparks)


func _process(delta: float) -> void:
	_time += delta
	if _open_time >= 0.0:
		_open_time += delta
		_rays.queue_redraw()
		_sparks.queue_redraw()
	elif not is_open:
		_sparks.queue_redraw()


## It moves, but it does not open.
func shake() -> void:
	for i in 6:
		offset.x = -24.0 + (1.0 if i % 2 == 0 else -1.0)
		await _wait(0.05)
	offset.x = -24.0


## It shakes, and then the light and the coins come out.
func open() -> void:
	is_open = true
	await shake()
	_show_frame(1)
	await _wait(0.08)
	_show_frame(2)
	_open_time = 0.0


func empty() -> void:
	_show_frame(EMPTY)


func _show_frame(frame_index: int) -> void:
	region_rect = Rect2(Vector2(FRAME.x * frame_index, LOCKED_TOP if is_locked else 0.0), FRAME)


func _wait(seconds: float) -> void:
	var clock := create_tween()
	clock.tween_interval(seconds)
	await clock.finished


func _draw_rays() -> void:
	if _open_time < 0.0 or _open_time > LIGHT_TIME:
		return
	var strength := minf(_open_time * 8.0, 1.0) * (1.0 - _open_time / LIGHT_TIME)
	var middle := Vector2(0, -18)
	for i in 10:
		var angle := TAU * i / 10.0 + _open_time * 0.7
		var length := (52.0 if i % 2 == 0 else 36.0) * (0.6 + strength * 0.4)
		var ray: PackedVector2Array = [
			middle,
			middle + Vector2.from_angle(angle - 0.12) * length,
			middle + Vector2.from_angle(angle + 0.12) * length
		]
		_rays.draw_colored_polygon(ray, Color(1.0, 0.9, 0.5, strength * 0.55))
	_rays.draw_circle(middle, 20.0, Color(1.0, 0.95, 0.7, strength * 0.4))


func _draw_sparks() -> void:
	if _open_time < 0.0:
		_draw_twinkle(fmod(_time, TWINKLE_EVERY) / 0.5)
		return
	if rubies and _open_time < LIGHT_TIME:
		var rise := minf(_open_time * 2.0, 1.0)
		var ruby := Vector2(-8, -30.0 - ease(rise, 0.4) * 22.0).round()
		_sparks.draw_texture_rect_region(SHEET, Rect2(ruby, RUBY.size), RUBY)
	if _open_time > SPARK_TIME:
		return
	for i in SPARKS:
		# The same numbers each time, without keeping them.
		var away := Vector2(fmod(i * 0.618, 1.0), fmod(i * 0.414, 1.0))
		var speed := Vector2((away.x - 0.5) * 130.0, -60.0 - away.y * 90.0)
		var place := Vector2(0, -20) + speed * _open_time
		place.y += GRAVITY * _open_time * _open_time / 2.0
		var life := _open_time / (SPARK_TIME * (0.6 + away.x * 0.4))
		if life < 1.0:
			var side := 3.0 if life < 0.35 else 2.0 if life < 0.7 else 1.0
			_sparks.draw_rect(Rect2(place.round(), Vector2(side, side)), GOLD[i % GOLD.size()])


## A small star on its lock.
func _draw_twinkle(part: float) -> void:
	if part >= 1.0:
		return
	var reach := roundf(sin(part * PI) * 5.0)
	var middle := Vector2(8, -25)
	_sparks.draw_rect(Rect2(middle - Vector2(reach, 0), Vector2(reach * 2.0 + 1.0, 1)), GOLD[0])
	_sparks.draw_rect(Rect2(middle - Vector2(0, reach), Vector2(1, reach * 2.0 + 1.0)), GOLD[0])
	_sparks.draw_rect(Rect2(middle - Vector2.ONE, Vector2(3, 3)), Color.WHITE)
