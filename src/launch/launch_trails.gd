class_name LaunchTrails
extends Node2D
## Each fighter paints the black hole with its own style. The paint does not stay where it is: it
## turns with the rest and falls into the hole.

const CHEST := Vector2(0, -30)
const SIZE := 0.72
const FLYING_SIZE := 1.0
const BURST_SIZE := 1.6
const MOVING_DROPS := 26.0
const FLYING_DROPS := 70.0
const HIT_DROPS := 14.0
const BURST_DROPS := 46.0
## Pixels of the screen per second from which it leaves drops.
const MIN_SPEED := 150.0
const TURN := 0.13
const FALL := 9.0
const PULL := 520.0
const VISITOR_PULL := 2600.0
const DONE := 24.0

var canvas: StyleCanvas

var _characters: Array[CharacterData] = []
var _brushes: Array[StyleBrush] = []
var _drops := StyleDrops.new()
var _places: Array[Vector2] = []


func set_characters(characters: Array[CharacterData]) -> void:
	_characters = characters
	add_child(_drops)
	for character in characters:
		var brush := StyleBrush.new()
		brush.kind = character.art_style as ArtStyle.Kind
		_brushes.append(brush)
		_places.append(Vector2.INF)


func advance(delta: float, state: LaunchState, stage: BlackHoleView) -> void:
	if not canvas.trail or delta <= 0.0:
		return
	_move_paint(delta, stage.lens)
	for fighter in state.fighters:
		var i := fighter.index
		if fighter.status == LaunchFighter.Status.OUT:
			_places[i] = Vector2.INF
			continue
		var place := stage.get_seen(Vector2(fighter.x, fighter.y) + CHEST * LaunchStage.ART)
		var is_flying := fighter.status == LaunchFighter.Status.LAUNCHED
		_brushes[i].advance(
			delta, canvas, place / BlackHoleView.PIXEL, FLYING_SIZE if is_flying else SIZE
		)
		if _places[i].is_finite() and place.distance_to(_places[i]) > MIN_SPEED * delta:
			var amount := FLYING_DROPS if is_flying else MOVING_DROPS
			_drops.splash(place, amount * delta, _characters[i], 0.55)
		_places[i] = place


## [param at] is in pixels of the art. A launch paints much more than a hit.
func burst(index: int, at: Vector2, is_launch: bool) -> void:
	_drops.splash(
		at * BlackHoleView.PIXEL,
		BURST_DROPS if is_launch else HIT_DROPS,
		_characters[index],
		1.6 if is_launch else 1.1
	)
	if is_launch:
		canvas.stamp(at, StyleBrush.RADIUS * BURST_SIZE, _brushes[index].kind)


func _move_paint(delta: float, lens: BlackHoleLens) -> void:
	canvas.trail.drift(
		func(place: Vector2) -> Vector2:
			var away := (place - BlackHoleLens.HOLE).rotated(-TURN * delta)
			place = BlackHoleLens.HOLE + away - away.normalized() * FALL * delta
			place.x += lens.side * lens.pull * PULL * delta
			if lens.visitor_size <= 0.0:
				return place
			var way := lens.visitor - place
			var step := VISITOR_PULL * delta / maxf(way.length(), DONE)
			return place + way.normalized() * minf(step, way.length())
	)
