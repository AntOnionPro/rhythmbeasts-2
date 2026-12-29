class_name TurtleEffects
extends FighterEffects
## Water of the turtle, the bubble and the wave, and the cloud of its storm with its rain.

const BUBBLE_FRAMES := 3
const BUBBLE_STEPS := 7
const BURST_FRAMES := 3
## Steps in which a bubble and a wave grow and a wave ends.
const GROW_STEPS := 8.0
const WAVE_STEPS := 5
const CLOUD_STEPS := 14
const CLOUD_FADE := 20.0
## High enough to be over the bridges and under the bars.
const CLOUD_Y := 335.0
const CLOUD_BOTTOM := 80.0
const DROPS := 9
## Steps that a drop takes to fall, and until the last one starts.
const FALL_STEPS := 9.0
const FALL_DELAY := 9.0
const SPLASH_STEPS := 5.0
const WARNING := Color("c8f03a")
## Width of the edges of the warning.
const EDGE := 7.5

@export var water: WaterData

var _drops: Array[Sprite2D] = []
var _splashes: Array[Sprite2D] = []
var _warning := Rect2()
var _warning_alpha := 0.0

@onready var _bubble: Sprite2D = $Bubble
@onready var _wave: Sprite2D = $Wave
@onready var _cloud: Sprite2D = $Cloud


func _ready() -> void:
	_drops = _multiply($Drop as Sprite2D)
	_splashes = _multiply($Splash as Sprite2D)


func show_state(previous: FightState, current: FightState, index: int, weight: float) -> void:
	var before := previous.fighters[index].water
	var after := current.fighters[index].water
	_show_bubble(before, after, weight)
	_show_wave(before, after, weight)
	_show_storm(previous, current, index, weight)
	queue_redraw()


## Where the acid is about to fall, for who has to leave.
func _draw() -> void:
	if _warning_alpha <= 0.0:
		return
	draw_rect(_warning, Color(WARNING, _warning_alpha * 0.22))
	var edge := Rect2(_warning.position, Vector2(EDGE, _warning.size.y))
	draw_rect(edge, Color(WARNING, _warning_alpha * 0.6))
	edge.position.x = _warning.end.x - EDGE
	draw_rect(edge, Color(WARNING, _warning_alpha * 0.6))


func _get_sprites() -> Array[Sprite2D]:
	var sprites: Array[Sprite2D] = [_bubble, _wave, _cloud]
	return sprites + _drops + _splashes


func _multiply(first: Sprite2D) -> Array[Sprite2D]:
	var sprites: Array[Sprite2D] = [first]
	for i in DROPS - 1:
		var other: Sprite2D = first.duplicate()
		add_child(other)
		sprites.append(other)
	return sprites


func _show_bubble(before: WaterState, after: WaterState, weight: float) -> void:
	_bubble.visible = after.bubble_speed != 0 or after.burst_steps > 0
	if not _bubble.visible:
		return
	var from := before if before.bubble_speed else after
	var start := _to_pixels(from.bubble_x, from.bubble_y)
	_bubble.position = start.lerp(_to_pixels(after.bubble_x, after.bubble_y), weight)
	if after.bubble_speed:
		@warning_ignore("integer_division")
		_bubble.frame = after.bubble_steps / BUBBLE_STEPS % BUBBLE_FRAMES
		_grow(_bubble, 0.4 + 0.6 * minf(after.bubble_steps / GROW_STEPS, 1.0))
		return
	@warning_ignore("integer_division")
	var part := (after.burst_steps - 1) * BURST_FRAMES / WaterMove.BURST_STEPS
	_bubble.frame = BUBBLE_FRAMES + mini(part, BURST_FRAMES - 1)
	_grow(_bubble, 1.0)


func _show_wave(before: WaterState, after: WaterState, weight: float) -> void:
	_wave.visible = after.wave_speed != 0
	if not _wave.visible:
		return
	var from := before if before.wave_speed else after
	var start := _to_pixels(from.wave_x, from.wave_y)
	_wave.position = start.lerp(_to_pixels(after.wave_x, after.wave_y), weight)
	_wave.flip_h = after.wave_speed < 0
	@warning_ignore("integer_division")
	_wave.frame = after.wave_steps / WAVE_STEPS % _wave.hframes
	var pixels := absf(after.wave_speed) * after.wave_steps / FightSimulation.UNITS_PER_PIXEL
	var left := (water.wave_distance - pixels) / water.wave_size.x
	_grow(_wave, clampf(minf(0.3 + after.wave_steps / GROW_STEPS, 0.3 + left), 0.3, 1.0))


func _show_storm(previous: FightState, current: FightState, index: int, weight: float) -> void:
	var is_on := current.storm_owner == index
	_cloud.visible = is_on
	_warning_alpha = 0.0
	if not is_on:
		for i in DROPS:
			_drops[i].visible = false
			_splashes[i].visible = false
		return
	var from := previous if previous.storm_owner == index else current
	var x := lerpf(from.storm_x, current.storm_x, weight) / FightSimulation.UNITS_PER_PIXEL
	var arrival := minf(current.storm_steps / CLOUD_FADE, 1.0)
	_cloud.position = Vector2(x, CLOUD_Y - (1.0 - arrival) * 60.0)
	_cloud.modulate.a = arrival
	@warning_ignore("integer_division")
	_cloud.frame = current.storm_steps / CLOUD_STEPS % _cloud.hframes
	var width := float(AcidStorm.WIDTH) / FightSimulation.UNITS_PER_PIXEL
	if AcidStorm.is_locked(current) and not current.rain_steps:
		_warning_alpha = 0.65 + 0.35 * sin(current.storm_steps * 0.5)
		var top := CLOUD_Y + CLOUD_BOTTOM
		var floor_y := float(stage.floor_y)
		_warning = Rect2(x - width / 2.0, top, width, floor_y - top)
	for i in DROPS:
		_show_drop(i, x + width * ((i + 0.5) / DROPS - 0.5), current.rain_steps + weight)


## Each drop falls until the first floor that it finds.
func _show_drop(i: int, x: float, step: float) -> void:
	# They do not fall in order.
	var fallen := step - float(i * 4 % DROPS) / DROPS * FALL_DELAY
	var is_raining := step >= 1.0 and fallen > 0.0
	var top := CLOUD_Y + CLOUD_BOTTOM - 20.0
	var units := FightSimulation.UNITS_PER_PIXEL
	var bottom := float(stage.get_floor_y(roundi(x * units), roundi(top * units))) / units
	var y := lerpf(top, stage.floor_y, fallen / FALL_STEPS)
	_drops[i].visible = is_raining and y < bottom
	_drops[i].position = Vector2(x, y)
	var landed := fallen - (bottom - top) / (stage.floor_y - top) * FALL_STEPS
	var frame := floori(landed / SPLASH_STEPS)
	_splashes[i].visible = is_raining and landed >= 0.0 and frame < _splashes[i].hframes
	_splashes[i].position = Vector2(x, bottom)
	if _splashes[i].visible:
		_splashes[i].frame = frame


## The size of a sprite changes with its style.
func _grow(sprite: Sprite2D, size: float) -> void:
	var is_painted := sprite.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var full := StageView.PIXEL_SIZE / (ArtStyle.DETAIL if is_painted else 1.0)
	sprite.scale = Vector2.ONE * full * size


func _to_pixels(x: int, y: int) -> Vector2:
	return Vector2(x, y) / FightSimulation.UNITS_PER_PIXEL
