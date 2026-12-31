class_name LaunchEffects
extends Node2D
## Sparks of the hits, dust of who flies and the threads of who is swallowed. It is drawn over the
## lens, in pixels of the art.

const LIGHT := Color("fffdf4")
const FIRE := Color("ff7cc8")
const GRAY := Color("b4aec0")
const SHIELD := Color("8fd8ff")
const DARK := Color("0c0916")
const HIT_TIME := 0.28
const LAUNCH_TIME := 0.42
const OUT_TIME := 0.8
const PUFF_TIME := 0.5
const SWALLOW_TIME := 1.7
const GOLDEN_ANGLE := 2.399
const FRAME := Vector2(112, 96)
## Where a swallowed fighter goes, from the hole.
const SWALLOW := Vector2(10, 74)
## It is swallowed from inside the screen, to see it.
const SEEN_AREA := Rect2(46, 56, 548, 184)


class Burst:
	var at: Vector2
	var age := 0.0
	var time: float
	var reach: float
	var count: int
	var color: Color


class Swallowed:
	var sheet: Texture2D
	var part: Rect2
	var at: Vector2
	var age := 0.0
	var is_flipped: bool


var _bursts: Array[Burst] = []
var _swallowed: Array[Swallowed] = []


func clear() -> void:
	_bursts.clear()
	_swallowed.clear()


func add_hit(at: Vector2, is_weak: bool) -> void:
	_add(at, HIT_TIME, 16.0 if is_weak else 26.0, 6 if is_weak else 12, GRAY if is_weak else FIRE)


func add_block(at: Vector2) -> void:
	_add(at, HIT_TIME, 20.0, 8, SHIELD)


func add_launch(at: Vector2) -> void:
	_add(at, LAUNCH_TIME, 64.0, 26, FIRE)


func add_puff(at: Vector2) -> void:
	_add(at, PUFF_TIME, 7.0, 4, GRAY)


## [param at] is the place where it left the stage.
func swallow(sprite: Sprite2D, at: Vector2, is_flipped: bool) -> void:
	var one := Swallowed.new()
	one.sheet = sprite.texture
	var size := one.sheet.get_size() / Vector2(sprite.hframes, sprite.vframes)
	one.part = Rect2(Vector2(sprite.frame_coords) * size, size)
	one.at = at.clamp(SEEN_AREA.position, SEEN_AREA.end)
	one.is_flipped = is_flipped
	_swallowed.append(one)
	_add(one.at, OUT_TIME, 120.0, 46, FIRE)


func advance(delta: float) -> void:
	for burst in _bursts:
		burst.age += delta / burst.time
	for one in _swallowed:
		one.age += delta / SWALLOW_TIME
	_bursts = _bursts.filter(func(burst: Burst) -> bool: return burst.age < 1.0)
	_swallowed = _swallowed.filter(func(one: Swallowed) -> bool: return one.age < 1.0)
	queue_redraw()


func _add(at: Vector2, time: float, reach: float, count: int, color: Color) -> void:
	var burst := Burst.new()
	burst.at = at
	burst.time = time
	burst.reach = reach
	burst.count = count
	burst.color = color
	_bursts.append(burst)


func _draw() -> void:
	for one in _swallowed:
		var pixel := one.part.size.x / FRAME.x
		var corner := one.at - FRAME / 2.0
		var target := BlackHoleLens.HOLE + SWALLOW
		Threads.draw(self, one.sheet, one.part, corner, one.age, target, one.is_flipped, pixel)
	for burst in _bursts:
		_draw_burst(burst)


func _draw_burst(burst: Burst) -> void:
	var gone := 1.0 - pow(1.0 - burst.age, 2.5)
	var size := 4.0 if burst.age < 0.3 else 3.0 if burst.age < 0.55 else 2.0
	if burst.age > 0.8:
		size = 1.0
	for i in burst.count:
		var way := Vector2.from_angle(i * GOLDEN_ANGLE)
		var distance := 4.0 + gone * burst.reach * (0.4 + 0.6 * Threads.get_noise(i, 7))
		var chip := Rect2((burst.at + way * distance).round(), Vector2.ONE * size)
		draw_rect(chip.grow(1.0), Color(DARK, 0.7))
		draw_rect(chip, LIGHT if i % 2 else burst.color)
