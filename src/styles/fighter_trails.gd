class_name FighterTrails
extends Node2D
## Each fighter paints the stage with its own style, also with what it throws. It only reads the
## fight, and nothing of this changes it.

## From the feet to the middle of the body, in pixels of the simulation.
const BODY_Y := -115.0
const WHIRL_Y := -140.0
## Size of each thing that is thrown, compared to a fighter.
const GUST_SIZE := 0.45
const WHIRL_SIZE := 0.72
const BALL_SIZE := 0.5
const FAN_SIZE := 0.36
const BUBBLE_SIZE := 0.55
const WAVE_SIZE := 0.6
const WAVE_Y := -70.0
const THROWN := 7
## Drops per second while moving, and the ones of each attack.
const MOVING_DROPS := 34.0
const ATTACK_DROPS := 12.0
const ATTACK_REACH := 90.0
const ATTACK_POWER := 1.2
const MOVING_POWER := 0.55
## Pixels per second from which it leaves drops.
const MIN_SPEED := 180.0

var _characters: Array[CharacterData] = []
var _stage: StageView
var _drops := StyleDrops.new()
var _bodies: Array[StyleBrush] = []
## The ones of what each fighter throws.
var _thrown: Array[Array] = []
var _places: Array[Vector2] = []
var _attacks: Array[int] = []


func _init(stage: StageView, characters: Array[CharacterData]) -> void:
	_stage = stage
	_characters = characters
	# Over the stage and behind the fighters.
	z_index = StageView.STAGE_Z
	add_child(_drops)
	for character in characters:
		_bodies.append(_create_brush(character))
		_thrown.append(
			range(THROWN).map(func(_i: int) -> StyleBrush: return _create_brush(character))
		)
		_places.append(Vector2.INF)
		_attacks.append(0)


## [param feet] are the places where the fighters are seen.
func advance(delta: float, state: FightState, feet: Array[Vector2]) -> void:
	if not Settings.has_styles or not Settings.style_strength or not delta:
		return
	for i in _characters.size():
		var fighter := state.fighters[i]
		if not Burrow.is_hidden(fighter):
			_paint_body(delta, i, fighter, feet[i])
		_paint_thrown(delta, i, fighter)


func _create_brush(character: CharacterData) -> StyleBrush:
	var brush := StyleBrush.new()
	brush.kind = character.art_style as ArtStyle.Kind
	return brush


func _paint_body(delta: float, i: int, fighter: FighterState, feet: Vector2) -> void:
	var height := float(fighter.altitude) / FightSimulation.UNITS_PER_PIXEL
	var middle := feet + Vector2(0, BODY_Y - height)
	_bodies[i].advance(delta, _stage.canvas, middle / StageView.PIXEL_SIZE)
	if _places[i].is_finite() and middle.distance_to(_places[i]) > MIN_SPEED * delta:
		_drops.splash(
			feet + Vector2(0, -height), MOVING_DROPS * delta, _characters[i], MOVING_POWER
		)
	_places[i] = middle
	if fighter.attack and not _attacks[i]:
		var hand := middle + Vector2(fighter.facing * ATTACK_REACH, 0)
		_drops.splash(hand, ATTACK_DROPS, _characters[i], ATTACK_POWER)
	_attacks[i] = fighter.attack


func _paint_thrown(delta: float, i: int, fighter: FighterState) -> void:
	var wind := fighter.wind
	if wind.gust_speed:
		_paint(delta, _thrown[i][0], wind.gust_x, wind.gust_y, GUST_SIZE)
	if wind.whirl_steps:
		_paint(delta, _thrown[i][1], wind.whirl_x, wind.whirl_y, WHIRL_SIZE, WHIRL_Y)
	if fighter.ball_speed:
		_paint(delta, _thrown[i][2], fighter.ball_x, fighter.ball_y, BALL_SIZE)
	var water := fighter.water
	if water.bubble_speed:
		_paint(delta, _thrown[i][5], water.bubble_x, water.bubble_y, BUBBLE_SIZE)
	if water.wave_speed:
		_paint(delta, _thrown[i][6], water.wave_x, water.wave_y, WAVE_SIZE, WAVE_Y)
	for hand in fighter.fans.size():
		var fan := fighter.fans[hand]
		if fan.speed:
			_paint(delta, _thrown[i][3 + hand], fan.x, fan.y, FAN_SIZE)


## [param x] and [param y] are in units of the simulation.
func _paint(delta: float, brush: StyleBrush, x: int, y: int, size: float, above := 0.0) -> void:
	var place := Vector2(x, y) / FightSimulation.UNITS_PER_PIXEL + Vector2(0, above)
	brush.advance(delta, _stage.canvas, place / StageView.PIXEL_SIZE, size)
