class_name Townsperson
extends Sprite2D
## A panda seen from above. Its position is the place of its feet.

enum Look { DOWN, UP, SIDE }

const SHEET := preload("res://assets/story/nohara/people.png")
const SHADOW := Color(0.05, 0.1, 0.12, 0.32)
const FRAMES := 4
const LOOKS := 3
const STRIDE := 7.0
const ROWS := 19
## The last row is somebody planting.
const PLANTING := 18
const PLANTING_TIMES: Array[float] = [0.9, 1.1, 2.1, 2.6]
## Blinks and small moves start at another moment in each one.
const BREATH := 2.4

## Row of the sheet: Kim, the neighbor, the old one, the seller, the child and who plants.
@export var person := 0

var look := Look.DOWN
var is_flipped := false
var walked := 0.0
var is_walking := false
var is_planting := false

var _time := 0.0


func _ready() -> void:
	texture = SHEET
	hframes = FRAMES
	vframes = ROWS
	offset = Vector2(0, -21)
	_time = person * 0.7
	_update_frame()


func _process(delta: float) -> void:
	_time += delta
	_update_frame()


func _draw() -> void:
	# The base of the frame is not where the drawing starts.
	draw_set_transform(Vector2(0, 0), 0.0, Vector2(1.0, 0.36))
	draw_circle(Vector2.ZERO, 9.0, SHADOW)
	draw_set_transform(Vector2.ZERO)


func wait(seconds: float) -> void:
	_time += seconds


func turn_to(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		return
	if absf(direction.x) >= absf(direction.y):
		look = Look.SIDE
		is_flipped = direction.x < 0.0
	else:
		look = Look.DOWN if direction.y > 0.0 else Look.UP


## Says no without a word.
func shake_head() -> void:
	var before := look
	var flip := is_flipped
	for i in 5:
		look = Look.SIDE
		is_flipped = i % 2 == 0
		var clock := create_tween()
		clock.tween_interval(0.14)
		await clock.finished
	look = before
	is_flipped = flip


func _update_frame() -> void:
	if is_planting:
		var moment := fmod(_time, PLANTING_TIMES.back())
		var pose := PLANTING_TIMES.find_custom(func(end: float) -> bool: return moment < end)
		frame_coords = Vector2i(maxi(pose, 0), PLANTING)
		return
	var step := 0
	if is_walking:
		step = posmod(floori(walked / STRIDE), FRAMES)
	frame_coords = Vector2i(step, person * LOOKS + look)
	flip_h = is_flipped and look == Look.SIDE
	# Breathing, only when still.
	offset.y = -21.0
	if not is_walking and fmod(_time, BREATH) < BREATH / 2.0:
		offset.y = -20.0
