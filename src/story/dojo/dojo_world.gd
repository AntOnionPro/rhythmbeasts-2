class_name DojoWorld
extends Node3D
## The dojo, always seen from the side. What Kim and Sugi do depends only on the beat and on what
## has been judged.

enum Scene { TALK, BOW, FIGHT, LOST }

const HALL := preload("res://assets/story/dojo/hall.png")
const FLOOR := preload("res://assets/story/dojo/floor.png")
const SUGI := preload("res://assets/story/dojo/sugi.png")
const POSES := preload("res://assets/story/dojo/poses.png")
const KICKS := preload("res://assets/story/harvest/kim.png")
const COLUMNS := 8
const FEET := 10.0
const FRAME_HEIGHT := 96.0
const FRAME_MIDDLE := 7.0
const DISTANCE := 504.0
const BACK := -150.0
const SIDE := 330.0
const FOV := 30.0
## So that a pixel of the wall is one of the screen when it is seen from the side.
const WALL_PIXEL := (DISTANCE - BACK) / DISTANCE
const WALL_HEIGHT := 216.0 * WALL_PIXEL
const PLACE := 37.0
const DOOR := -270.0
const LUNGE := 13.0
const PUSH := 12.0
const HOP := 24.0
const FLY_HOP := 27.0
## The view of a fight, and the one of a talk, which leaves room for the box below.
const FIGHT_HEIGHT := 86.0
const TALK_HEIGHT := 40.0
const FREEZE_AGE := 0.12
## How far Sugi goes back with the last kick.
const FLIGHT := 104.0
const WINDUP := 0.55
const HOLD := 0.42
const HURT_TIME := 0.75
const STUDENTS: Array[Vector2] = [
	Vector2(-196, -112), Vector2(-142, -124), Vector2(142, -124), Vector2(196, -112)
]
## First frame of three: she prepares, hits and holds it.
const SUGI_HITS: Dictionary[DojoChart.Move, int] = {
	DojoChart.Move.BLOCK: 6, DojoChart.Move.DUCK: 9, DojoChart.Move.JUMP: 12
}
const SUGI_GUARDS: Dictionary[DojoChart.Move, int] = {
	DojoChart.Move.LOW: 15, DojoChart.Move.HIGH: 17
}
const SUGI_WAIT := 4
const SUGI_HURT := 19
const SUGI_BOW := 21
const SUGI_SMILE := 23
const SUGI_FLIES := 24
const SUGI_LANDS := 26
const KIM_DEFENDS: Dictionary[DojoChart.Move, int] = {
	DojoChart.Move.BLOCK: 0, DojoChart.Move.DUCK: 2, DojoChart.Move.JUMP: 4
}
const KIM_SITS := 6
const KIM_BOW := 8
const KIM_KICKS: Dictionary[DojoChart.Move, int] = {
	DojoChart.Move.LOW: 16,
	DojoChart.Move.HIGH: 19,
	DojoChart.Move.FLY: 22,
	DojoChart.Move.SPIN: 25,
}
## Middle of what each key is for.
const HIT_PLACES: Dictionary[DojoChart.Move, Vector3] = {
	DojoChart.Move.BLOCK: Vector3(-12, 52, 0),
	DojoChart.Move.DUCK: Vector3(-12, 78, 0),
	DojoChart.Move.JUMP: Vector3(-12, 12, 0),
	DojoChart.Move.LOW: Vector3(36, 22, 0),
	DojoChart.Move.HIGH: Vector3(36, 62, 0),
	DojoChart.Move.FLY: Vector3(36, 46, 0),
	DojoChart.Move.SPIN: Vector3(48, 40, 0),
}
const KIM_HURT := 28
const KIM_WALKS := 8
const KIM_LANDS := 30
const STUDENT_SITS := 10
const STUDENT_CHEERS := 12

## Set before each [method show_beat].
var game: DojoGame
var scene := Scene.TALK
var shake := 0.0
## From 0, the view of a fight, to 1, the one of a talk.
var talk := 1.0
## Where Kim is while he comes in.
var kim_walk := DOOR
var is_happy := false

var _students: Array[Sprite3D] = []

@onready var camera: Camera3D = %Camera
@onready var _kim: Sprite3D = %Kim
@onready var _sugi: Sprite3D = %Sugi
@onready var _kim_shadow: MeshInstance3D = %KimShadow
@onready var _sugi_shadow: MeshInstance3D = %SugiShadow


func _ready() -> void:
	camera.fov = FOV
	_build_hall()
	for place in STUDENTS:
		var one := _create_sprite(POSES, 2)
		one.pixel_size = (DISTANCE - place.y) / DISTANCE
		var middle := (FRAME_HEIGHT / 2.0 - FEET) * one.pixel_size
		one.position = Vector3(place.x, middle, place.y)
		one.flip_h = place.x > 0.0
		_students.append(one)


## How far the picture has closed for the last kick. Only if it is not missed.
func get_freeze(beat: float) -> float:
	var last := DojoChart.MOVES.size() - 1
	if not game or not game.is_cut(last):
		return 0.0
	var start: float = game.moments[last] + FREEZE_AGE
	return (
		smoothstep(start, DojoChart.FALL_BEAT - 0.8, beat)
		* (1.0 - smoothstep(DojoChart.FALL_BEAT, DojoChart.FALL_BEAT + 1.0, beat))
	)


## Middle of what each key is for.
func get_hit_place(index: int) -> Vector3:
	var side := 1.0 if index % 2 else -1.0
	var place := HIT_PLACES[DojoChart.MOVES[index].y as DojoChart.Move]
	return place if DojoChart.is_attack(index) else place + Vector3(side * 10.0, 0, 0)


func show_beat(beat: float) -> void:
	var is_fighting := scene == Scene.FIGHT
	_place_camera()
	for i in _students.size():
		var is_cheering := is_happy or (is_fighting and _was_hit_lately(beat))
		var moment := floori(beat + i * 0.5) % 2
		_students[i].frame = STUDENT_CHEERS if is_cheering else STUDENT_SITS + moment
	match scene:
		Scene.TALK:
			_show_talk(beat)
		Scene.BOW:
			_pose_kim(POSES, KIM_BOW + 1)
			_sugi.frame = SUGI_BOW + 1
			_put(_kim, _kim_shadow, -PLACE, 0.0)
			_put(_sugi, _sugi_shadow, PLACE, 0.0)
		Scene.LOST:
			_pose_kim(POSES, KIM_SITS + floori(beat * 0.5) % 2)
			_sugi.frame = SUGI_WAIT + floori(beat * 0.5) % 2
			_put(_kim, _kim_shadow, -PLACE - PUSH, 0.0)
			_put(_sugi, _sugi_shadow, PLACE, 0.0)
		Scene.FIGHT:
			_show_kim(beat)
			_show_sugi(beat)


func _show_talk(beat: float) -> void:
	if kim_walk < -PLACE:
		_pose_kim(KICKS, KIM_WALKS + posmod(floori(kim_walk / 8.0), 8))
	else:
		_pose_kim(KICKS, floori(beat) % 4)
	var pose := SUGI_SMILE if is_happy else SUGI_WAIT + floori(beat * 0.5) % 2
	_sugi.frame = pose
	_put(_kim, _kim_shadow, kim_walk, 0.0)
	_put(_sugi, _sugi_shadow, PLACE, 0.0)


func _place_camera() -> void:
	# Whole pixels, or the drawings would tremble.
	var place := Vector3(0, roundf(lerpf(FIGHT_HEIGHT, TALK_HEIGHT, talk)), DISTANCE)
	camera.position = place + Vector3(randf_range(-shake, shake), randf_range(-shake, shake), 0)


func _show_kim(beat: float) -> void:
	var last := _get_last()
	var next := game.get_next()
	var x := -PLACE
	var hop := 0.0
	_pose_kim(KICKS, floori(beat * 2.0) % 4)
	var age: float = beat - game.moments[last] if last >= 0 else 99.0
	if beat >= DojoChart.BOW_BEAT and game.is_won():
		_pose_kim(POSES, KIM_BOW + (1 if beat < DojoChart.BOW_BEAT + 1.6 else 0))
	elif last >= 0 and not game.is_cut(last) and age < HURT_TIME:
		_pose_kim(KICKS, KIM_HURT + (0 if age < 0.4 else 1))
		x -= PUSH * sin(age / HURT_TIME * PI)
	elif last == DojoChart.MOVES.size() - 1 and game.is_cut(last):
		var time := _get_final_age(beat)
		if time < 0.45:
			_pose_kim(KICKS, KIM_KICKS[DojoChart.Move.FLY] + (1 if time < 0.2 else 2))
			hop = FLY_HOP * (1.0 - pow(maxf(time - FREEZE_AGE, 0.0) / 0.33, 2.0))
			x += LUNGE + 4.0
		elif time < 1.6:
			_pose_kim(KICKS, KIM_LANDS)
			x += LUNGE + 4.0
		else:
			x += (LUNGE + 4.0) * (1.0 - smoothstep(1.6, 2.4, time))
	elif last >= 0 and age < HOLD + 0.1:
		var move := DojoChart.MOVES[last].y as DojoChart.Move
		if DojoChart.is_attack(last):
			_pose_kim(KICKS, KIM_KICKS[move] + (1 if age < 0.2 else 2))
			x += LUNGE * (1.0 - smoothstep(0.25, HOLD + 0.1, age))
		elif KIM_DEFENDS.has(move):
			_pose_kim(POSES, KIM_DEFENDS[move] + (0 if age < 0.22 else 1))
			if move == DojoChart.Move.JUMP:
				hop = HOP * sin(clampf((age + 0.12) / (HOLD + 0.22), 0.0, 1.0) * PI)
			elif move == DojoChart.Move.BLOCK:
				x -= 5.0 * (1.0 - age / (HOLD + 0.1))
	elif next >= 0 and DojoChart.is_attack(next):
		var left: float = DojoChart.MOVES[next].x - beat
		if left < WINDUP:
			_pose_kim(KICKS, KIM_KICKS[DojoChart.MOVES[next].y as DojoChart.Move])
			x += LUNGE * (1.0 - left / WINDUP)
			if DojoChart.MOVES[next].y == DojoChart.Move.FLY:
				hop = FLY_HOP * clampf(1.0 - left / 0.3, 0.0, 1.0)
	_put(_kim, _kim_shadow, x, hop)


func _show_sugi(beat: float) -> void:
	var x := PLACE
	var hop := 0.0
	_sugi.frame = floori(beat * 2.0 + 1.0) % 4
	var final_time := _get_final_age(beat)
	if final_time >= 0.0:
		# She goes back with the last kick, lands on her feet and slides.
		var part := clampf((final_time - FREEZE_AGE) / 0.9, 0.0, 1.0)
		x += FLIGHT * (1.0 - pow(1.0 - part, 2.0))
		hop = 22.0 * 4.0 * minf(part * 1.4, 1.0) * (1.0 - minf(part * 1.4, 1.0))
		if part < 0.7:
			_sugi.frame = SUGI_FLIES + (0 if part < 0.3 else 1)
		elif final_time < 1.7:
			_sugi.frame = SUGI_LANDS
		else:
			_sugi.frame = SUGI_WAIT
			x = lerpf(PLACE + FLIGHT, PLACE + 30.0, smoothstep(1.7, 3.0, final_time))
	if beat >= DojoChart.BOW_BEAT and game.is_won():
		_sugi.frame = SUGI_BOW + (1 if beat < DojoChart.BOW_BEAT + 1.6 else 0)
	elif final_time < 0.0:
		for i in DojoChart.MOVES.size():
			var age: float = beat - DojoChart.MOVES[i].x
			if age < -WINDUP or age > HURT_TIME:
				continue
			x = PLACE + _pose_sugi(i, age, beat)
			if age > -WINDUP and age < HOLD:
				break
	_put(_sugi, _sugi_shadow, x, hop)


## Returns how far she is from her place.
func _pose_sugi(index: int, age: float, beat: float) -> float:
	if not DojoChart.is_attack(index):
		var move := DojoChart.MOVES[index].y as DojoChart.Move
		if age >= HOLD:
			return 0.0
		var step := 0 if age < -0.06 else 1 if age < 0.2 else 2
		_sugi.frame = SUGI_HITS[move] + step
		var part := smoothstep(-0.2, 0.0, age) * (1.0 - smoothstep(0.25, HOLD, age))
		return -LUNGE * part
	if game.results[index] == HarvestGame.Result.PENDING:
		return 0.0
	return _pose_sugi_kicked(index, beat - game.moments[index])


func _pose_sugi_kicked(index: int, since: float) -> float:
	var move := DojoChart.MOVES[index].y as DojoChart.Move
	if not game.is_cut(index):
		# She answers with her palm.
		if since < HOLD:
			_sugi.frame = SUGI_HITS[DojoChart.Move.BLOCK] + (1 if since < 0.2 else 2)
			return -LUNGE
		return 0.0
	if SUGI_GUARDS.has(move):
		if since < HOLD:
			_sugi.frame = SUGI_GUARDS[move] + (0 if since < 0.2 else 1)
			return 4.0 * (1.0 - since / HOLD)
	elif since < HURT_TIME:
		_sugi.frame = SUGI_HURT + (0 if since < 0.4 else 1)
		return PUSH * sin(since / HURT_TIME * PI)
	return 0.0


## Age of the last kick, which stops for a moment in the air. -1 if it was missed.
func _get_final_age(beat: float) -> float:
	var last := DojoChart.MOVES.size() - 1
	if not game.is_cut(last):
		return -1.0
	var age: float = beat - game.moments[last]
	if age < FREEZE_AGE:
		return age
	return FREEZE_AGE + maxf(beat - DojoChart.FALL_BEAT, 0.0)


func _get_last() -> int:
	var next := game.get_next()
	return game.results.size() - 1 if next < 0 else next - 1


## Whether Sugi has just been hurt.
func _was_hit_lately(beat: float) -> bool:
	var last := _get_last()
	if last < 0 or not game.is_cut(last):
		return false
	if last == DojoChart.MOVES.size() - 1:
		return beat > DojoChart.FALL_BEAT
	return DojoChart.MOVES[last].y == DojoChart.Move.SPIN and beat - game.moments[last] < 1.2


func _pose_kim(texture: Texture2D, frame: int) -> void:
	_kim.frame = 0
	_kim.texture = texture
	_kim.vframes = roundi(texture.get_height() / FRAME_HEIGHT)
	_kim.frame = frame


func _put(sprite: Sprite3D, shadow: MeshInstance3D, x: float, hop: float) -> void:
	var side := -1.0 if sprite.flip_h else 1.0
	var middle := Vector3(roundf(x), FRAME_HEIGHT / 2.0 - FEET + roundf(hop), 1)
	sprite.position = middle + Vector3.RIGHT * FRAME_MIDDLE * side
	shadow.position = Vector3(roundf(x), 0.4, 0)
	shadow.scale = Vector3.ONE * (1.0 - hop / 70.0)


func _build_hall() -> void:
	var wall := _create_sprite(HALL, 1)
	wall.hframes = 1
	wall.pixel_size = WALL_PIXEL
	wall.position = Vector3(0, WALL_HEIGHT / 2.0, BACK)
	_create_floor()


func _create_floor() -> void:
	var plane := MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	# It goes on under the camera.
	mesh.size = Vector2(SIDE * 2.0, DISTANCE * 2.0)
	plane.mesh = mesh
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.albedo_texture = FLOOR
	look.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	look.uv1_scale = Vector3(mesh.size.x / 256.0, mesh.size.y / 128.0, 1)
	plane.material_override = look
	add_child(plane)


func _create_sprite(texture: Texture2D, rows: int) -> Sprite3D:
	var sprite := Sprite3D.new()
	sprite.texture = texture
	sprite.hframes = COLUMNS
	sprite.vframes = rows
	sprite.pixel_size = 1.0
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	add_child(sprite)
	return sprite
