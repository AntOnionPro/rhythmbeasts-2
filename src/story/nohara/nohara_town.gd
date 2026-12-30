class_name NoharaTown
extends Node2D
## The town of the pandas, seen from above. Kim walks freely, and what is closer to the camera
## hides what is behind.

## Kim arrived to the field.
signal field_reached
## Kim found a key.
signal key_found(key: LostKey)

const HOUSES := preload("res://assets/story/nohara/houses.png")
const TREES := preload("res://assets/story/nohara/trees.png")
const CHERRIES := preload("res://assets/story/nohara/cherries.png")
const MARKET := preload("res://assets/story/nohara/market.png")
const WATER := preload("res://assets/story/nohara/water.png")
const WATER_SHADER := preload("res://src/story/nohara/water.gdshader")
const WATERFALL_SHADER := preload("res://src/story/nohara/waterfall.gdshader")
const SWAY_SHADER := preload("res://src/story/nohara/sway.gdshader")
const WOODS := preload("res://assets/story/nohara/woods.png")
const PAGODAS := preload("res://assets/story/nohara/pagodas.png")
const THINGS := preload("res://assets/story/nohara/things.png")
## It is seen from farther than the rest of the story.
const VIEW := Vector2(640, 360)
const SPEED := 96.0
## Nobody can be closer than this.
const PERSON_SIZE := Vector2(20, 11)
const TALK_DISTANCE := 34.0
const FIELD_DISTANCE := 26.0
## The things that are taller than this can hide Kim.
const TALL := 60.0
const HIDDEN_ALPHA := 0.45
## How far to a side Kim goes to pass a corner.
const CORNER := 14
const CAMERA_SPEED := 6.0
## The light comes from the upper left.
const SHADOW_COLOR := Color(0.07, 0.1, 0.27, 0.36)
const SHADOW_WAY := Vector2(24, 9)
const PEOPLE: Array[Vector2] = [
	Vector2(786, 976),
	Vector2(832, 1000),
	Vector2(958, 1226),
	Vector2(1336, 1056),
	Vector2(1478, 1226),
]
## Nobody talks to them: they are busy.
const FARMER := 5
const FARMERS: Array[Vector2] = [Vector2(1194, 1290), Vector2(1214, 1318), Vector2(1158, 1318)]
## Who is buying: which panda, and where. Nobody talks to them either.
const BUYERS: Array[Vector3] = [
	Vector3(1390, 1052, 1), Vector3(925, 1196, 3), Vector3(1566, 1058, 4), Vector3(566, 1082, 1)
]
const CHEST_DISTANCE := 34.0
const SIGN_DISTANCE := 30.0
const DOOR_DISTANCE := 24.0

var can_walk := false
## Middle of what is seen, when Kim is not followed.
var camera_target := Vector2.ZERO
var follows_kim := false

var people: Array[Townsperson] = []
var kim: Townsperson
var chests: Array[TreasureChest] = []
var sign_place := Vector2.ZERO
var keys: Array[LostKey] = []
var life := TownLife.new()
var training: Array[TrainingPanda] = []
var farmers: Array[Townsperson] = []

var _walkable := NoharaLayout.get_walkable()
var _covers: Array[Sprite2D] = []
var _busy: Array[Townsperson] = []
var _waterfall := Sprite2D.new()
var _sway := ShaderMaterial.new()
var _camera := Vector2.ZERO

@onready var _stand: Node2D = %Standing


func _ready() -> void:
	_add_water()
	_add_shadows()
	life.town = self
	add_child(life)
	move_child(life, _stand.get_index())
	_sway.shader = SWAY_SHADER
	var map := NoharaLayout.MAP
	for house in map.houses:
		_covers.append(_place(HOUSES, NoharaLayout.HOUSES[int(house.z)], _get_base(house)))
	for pagoda in map.pagodas:
		var corner := Vector2(NoharaLayout.PAGODA_SIZE.x * pagoda.z, 0)
		_covers.append(_place(PAGODAS, Rect2(corner, NoharaLayout.PAGODA_SIZE), _get_base(pagoda)))
	for tree in map.trees:
		var kind := int(tree.z)
		var sheet := CHERRIES
		if kind >= NoharaLayout.BAMBOO_KIND:
			sheet = WOODS if kind >= NoharaLayout.FIRST_GREEN else TREES
		var part := NoharaLayout.get_tree_part(kind)
		var sprite := _place(sheet, part, _get_base(tree))
		sprite.material = _sway
		sprite.set_instance_shader_parameter(
			&"part", Vector4(part.position.x, part.position.y, part.size.x, part.size.y)
		)
		# The wind goes through the town from the left.
		sprite.set_instance_shader_parameter(&"phase", -tree.x * 0.012 - tree.y * 0.005)
		var strength := 1.0 if kind >= NoharaLayout.FIRST_GREEN else 1.6
		sprite.set_instance_shader_parameter(&"strength", strength)
		_covers.append(sprite)
	for thing in map.things:
		var kind := int(thing.z)
		var sheets: Array[Texture2D] = [THINGS, MARKET, TreasureChest.SHEET]
		var sheet := sheets[NoharaLayout.THING_SHEETS[kind]]
		var sprite := _place(sheet, NoharaLayout.THINGS[kind], _get_base(thing))
		if NoharaLayout.THINGS[kind].size.y > TALL:
			_covers.append(sprite)
		if kind == NoharaLayout.SIGN_THING:
			sign_place = _get_base(thing)
	_place(THINGS, NoharaLayout.TORII, NoharaLayout.TORII_PLACE)
	_place(THINGS, NoharaLayout.FENCE, NoharaLayout.BRIDGE_FENCE)
	for i in map.chests.size():
		_add_chest("nohara/%d" % (i + 1), map.chests[i], false)
	for i in map.locked_chests.size():
		_add_chest("nohara/locked_%d" % (i + 1), map.locked_chests[i], true)
	for i in map.keys.size():
		var key := LostKey.new()
		key.id = "nohara/key_%d" % (i + 1)
		key.position = _get_base(map.keys[i])
		_stand.add_child(key)
		keys.append(key)
	_add_training()
	for buyer in BUYERS:
		var one := _add_person(int(buyer.z), _get_base(buyer))
		one.look = Townsperson.Look.UP
		_busy.append(one)
	for i in PEOPLE.size():
		people.append(_add_person(i, PEOPLE[i]))
	for i in FARMERS.size():
		var farmer := _add_person(FARMER, FARMERS[i])
		farmer.is_planting = true
		farmers.append(farmer)
		# They do not move at the same time.
		farmer.wait(i * 0.8)
	kim = people[0]
	people[4].turn_to(Vector2.LEFT)


func _physics_process(delta: float) -> void:
	kim.is_walking = false
	for key in keys:
		if can_walk and key.visible and key.position.distance_to(kim.position) < LostKey.REACH:
			key.hide()
			key_found.emit(key)
	if can_walk:
		var way := Input.get_vector(&"move_left", &"move_right", &"jump", &"move_down")
		walk(way, delta)
	var is_hidden := NoharaLayout.MAP.waterfall.grow(4.0).has_point(kim.position)
	_waterfall.modulate.a = move_toward(_waterfall.modulate.a, 0.5 if is_hidden else 1.0, delta * 4)
	for cover in _covers:
		var is_behind := (
			kim.position.y < cover.position.y
			and kim.position.y > cover.position.y - cover.region_rect.size.y * 0.75
			and absf(kim.position.x - cover.position.x) < cover.region_rect.size.x * 0.4
		)
		cover.modulate.a = move_toward(
			cover.modulate.a, HIDDEN_ALPHA if is_behind else 1.0, delta * 4
		)


func _process(delta: float) -> void:
	var target := kim.position - Vector2(0, 20) if follows_kim else camera_target
	target = target.clamp(VIEW / 2.0, NoharaLayout.SIZE - VIEW / 2.0)
	_camera = _camera.lerp(target, 1.0 - exp(-CAMERA_SPEED * delta)) if follows_kim else target
	position = (VIEW / 2.0 - _camera).round()


func is_at_dojo() -> bool:
	return kim.position.distance_to(NoharaLayout.DOJO_DOOR) < DOOR_DISTANCE


func is_at_council() -> bool:
	return kim.position.distance_to(NoharaLayout.COUNCIL_DOOR) < DOOR_DISTANCE


func is_at_pier() -> bool:
	return kim.position.distance_to(NoharaLayout.PIER) < DOOR_DISTANCE


## The farmers go home, and the lights are on.
func fall_night() -> void:
	modulate = TownLights.NIGHT
	for farmer in farmers:
		farmer.hide()
	add_child(TownLights.new())


## She waits for Kim inside.
func hide_master() -> void:
	training[0].hide()
	_walkable = NoharaLayout.get_walkable(false)


## The pandas that practice move with the song.
func follow_beat(beat: float) -> void:
	for one in training:
		one.follow(beat)


func jump_camera(target: Vector2) -> void:
	_camera = target.clamp(VIEW / 2.0, NoharaLayout.SIZE - VIEW / 2.0)
	camera_target = target


## Each direction is tried on its own, to slide along the walls.
func walk(way: Vector2, delta: float) -> void:
	if way == Vector2.ZERO:
		return
	var from := kim.position
	for step: Vector2 in [Vector2(way.x, 0), Vector2(0, way.y)]:
		var place := kim.position + step * SPEED * delta
		if _is_free(place):
			kim.position = place
	if kim.position == from:
		_go_around(way, delta)
	kim.turn_to(way)
	var distance := kim.position.distance_to(from)
	kim.is_walking = distance > 0.01
	kim.walked += distance
	if can_walk and kim.position.distance_to(NoharaLayout.FIELD) < FIELD_DISTANCE:
		field_reached.emit()


## A corner does not stop Kim: if there is a free way close to one side, he slides to it.
func _go_around(way: Vector2, delta: float) -> void:
	var ahead := Vector2(signf(way.x), 0) if absf(way.x) > absf(way.y) else Vector2(0, signf(way.y))
	var across := ahead.orthogonal()
	var step := way.length() * SPEED * delta
	for distance in range(1, CORNER + 1):
		for side: float in [-1.0, 1.0]:
			var free := kim.position + across * side * distance + ahead * maxf(step, 2.0)
			var place := kim.position + across * side * minf(step, distance)
			if _is_free(free) and _is_free(place):
				kim.position = place
				return


func _is_free(place: Vector2) -> bool:
	return NoharaLayout.can_stand(place, _walkable) and not _is_somebody_at(place)


## Returns the closest person to talk to, or -1.
func get_neighbor() -> int:
	var best := -1
	for i in range(1, people.size()):
		var away := people[i].position.distance_to(kim.position)
		if away < TALK_DISTANCE:
			if best < 0 or away < people[best].position.distance_to(kim.position):
				best = i
	return best


## Returns the closed chest that Kim can open, or null.
func get_chest() -> TreasureChest:
	for chest in chests:
		if not chest.is_open and chest.position.distance_to(kim.position) < CHEST_DISTANCE:
			return chest
	return null


func is_at_sign() -> bool:
	return kim.position.distance_to(sign_place) < SIGN_DISTANCE


func face_each_other(index: int) -> void:
	var way := people[index].position - kim.position
	kim.turn_to(way)
	people[index].turn_to(-way)


func _is_somebody_at(place: Vector2) -> bool:
	for one: Townsperson in people.slice(1) + _busy:
		var away := (place - one.position) / PERSON_SIZE
		var before := (kim.position - one.position) / PERSON_SIZE
		if away.length() < 1.0 and away.length() < before.length():
			return true
	return false


func _add_person(person: int, place: Vector2) -> Townsperson:
	var one := Townsperson.new()
	one.person = person
	one.position = place
	_stand.add_child(one)
	return one


func _add_chest(id: String, place: Vector3, is_locked: bool) -> void:
	var chest := TreasureChest.new()
	chest.id = id
	chest.coins = int(place.z)
	chest.is_locked = is_locked
	chest.rubies = 1 if is_locked else 0
	chest.position = _get_base(place)
	_stand.add_child(chest)
	chests.append(chest)


func _add_training() -> void:
	for place: Vector2 in [NoharaLayout.MASTER] + NoharaLayout.STUDENTS:
		var one := TrainingPanda.new()
		one.position = place
		one.is_master = training.is_empty()
		_stand.add_child(one)
		training.append(one)
	training.back().delay = 0.16


func _add_water() -> void:
	var water := Sprite2D.new()
	water.texture = WATER
	water.centered = false
	water.material = ShaderMaterial.new()
	(water.material as ShaderMaterial).shader = WATER_SHADER
	add_child(water)
	move_child(water, _stand.get_index())
	# This one stands, because there is something behind.
	var place := NoharaLayout.MAP.waterfall
	var size := Vector2i(place.size)
	var paper := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	paper.fill(Color.WHITE)
	_waterfall.texture = ImageTexture.create_from_image(paper)
	_waterfall.centered = false
	_waterfall.position = Vector2(place.position.x, place.end.y)
	_waterfall.offset = Vector2(0, -place.size.y)
	var look := ShaderMaterial.new()
	look.shader = WATERFALL_SHADER
	look.set_shader_parameter(&"size", place.size)
	_waterfall.material = look
	_stand.add_child(_waterfall)


## All of them are one drawing, so they do not get darker where they touch.
func _add_shadows() -> void:
	var group := CanvasGroup.new()
	group.self_modulate = SHADOW_COLOR
	var shadows := Node2D.new()
	shadows.draw.connect(_draw_shadows.bind(shadows))
	group.add_child(shadows)
	add_child(group)
	move_child(group, _stand.get_index())


func _draw_shadows(shadows: Node2D) -> void:
	for house in NoharaLayout.MAP.houses:
		var front := NoharaLayout.get_house_front(house)
		var base: float = house.y - 2.0
		var back := Vector2(NoharaLayout.HOUSE_SIDE, -NoharaLayout.HOUSE_DEPTH)
		var left := Vector2(front.x, base)
		var right := Vector2(front.y, base)
		var shape: PackedVector2Array = [
			left, left + SHADOW_WAY, right + SHADOW_WAY, right + back + SHADOW_WAY, right + back
		]
		shadows.draw_colored_polygon(shape, Color.WHITE)
	for pagoda in NoharaLayout.MAP.pagodas:
		var ground := NoharaLayout.PAGODA_GROUND
		var corner := _get_base(pagoda) - Vector2(ground.x / 2.0, ground.y)
		shadows.draw_rect(Rect2(corner + SHADOW_WAY, ground), Color.WHITE)
	for tree in NoharaLayout.MAP.trees:
		var kind := int(tree.z)
		var size := Vector2(38, 13) if kind < NoharaLayout.BAMBOO_KIND else Vector2(29, 11)
		if kind == NoharaLayout.BUSH:
			size = Vector2(19, 6)
		var base := _get_base(tree)
		_draw_round_shadow(shadows, base + Vector2(10, 0), size)
		if kind < NoharaLayout.BAMBOO_KIND:
			_draw_round_shadow(shadows, base + Vector2(36, -4), Vector2(24, 9))
			_draw_round_shadow(shadows, base + Vector2(18, 8), Vector2(22, 8))
			_draw_round_shadow(shadows, base + Vector2(16, -9), Vector2(24, 8))
	for thing in NoharaLayout.MAP.things:
		var width: float = NoharaLayout.THINGS[int(thing.z)].size.x
		if int(thing.z) in NoharaLayout.CROPS:
			continue
		if int(thing.z) in [NoharaLayout.SIGN_THING, NoharaLayout.LAMP]:
			width = 18.0
		_draw_round_shadow(shadows, _get_base(thing) + Vector2(5, -3), Vector2(width * 0.52, 7))
	for chest in NoharaLayout.MAP.chests + NoharaLayout.MAP.locked_chests:
		_draw_round_shadow(shadows, _get_base(chest) + Vector2(4, -3), Vector2(18, 6))


func _draw_round_shadow(shadows: Node2D, place: Vector2, size: Vector2) -> void:
	shadows.draw_set_transform(place, 0.0, Vector2(1.0, size.y / size.x))
	shadows.draw_circle(Vector2.ZERO, size.x, Color.WHITE)
	shadows.draw_set_transform(Vector2.ZERO)


func _get_base(thing: Vector3) -> Vector2:
	return Vector2(thing.x, thing.y)


func _place(sheet: Texture2D, part: Rect2, place: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = sheet
	sprite.region_enabled = true
	sprite.region_rect = part
	sprite.centered = false
	sprite.offset = Vector2(-part.size.x / 2.0, -part.size.y).round()
	sprite.position = place
	_stand.add_child(sprite)
	return sprite
