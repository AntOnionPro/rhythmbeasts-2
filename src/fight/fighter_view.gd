class_name FighterView
extends Node2D
## Shows a fighter with its art, or as a box if it does not have any yet.

const FLASH_TIME := 0.15
## For hits that come one right after the other.
const SHORT_FLASH_TIME := 0.04
const FACE_SIZE := Vector2(26, 26)
const HIT_AREA_COLOR := Color("ffdc4a")
const SHIELD_COLOR := Color("8fd8ff")
const STUNNED_TINT := Color(1, 1, 1, 0.5)
## Arrow over the puddle from which a hidden fighter will come out.
const ARROW_Y := -60.0
const ARROW_SIZE := Vector2(42, 48)
const ARROW_BOUNCE := 18.0
const ARROW_EDGE := 9.0
## Over the ears.
const SIGNS_Y := -220.0
const NO_GUARD_COLOR := Color("ff5a5a")

@export var color := Color.WHITE

## Art of the fighter. It may be empty.
var skin: FighterSkin
## Shows the box and the hit area even if there is art.
var shows_boxes := false
## Only to show its hit area.
var special: SpecialData
var beat := 0.0

var _fighter: FighterState
var _attack: AttackData
var _flash_color := Color.TRANSPARENT
var _lines := SpeedLines.new()
var _fire := BodyFire.new()


func _ready() -> void:
	add_child(_lines)
	move_child(_lines, 0)
	add_child(_fire)


## [param outline] is for who wants to see the color of the player around it.
func set_character(character: CharacterData, is_alternate: bool, outline: Color) -> void:
	skin = character.skin.instantiate()
	add_child(skin)
	move_child(_fire, -1)
	skin.set_look(character, is_alternate, outline)
	_lines.set_character(character)


## Places the box between two states, since the screen may be faster than the simulation.
## [param attack] is the data of the attack being done, or null.
func show_state(
	previous: FighterState, current: FighterState, weight: float, attack: AttackData
) -> void:
	var from := Vector2(previous.x, previous.y)
	var to := Vector2(current.x, current.y)
	position = from.lerp(to, weight) / FightSimulation.UNITS_PER_PIXEL
	_fighter = current
	_attack = attack
	if skin:
		var moved := float(current.x - previous.x) / FightSimulation.UNITS_PER_PIXEL
		skin.show_state(current, attack, moved, beat)
		_fire.show_state(current)
		_lines.show_speed(_get_own_speed(moved), get_process_delta_time())
	queue_redraw()


## Being pushed is not running.
func _get_own_speed(moved: float) -> float:
	return moved if _fighter.status == FighterState.Status.FREE else 0.0


func flash(flash_color: Color, time := FLASH_TIME) -> void:
	_set_flash(flash_color)
	await get_tree().create_timer(time).timeout
	_set_flash(Color.TRANSPARENT)


func _set_flash(flash_color: Color) -> void:
	_flash_color = Color(flash_color, flash_color.a * Settings.get_flash_strength())
	if skin:
		skin.set_flash(flash_color)


func _draw() -> void:
	if not _fighter:
		return
	if Burrow.is_hidden(_fighter):
		_draw_arrow()
		return
	var body := _to_local_rect(FightSimulation.get_body_rect(_fighter))
	if shows_boxes or not skin:
		_draw_boxes(body)
	if _fighter.status == FighterState.Status.BLOCKING:
		_draw_shield(body)
	elif _fighter.guard_lock_steps and _fighter.status != FighterState.Status.KO:
		# A line that gets shorter until it can block again.
		var locked := FightSimulation.LAUNCH_STEPS + FightSimulation.GUARD_LOCK_STEPS
		var width := body.size.x * _fighter.guard_lock_steps / locked
		draw_rect(Rect2(-width / 2, SIGNS_Y - 32, width, 10), NO_GUARD_COLOR)


## It goes down with each beat.
func _draw_arrow() -> void:
	var tip := Vector2(0, ARROW_Y - ARROW_BOUNCE * absf(sin(beat * PI)))
	for edge: float in [ARROW_EDGE, 0.0]:
		var half := ARROW_SIZE.x + edge * 1.6
		var top := tip.y - ARROW_SIZE.y - edge
		var points: PackedVector2Array = [
			Vector2(-half, top), Vector2(half, top), tip + Vector2(0, edge * 1.6)
		]
		draw_colored_polygon(points, Color.BLACK if edge else color)


func _draw_boxes(body: Rect2) -> void:
	if _fighter.status == FighterState.Status.KO:
		_draw_knocked_out(body.size)
		return
	if _attack:
		_draw_attack(_to_local_rect(FightSimulation.get_attack_rect(_fighter, _attack)))
	var has_area := special and special.has_swipes()
	if has_area and SpecialMove.is_active(_fighter):
		var area := _to_local_rect(SpecialMove.get_area(_fighter, special))
		draw_rect(area, Color(HIT_AREA_COLOR, 0.35), false, 3.0)
	draw_rect(body, _get_body_color())
	draw_rect(body, Color.BLACK, false, 6.0)
	# A square on the side it is looking at.
	var side := _fighter.facing * (body.size.x / 2 - FACE_SIZE.x)
	var face := Vector2(side, -body.size.y * 0.8)
	draw_rect(Rect2(face - FACE_SIZE / 2, FACE_SIZE), Color.BLACK)


## Lies on the floor.
func _draw_knocked_out(size: Vector2) -> void:
	var body := Rect2(-size.y / 2, -size.x, size.y, size.x)
	draw_rect(body, color.darkened(0.4))
	draw_rect(body, Color.BLACK, false, 6.0)


## The area is filled only while it can hit.
func _draw_attack(area: Rect2) -> void:
	if _attack.is_active(_fighter.attack_step):
		draw_rect(area, Color(HIT_AREA_COLOR, 0.8))
	else:
		draw_rect(area, Color(HIT_AREA_COLOR, 0.35), false, 3.0)


## Each blocked hit takes a piece of the shield. It is over the head to be always visible.
func _draw_shield(body: Rect2) -> void:
	var piece := body.size.x / FightSimulation.GUARD_HITS
	for i in FightSimulation.GUARD_HITS - _fighter.guard_hits:
		var x := body.position.x + piece * i + 2
		draw_rect(Rect2(x, SIGNS_Y - 40, piece - 4, 18), SHIELD_COLOR)


func _get_body_color() -> Color:
	match _fighter.status:
		FighterState.Status.HIT, FighterState.Status.LAUNCHED:
			return color.blend(_flash_color).blend(STUNNED_TINT)
	return color.blend(_flash_color)


func _to_local_rect(rect: Rect2i) -> Rect2:
	var origin := Vector2(_fighter.x, _fighter.y)
	return Rect2(
		(Vector2(rect.position) - origin) / FightSimulation.UNITS_PER_PIXEL,
		Vector2(rect.size) / FightSimulation.UNITS_PER_PIXEL
	)
