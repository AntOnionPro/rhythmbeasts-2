class_name StyleDrops
extends Node2D
## What each style splashes: squares of pixel art, drops of paint, confetti or jelly.

const DROP := preload("res://assets/styles/drop.png")
const JELLY_DROP := preload("res://assets/styles/jelly_drop.png")
const JELLY_BUBBLE := preload("res://assets/styles/jelly_bubble.png")
const PIXEL := 3.75
const GRAVITY := 900.0
const DRAG := 1.5
## The confetti falls slowly and swings.
const CONFETTI_GRAVITY := 420.0
const CONFETTI_FALL := 150.0
const CONFETTI_SWING := 500.0
const SPREAD := Vector2(60, 55)
const MAX_DROPS := 400

var _drops: Array[Drop] = []


class Drop:
	var kind: ArtStyle.Kind
	var place: Vector2
	var speed: Vector2
	var color: Color
	var size: float
	var life: float
	var age := 0.0
	var angle := randf() * TAU
	var spin := randf_range(-7.0, 7.0)


## [param amount] is how many with the normal strength.
func splash(place: Vector2, amount: float, character: CharacterData, power := 1.0) -> void:
	amount *= ArtStyle.DROP_AMOUNTS[Settings.style_strength]
	if not Settings.has_styles or not character.drop_colors:
		return
	# What is left over is the chance of one more.
	var count := floori(amount) + int(randf() < fposmod(amount, 1.0))
	for i in mini(count, MAX_DROPS - _drops.size()):
		_drops.append(_create_drop(place, character, power))


func _create_drop(place: Vector2, character: CharacterData, power: float) -> Drop:
	var drop := Drop.new()
	drop.kind = character.art_style as ArtStyle.Kind
	drop.place = place + Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * SPREAD
	drop.speed = Vector2(randf_range(-260.0, 260.0), randf_range(-420.0, -40.0)) * power
	drop.color = character.drop_colors[randi() % character.drop_colors.size()]
	drop.life = randf_range(0.45, 1.0)
	match drop.kind:
		ArtStyle.Kind.PIXEL:
			drop.size = randi_range(1, 3)
		ArtStyle.Kind.WATERCOLOR:
			drop.size = absf(randfn(0.0, 11.0)) + 5.0
		ArtStyle.Kind.FLAT:
			drop.size = randf_range(6.0, 13.0)
			drop.life = randf_range(0.7, 1.5)
		ArtStyle.Kind.JELLY:
			drop.size = absf(randfn(0.0, 10.0)) + 11.0
	return drop


func _process(delta: float) -> void:
	if not _drops:
		return
	for drop in _drops:
		_move(drop, delta)
	_drops = _drops.filter(func(drop: Drop) -> bool: return drop.age < drop.life)
	queue_redraw()


func _move(drop: Drop, delta: float) -> void:
	drop.age += delta
	drop.angle += drop.spin * delta
	drop.speed.x *= maxf(1.0 - DRAG * delta, 0.0)
	if drop.kind == ArtStyle.Kind.FLAT:
		drop.speed.y = minf(drop.speed.y + CONFETTI_GRAVITY * delta, CONFETTI_FALL)
		drop.speed.x += sin(drop.angle + drop.age * 7.0) * CONFETTI_SWING * delta
	else:
		drop.speed.y += GRAVITY * delta
	drop.place += drop.speed * delta


func _draw() -> void:
	for drop in _drops:
		var left := 1.0 - drop.age / drop.life
		match drop.kind:
			ArtStyle.Kind.PIXEL:
				var side := maxf(ceilf(drop.size * left), 1.0) * PIXEL
				draw_rect(Rect2(drop.place.snappedf(PIXEL), Vector2.ONE * side), drop.color)
			ArtStyle.Kind.WATERCOLOR:
				var radius := Vector2.ONE * drop.size * (1.25 - 0.5 * left)
				var area := Rect2(drop.place - radius, radius * 2.0)
				draw_texture_rect(DROP, area, false, Color(drop.color, minf(left * 2.0, 1.0)))
			ArtStyle.Kind.FLAT:
				_draw_confetti(drop, minf(left * 3.0, 1.0))
			ArtStyle.Kind.JELLY:
				_draw_jelly(drop, minf(left * 3.0, 1.0))
	draw_set_transform(Vector2.ZERO)


## Half of them are bubbles. The drops point to where they come from.
func _draw_jelly(drop: Drop, growth: float) -> void:
	var half := Vector2.ONE * drop.size * growth
	var is_bubble := drop.spin > 0.0
	draw_set_transform(drop.place, 0.0 if is_bubble else drop.speed.angle() - PI / 2.0)
	var art := JELLY_BUBBLE if is_bubble else JELLY_DROP
	draw_texture_rect(art, Rect2(-half, half * 2.0), false, drop.color)
	draw_set_transform(Vector2.ZERO)


## It turns in the air, so it is seen narrower at times.
func _draw_confetti(drop: Drop, growth: float) -> void:
	var half := Vector2(1.0, 0.55) * drop.size * growth
	var turn := absf(cos(drop.age * 6.0 + drop.spin)) * 0.8 + 0.2
	draw_set_transform(drop.place, drop.angle, Vector2(1.0, turn))
	draw_rect(Rect2(-half, half * 2.0), drop.color)
	draw_set_transform(Vector2.ZERO)
