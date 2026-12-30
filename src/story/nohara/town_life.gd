class_name TownLife
extends Node2D
## Everything small that moves in the town: the footprints and the fish below, and the petals, the
## smoke, the butterflies and the birds above. Its units are pixels of the town.

enum Ground { GRASS, STONE, PETALS, WOOD }

const PINK: Array[Color] = [Color("fff0f4"), Color("fcd0e0"), Color("f49cc0")]
const GREEN: Array[Color] = [Color("b8f09c"), Color("6cc46c"), Color("3c9458")]
const INK := Color("1c1830")
## How long a footprint can be seen.
const PRINT_TIME := 2.0
const STEP := 9.0
const PRINT_ALPHA: Dictionary[Ground, float] = {
	Ground.GRASS: 0.42, Ground.STONE: 0.2, Ground.PETALS: 0.34, Ground.WOOD: 0.18
}
const LEAF_COUNT := 90
const LEAF_TIME := 5.0
## What is far from the camera does not lose leaves.
const NEAR := Vector2(420, 280)
## From the base of a house to the top of its chimney, by the part of the sheet.
const CHIMNEYS: Dictionary[int, Vector2] = {
	0: Vector2(-22, -112), 2: Vector2(23, -105), 3: Vector2(-7, -103), 5: Vector2(18, -107)
}
const PUFFS := 7
const PUFF_TIME := 3.5
const POND := Vector2(1345, 1190)
const FISH: Array[Color] = [Color("f08040"), Color("f4f0e8"), Color("e85848"), Color("f0b050")]
const BUTTERFLIES: Array[Vector2] = [
	Vector2(690, 940),
	Vector2(880, 1210),
	Vector2(1240, 860),
	Vector2(1510, 1300),
	Vector2(1920, 880),
	Vector2(2060, 1240),
	Vector2(560, 1060),
	Vector2(1130, 780),
	Vector2(760, 620),
	Vector2(1700, 680)
]
const WINGS: Array[Color] = [Color("fff0a0"), Color("f8f8ff"), Color("f8a0c8"), Color("a0c8f8")]
const FLOCKS: Array[Vector2] = [
	Vector2(690, 1150),
	Vector2(1240, 1010),
	Vector2(1600, 1210),
	Vector2(1960, 1080),
	Vector2(1180, 1500),
	Vector2(480, 1030),
	Vector2(940, 640)
]
const FLOCK := 4
const SCARE_DISTANCE := 58.0
const BIRD_REST := 14.0

var town: NoharaTown

var _time := 0.0
var _over := Node2D.new()
var _ground := NoharaLayout.WALK.get_image()
var _prints: Array[Dictionary] = []
var _next_step := STEP
var _side := 1.0
var _last_place := Vector2.INF
## Where each leaf is born, how old it is, and which one it is.
var _leaves: Array[Dictionary] = []
var _kicked: Array[Dictionary] = []
var _near_trees: Array[Vector3] = []
var _look_again := 0.0
## Seconds since each flock flew away, or -1.
var _flights: Array[float] = []


func _ready() -> void:
	_over.draw.connect(_draw_over)
	_over.z_index = 1
	add_child(_over)
	for flock in FLOCKS:
		_flights.append(-1.0)
	for i in LEAF_COUNT:
		_leaves.append(
			{"age": randf() * -LEAF_TIME, "from": Vector2.INF, "seed": randf(), "kind": 0}
		)


func _process(delta: float) -> void:
	_time += delta
	_follow_steps()
	_look_again -= delta
	if _look_again <= 0.0:
		_look_again = 0.4
		_find_trees()
	for leaf in _leaves:
		leaf.age += delta
		if leaf.age > LEAF_TIME:
			_grow(leaf)
	for list: Array[Dictionary] in [_prints, _kicked]:
		for one in list:
			one.age += delta
	while _prints and _prints[0].age > PRINT_TIME:
		_prints.pop_front()
	while _kicked and _kicked[0].age > 0.7:
		_kicked.pop_front()
	_scare_birds(delta)
	queue_redraw()
	_over.queue_redraw()


func get_ground(place: Vector2) -> Ground:
	var cell := Vector2i(place / NoharaLayout.WALK_CELL)
	if not Rect2i(Vector2i.ZERO, _ground.get_size()).has_point(cell):
		return Ground.GRASS
	return roundi(_ground.get_pixelv(cell).r * 255.0 / 60.0) as Ground


func count_prints() -> int:
	return _prints.size()


func _follow_steps() -> void:
	var place := town.kim.position
	if not town.kim.visible or place.distance_to(_last_place) > 40.0:
		_last_place = place
		return
	var way := place - _last_place
	_last_place = place
	_next_step -= way.length()
	if _next_step > 0.0 or way == Vector2.ZERO:
		return
	_next_step = STEP
	_side = -_side
	var across := way.normalized().orthogonal() * 3.0 * _side
	across.y *= 0.6
	var ground := get_ground(place)
	_prints.append({"place": (place + across).round(), "way": way, "age": 0.0, "ground": ground})
	if ground == Ground.PETALS:
		for i in 3:
			var push := (
				Vector2(randf_range(-26, 26), randf_range(-34, -14)) - way.normalized() * 10.0
			)
			_kicked.append({"place": place, "push": push, "age": 0.0})


func _find_trees() -> void:
	_near_trees.clear()
	var middle := NoharaTown.VIEW / 2.0 - town.position
	for tree in NoharaLayout.MAP.trees:
		var away := Vector2(tree.x, tree.y - 60.0) - middle
		if absf(away.x) > NEAR.x or absf(away.y) > NEAR.y or int(tree.z) == NoharaLayout.BUSH:
			continue
		_near_trees.append(tree)
		# The cherry trees lose many more.
		if int(tree.z) < NoharaLayout.BAMBOO_KIND:
			for i in 6:
				_near_trees.append(tree)


func _grow(leaf: Dictionary) -> void:
	leaf.age = randf() * -1.5
	if _near_trees.is_empty():
		leaf.from = Vector2.INF
		return
	var tree: Vector3 = _near_trees.pick_random()
	leaf.kind = 0 if int(tree.z) < NoharaLayout.BAMBOO_KIND else 1
	leaf.from = Vector2(tree.x + randf_range(-38, 38), tree.y + randf_range(-12, 16))
	leaf.seed = randf()


func _scare_birds(delta: float) -> void:
	for i in FLOCKS.size():
		if _flights[i] >= 0.0:
			_flights[i] += delta
			if _flights[i] > BIRD_REST and FLOCKS[i].distance_to(town.kim.position) > 420.0:
				_flights[i] = -1.0
		elif town.kim.visible and FLOCKS[i].distance_to(town.kim.position) < SCARE_DISTANCE:
			_flights[i] = 0.0


func _draw() -> void:
	for one in _prints:
		var left: float = 1.0 - one.age / PRINT_TIME
		var way: Vector2 = one.way
		var is_side := absf(way.x) > absf(way.y)
		var size := Vector2(4, 2) if is_side else Vector2(3, 3)
		var color := Color(0.09, 0.2, 0.18, PRINT_ALPHA[one.ground] * minf(left * 1.8, 1.0))
		var place: Vector2 = one.place
		draw_rect(Rect2(place - Vector2(2, 1), size), color)
		# The toes, in front.
		var toe := place + (way.normalized() * 3.0).round()
		draw_rect(Rect2(toe - Vector2(1, 0), Vector2(1, 1)), color)
		draw_rect(Rect2(toe + Vector2(1, 0), Vector2(1, 1)), color)
	for i in 6:
		_draw_fish(i)


func _draw_fish(i: int) -> void:
	var speed := 0.22 + i * 0.03
	var turn := _time * speed * (1.0 if i % 2 else -1.0) + i * 1.3
	var reach := Vector2(48.0 + i * 5.0, 20.0 + i * 3.0)
	var place := (POND + Vector2(cos(turn), sin(turn * 1.0)) * reach).round()
	var way := 1.0 if (-sin(turn) * (1.0 if i % 2 else -1.0)) > 0.0 else -1.0
	var tail := roundf(sin(_time * 7.0 + i))
	draw_rect(Rect2(place + Vector2(-3, 2), Vector2(7, 2)), Color(0.08, 0.2, 0.36, 0.35))
	draw_rect(Rect2(place + Vector2(-3, -1), Vector2(6, 2)), FISH[i % FISH.size()])
	draw_rect(Rect2(place + Vector2(way * 3.0 - 0.5, -1), Vector2(1, 1)), FISH[1])
	var end := place + Vector2(-way * 4.0 - 1.0, -1 + tail)
	draw_rect(Rect2(end, Vector2(2, 2)), FISH[i % FISH.size()])


func _draw_over() -> void:
	_draw_smoke()
	for leaf in _leaves:
		_draw_leaf(leaf)
	for one in _kicked:
		var place: Vector2 = one.place + one.push * one.age + Vector2(0, 60.0 * one.age * one.age)
		var color := PINK[floori(absf(one.push.x)) % PINK.size()]
		color.a = 1.0 - one.age / 0.7
		_over.draw_rect(Rect2(place.round(), Vector2(2, 1)), color)
	for i in BUTTERFLIES.size():
		var turn := _time * 0.5 + i * 2.1
		var away := Vector2(sin(turn) * 34.0 + sin(turn * 2.7) * 12.0, cos(turn * 1.3) * 20.0)
		var place := (BUTTERFLIES[i] + away + Vector2(0, sin(_time * 5.0 + i) * 3.0)).round()
		var width := 2.0 if fmod(_time * 9.0 + i, 2.0) < 1.0 else 1.0
		_over.draw_rect(
			Rect2(place - Vector2(width, 1), Vector2(width, 2)), WINGS[i % WINGS.size()]
		)
		_over.draw_rect(Rect2(place + Vector2(1, -1), Vector2(width, 2)), WINGS[i % WINGS.size()])
		_over.draw_rect(Rect2(place - Vector2(0, 1), Vector2(1, 3)), INK)
	for i in FLOCKS.size():
		for bird in FLOCK:
			_draw_bird(i, bird)


func _draw_leaf(leaf: Dictionary) -> void:
	var age: float = leaf.age
	var ground: Vector2 = leaf.from
	if age < 0.0 or ground == Vector2.INF:
		return
	# It falls from the crown, stays on the ground for a moment and fades.
	var fall := minf(age / 3.4, 1.0)
	var luck: float = leaf.seed
	var height := (1.0 - fall) * (62.0 + luck * 24.0)
	var swing := sin(age * 2.4 + luck * TAU) * 9.0 * (1.0 - fall * fall)
	var place := (ground + Vector2(swing - fall * 16.0, -height)).round()
	var colors := PINK if leaf.kind == 0 else GREEN
	var color := colors[floori(luck * 29.0) % colors.size()]
	color.a = clampf((LEAF_TIME - age) / 1.0, 0.0, 1.0)
	var is_turned := fall < 1.0 and sin(age * 5.0 + luck * 9.0) > 0.3
	_over.draw_rect(Rect2(place, Vector2(1, 2) if is_turned else Vector2(2, 1)), color)


func _draw_smoke() -> void:
	for house in NoharaLayout.MAP.houses:
		var kind := int(house.z)
		if not CHIMNEYS.has(kind):
			continue
		var top := Vector2(house.x, house.y) + CHIMNEYS[kind]
		for i in PUFFS:
			var part := fmod(_time / PUFF_TIME + float(i) / PUFFS + house.x * 0.013, 1.0)
			var away := Vector2(part * part * 20.0 + sin(part * 6.0 + house.x) * 2.5, -part * 36.0)
			var size := Vector2.ONE * roundf(2.0 + part * 4.0)
			var color := Color(0.94, 0.94, 0.98, (1.0 - part) * 0.5)
			_over.draw_rect(Rect2((top + away).round() - size / 2.0, size), color)


func _draw_bird(flock: int, bird: int) -> void:
	var home := FLOCKS[flock] + Vector2((bird * 23) % 40 - 18.0, (bird * 13) % 22 - 9.0)
	var flight := _flights[flock] - bird * 0.07
	if flight > 3.0:
		return
	if flight <= 0.0:
		# It pecks the ground, and jumps from time to time.
		var moment := fmod(_time * 1.3 + bird * 1.7 + flock, 4.0)
		var hop := roundf(maxf(sin(moment * 9.0), 0.0) * 2.0) if moment < 0.7 else 0.0
		var is_eating := moment > 2.2 and fmod(moment, 0.4) < 0.2
		var way := -1.0 if bird % 2 else 1.0
		var place := (home - Vector2(0, hop)).round()
		_over.draw_rect(Rect2(home + Vector2(-2, 2), Vector2(5, 1)), Color(0.08, 0.14, 0.2, 0.3))
		_over.draw_rect(Rect2(place + Vector2(-2, -2), Vector2(4, 3)), Color("8c6a50"))
		_over.draw_rect(Rect2(place + Vector2(-1, 0), Vector2(3, 1)), Color("f0e4d0"))
		var head := place + Vector2(way * 2.0, -1.0 if is_eating else -4.0)
		_over.draw_rect(Rect2(head - Vector2(1, 0), Vector2(3, 2)), Color("6c4c3c"))
		_over.draw_rect(Rect2(head + Vector2(way * 2.0, 1), Vector2(1, 1)), Color("f0a840"))
		return
	var way := Vector2(70.0 + bird * 16.0, -84.0 - bird * 9.0)
	if flock % 2:
		way.x = -way.x
	var place := (home + way * flight).round()
	var is_up := fmod(flight * 11.0 + bird * 0.4, 2.0) < 1.0
	_over.draw_rect(Rect2(place + Vector2(-2, 0), Vector2(5, 2)), Color("6c4c3c"))
	var wing := -3.0 if is_up else 2.0
	_over.draw_rect(Rect2(place + Vector2(-4, wing), Vector2(3, 2)), Color("8c6a50"))
	_over.draw_rect(Rect2(place + Vector2(2, wing), Vector2(3, 2)), Color("8c6a50"))
