class_name HarvestWorld
extends Node3D
## The bamboo grove, always seen from the side. One unit is one pixel. Everything depends on the
## beat and on the kicks.

const CANES := preload("res://assets/story/harvest/canes.png")
const CANE_SIZE := Vector2i(48, 260)
const KIM_SIZE := Vector2i(112, 96)
## The feet are not at the lower edge of the frame.
const KIM_FEET := 10.0
const KIM_MIDDLE := 7.0
const SIDE_DISTANCE := 504.0
const SIDE_TARGET := Vector3(62, 88, 0)
const SIDE_FOV := 30.0
## The kick of the end stops in the air this long after the hit, in beats.
const FREEZE_AGE := 0.12
const GROVE_COUNT := 420
const GROVE_AREA := Vector2(-900, 5300)
const FALL_COUNT := 26
const WALL_LENGTH := 4084.0
const GRAVITY := 420.0
const RUN_STRIDE := 8.0
## Frames of Kim. Each kick has three: he aims, hits and holds it.
const STRETCH_POSES: Array[int] = [4, 4, 5, 5, 6, 7]
const RUN_POSE := 8
const KICK_POSE := 16
const HURT_POSE := 28
const LAND_POSE := 30
const EAT_POSES: Array[int] = [31, 32, 33, 32]

## Set before each [method show_beat].
var game: HarvestGame
var bpm := 150.0
var shake := 0.0

var _canes: Array[Node3D] = []
var _falling: Array[Node3D] = []
var _last_walk := HarvestChart.START
var _shift := 0.0

@onready var camera: Camera3D = %Camera
@onready var _kim: Sprite3D = %Kim
@onready var _kim_shadow: MeshInstance3D = %KimShadow
@onready var _wall: MeshInstance3D = %Wall
@onready var _ground: MeshInstance3D = %Ground
@onready var _grove: MultiMeshInstance3D = %Grove


func _ready() -> void:
	_plant(_grove, GROVE_COUNT, Vector2(-62, -430), 11)
	camera.fov = SIDE_FOV
	for i in HarvestChart.NOTES.size():
		var kind := i % 2
		if HarvestChart.NOTES[i].y == HarvestChart.Kick.SPIN:
			kind = 3
		elif HarvestChart.NOTES[i].y == HarvestChart.Kick.FLY:
			kind = 2
		_canes.append(_create_cane(kind, HarvestChart.get_cut(i), HarvestChart.get_place(i)))
	var random := RandomNumberGenerator.new()
	random.seed = 7
	var middle := HarvestChart.get_station(HarvestChart.NOTES.size() - 1)
	for i in FALL_COUNT:
		var away := 34.0 + 9.0 * i + random.randf() * 14.0
		var place := Vector3(middle + (away if i % 3 else -away), 0, random.randf_range(-58, -16))
		_falling.append(_create_cane(i % 4, random.randi_range(16, 50), place))


func show_beat(beat: float) -> void:
	var walk := HarvestChart.get_walk(beat)
	var final_age := _get_final_age(beat)
	var is_frozen := final_age >= FREEZE_AGE and beat < HarvestChart.FALL_BEAT
	_place_camera(walk)
	_show_kim(beat, walk, is_frozen)
	for i in _canes.size():
		_show_cane(i, beat)
	for i in _falling.size():
		var delay := absf(_falling[i].position.x - walk) / 500.0
		var start := HarvestChart.FALL_BEAT + delay * bpm / 60.0
		_drop(_falling[i], _get_seconds(beat - start), 1.0 if i % 3 else -1.0, 0.6)


## Middle of what each kick has to hit.
func get_hit_place(index: int) -> Vector3:
	return HarvestChart.get_place(index) + Vector3(0, HarvestChart.get_cut(index), 0)


## How far the picture has closed for the last kick. Only if it is not missed.
func get_freeze(beat: float) -> float:
	var last := HarvestChart.NOTES.size() - 1
	if not game or not game.is_cut(last):
		return 0.0
	var start: float = game.moments[last] + FREEZE_AGE
	return (
		smoothstep(start, HarvestChart.FALL_BEAT - 0.6, beat)
		* (1.0 - smoothstep(HarvestChart.FALL_BEAT, HarvestChart.FALL_BEAT + 1.5, beat))
	)


func _place_camera(walk: float) -> void:
	# Whole pixels, or the drawings would tremble.
	var middle := (Vector3(walk, 0, 0) + SIDE_TARGET).round()
	middle += Vector3(randf_range(-shake, shake), randf_range(-shake, shake), 0)
	camera.position = middle + Vector3(0, 0, SIDE_DISTANCE)
	_shift += (walk - _last_walk) * 0.12 / WALL_LENGTH * 7.0
	_last_walk = walk
	_wall.position.x = walk
	_ground.position.x = walk
	(_wall.material_override as ShaderMaterial).set_shader_parameter("shift", _shift)


func _show_kim(beat: float, walk: float, is_frozen: bool) -> void:
	var hop := HarvestChart.get_hop(beat)
	if is_frozen:
		hop = HarvestChart.HOP_HEIGHT
	elif beat >= HarvestChart.FALL_BEAT and get_freeze(beat) > 0.0:
		hop = (
			HarvestChart.HOP_HEIGHT * maxf(1.0 - pow((beat - HarvestChart.FALL_BEAT) * 2.0, 2), 0.0)
		)
	_kim.frame = _get_pose(beat, walk, is_frozen)
	var middle := Vector3(roundf(walk) + KIM_MIDDLE, 0, 1)
	_kim.position = middle + Vector3(0, KIM_SIZE.y / 2.0 - KIM_FEET + roundf(hop), 0)
	_kim_shadow.position = Vector3(roundf(walk), 0.3, 0)
	_kim_shadow.scale = Vector3.ONE * (1.0 - hop / 60.0)


func _get_pose(beat: float, walk: float, is_frozen: bool) -> int:
	var next := game.get_next()
	var last := HarvestChart.NOTES.size() - 1 if next < 0 else next - 1
	var kick := _get_kick_pose(last, beat, is_frozen) if last >= 0 else -1
	if kick >= 0:
		return kick
	if next >= 0 and HarvestChart.NOTES[next].x - beat < HarvestChart.WAIT + 0.1:
		return _get_aim_pose(next)
	if HarvestChart.is_walking(beat):
		return RUN_POSE + posmod(floori(walk / RUN_STRIDE), 8)
	return _get_rest_pose(beat)


## Returns -1 when the last kick, or what the cane did to him, is over.
func _get_kick_pose(index: int, beat: float, is_frozen: bool) -> int:
	var age: float = beat - game.moments[index]
	if not game.is_cut(index):
		if age >= 0.7:
			return -1
		return HURT_POSE if age < 0.35 else HURT_POSE + 1
	var is_landing := beat >= HarvestChart.FALL_BEAT and beat < HarvestChart.FALL_BEAT + 0.4
	if age >= 0.42 and not is_frozen and not is_landing:
		return -1
	return _get_aim_pose(index) + (1 if age < 0.2 else 2)


func _get_aim_pose(index: int) -> int:
	return KICK_POSE + HarvestChart.NOTES[index].y * 3


func _get_rest_pose(beat: float) -> int:
	if beat >= HarvestChart.SIT_BEAT:
		return EAT_POSES[floori(beat) % EAT_POSES.size()]
	if beat >= HarvestChart.FALL_BEAT:
		return LAND_POSE
	if beat < HarvestChart.START_BEAT:
		return STRETCH_POSES[clampi(floori(beat), 0, STRETCH_POSES.size() - 1)]
	return posmod(floori(beat * 2.0), 4)


func _show_cane(index: int, beat: float) -> void:
	var cane := _canes[index]
	cane.visible = absf(cane.position.x - camera.position.x) < 900.0
	if not cane.visible:
		return
	var top := cane.get_child(1) as Node3D
	cane.basis = Basis.IDENTITY
	if game.results[index] == HarvestGame.Result.PENDING:
		top.transform = Transform3D(Basis.IDENTITY, Vector3(0, HarvestChart.get_cut(index), 0.2))
		return
	var age: float = beat - game.moments[index]
	if game.is_cut(index):
		if index == _canes.size() - 1:
			age = _get_final_age(beat)
		_drop(cane, _get_seconds(age), 1.0, 1.0)
	else:
		# It bends and comes back to the face of Kim.
		var time := _get_seconds(age)
		var angle := 0.62 * exp(-4.0 * time) * cos(time * 13.0)
		cane.basis = Basis(Vector3.BACK, angle)


## Age of the last cut, which stops for a moment in the air.
func _get_final_age(beat: float) -> float:
	var last := _canes.size() - 1
	if not game.is_cut(last):
		return -1.0
	var age: float = beat - game.moments[last]
	if age < FREEZE_AGE:
		return age
	return FREEZE_AGE + maxf(beat - HarvestChart.FALL_BEAT, 0.0)


func _drop(cane: Node3D, time: float, side: float, push: float) -> void:
	cane.basis = Basis.IDENTITY
	var top := cane.get_child(1) as Node3D
	var cut: float = cane.get_meta(&"cut")
	if time <= 0.0:
		top.transform = Transform3D(Basis.IDENTITY, Vector3(0, cut, 0.2))
		return
	var angle := -side * minf(0.12 + time * 1.1 + time * time * 3.6, PI / 2.0)
	var x := side * push * minf(time, 0.7) * 58.0
	var y := maxf(cut + 26.0 * time - GRAVITY * time * time * 0.5, 4.0)
	top.transform = Transform3D(Basis(Vector3.BACK, angle), Vector3(x, y, 0.2))
	# It blinks before it disappears.
	top.visible = time < 1.0 or (time < 1.6 and fmod(time, 0.12) < 0.06)


func _get_seconds(beats: float) -> float:
	return beats * BeatClock.seconds_per_beat(bpm)


func _create_cane(kind: int, cut: int, place: Vector3) -> Node3D:
	var cane := Node3D.new()
	cane.position = place
	cane.set_meta(&"cut", float(cut))
	var column := kind * CANE_SIZE.x
	var stump := _create_part(Rect2(column, CANE_SIZE.y - cut, CANE_SIZE.x, cut))
	var top := _create_part(Rect2(column, 0, CANE_SIZE.x, CANE_SIZE.y - cut))
	top.position = Vector3(0, cut, 0.2)
	cane.add_child(stump)
	cane.add_child(top)
	add_child(cane)
	return cane


## Its origin is the middle of its lower edge.
func _create_part(region: Rect2) -> Sprite3D:
	var part := Sprite3D.new()
	part.texture = CANES
	part.pixel_size = 1.0
	part.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	part.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	part.region_enabled = true
	part.region_rect = region
	part.offset = Vector2(0, region.size.y / 2.0)
	return part


func _plant(node: MultiMeshInstance3D, count: int, depth: Vector2, random_seed: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = random_seed
	var mesh := QuadMesh.new()
	mesh.size = CANE_SIZE
	mesh.center_offset = Vector3(0, CANE_SIZE.y / 2.0, 0)
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.mesh = mesh
	many.instance_count = count
	many.custom_aabb = AABB(Vector3(GROVE_AREA.x, 0, -500), Vector3(6400, 300, 1000))
	for i in count:
		var x := lerpf(GROVE_AREA.x, GROVE_AREA.y, (i + random.randf()) / count)
		var part := random.randf()
		var z := roundf(lerpf(depth.x, depth.y, part))
		many.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(roundf(x), 0, z)))
		var light := random.randf_range(0.0, 0.35)
		many.set_instance_custom_data(i, Color(random.randi() % 4, light, 0, 0))
	node.multimesh = many
