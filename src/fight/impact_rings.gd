class_name ImpactRings
extends Node2D
## Rings of air, or of what each character has, that the last hit of a combo opens. There is one
## after another and each one is bigger, towards where the rival goes.

const AIR := preload("res://assets/effects/impact_ring.png")
const FRAMES := 7
const SIZES := 3
const FRAME_TIME := 0.045
## Seconds and pixels between two of them.
const GAP_TIME := 0.05
const GAP := 78.0
## Middle of the ring in its frame, in pixels of the art.
const CENTER := Vector2(44, 64)
## Middle of the body, from the feet.
const BODY_CENTER := Vector2(0, -105)

var _time := INF
var _direction := Vector2.RIGHT
## What is seen, that may be bigger than the pixel art.
var _sheet: Texture2D = AIR
var _detail := 1.0


func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	visible = _time < GAP_TIME * (SIZES - 1) + FRAME_TIME * FRAMES
	queue_redraw()


## [param feet] is the place of who was hit, and [param direction] one of the four sides.
## [param character] is who hits.
func open(feet: Vector2, direction: Vector2, character: CharacterData) -> void:
	var art := character.rings if character.rings else AIR
	_sheet = ArtStyle.pick(art, character.art_style as ArtStyle.Kind)
	_detail = ArtStyle.get_detail(_sheet, art)
	texture_filter = ArtStyle.get_filter(true) if _sheet != art else TEXTURE_FILTER_NEAREST
	position = feet + BODY_CENTER
	_direction = direction
	_time = 0.0
	show()
	queue_redraw()


## The ones of the last hit of a combo, that go where the rival does.
func open_for(event: FightEvent, state: FightState, character: CharacterData) -> void:
	var victim := state.fighters[1 - event.fighter]
	var side := signi(victim.x - state.fighters[event.fighter].x)
	var direction := Vector2(side if side else 1, 0)
	if event.combo.lift_speed:
		direction = Vector2.UP
	elif event.combo.pulls:
		direction = -direction
	open(Vector2(victim.x, victim.y) / FightSimulation.UNITS_PER_PIXEL, direction, character)


func _draw() -> void:
	var size := _sheet.get_size() / _detail / Vector2(FRAMES, SIZES)
	for i in SIZES:
		var frame := floori((_time - i * GAP_TIME) / FRAME_TIME)
		if frame < 0 or frame >= FRAMES:
			continue
		# Only quarters of a turn, so the pixels stay straight.
		var at := _direction * GAP * i
		draw_set_transform(at, _direction.angle(), Vector2.ONE * StageView.PIXEL_SIZE)
		var source := Rect2(Vector2(frame, i) * size * _detail, size * _detail)
		draw_texture_rect_region(_sheet, Rect2(-CENTER, size), source)
