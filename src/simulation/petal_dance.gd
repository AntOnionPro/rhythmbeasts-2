class_name PetalDance
extends RefCounted
## Combo of the song in which the drum sounds by itself and each time sends a gust of petals to
## the height of the rival. They cannot be blocked, only jumped.

const GUSTS := 3
## Beats between one and the next one, and before the first one.
const GAP_BEATS := 2
const SPEED := 40 * FightSimulation.UNITS_PER_PIXEL
## Part of a gust that hurts, from its front.
const SIZE := Vector2i(150, 170) * FightSimulation.UNITS_PER_PIXEL
## How far out of the stage they appear and end.
const MARGIN := 200 * FightSimulation.UNITS_PER_PIXEL
## Steps that the dance goes on after the last one.
const END_STEPS := 20
const STUN_STEPS := 16
const PUSH_DISTANCE := 90 * FightSimulation.UNITS_PER_PIXEL


static func start(state: FightState, owner: int, damage: int) -> void:
	state.dance_beats = GUSTS * GAP_BEATS
	state.dance_owner = owner
	state.dance_damage = damage
	state.gusts.clear()
	FanMove.recover(state.fighters[owner])


static func stop(state: FightState) -> void:
	state.dance_beats = 0
	state.gusts.clear()


## Must be called when the beat changes. Returns whether the drum sounds.
static func advance_beat(state: FightState, stage: StageData) -> bool:
	if not state.dance_beats:
		return false
	state.dance_beats -= 1
	if state.dance_beats % GAP_BEATS:
		return false
	_add_gust(state, stage)
	return true


## Returns whether some gust has to hurt the rival in this step.
static func move(state: FightState, stage: StageData, rival: Rect2i) -> bool:
	var has_reached := false
	for gust in state.gusts:
		gust.x += gust.side * SPEED
		if not gust.has_hit and get_area(gust).intersects(rival):
			gust.has_hit = true
			has_reached = true
	var right := stage.width * FightSimulation.UNITS_PER_PIXEL + MARGIN
	state.gusts = state.gusts.filter(
		func(gust: PetalGust) -> bool: return gust.x >= -MARGIN and gust.x <= right
	)
	return has_reached


static func get_area(gust: PetalGust) -> Rect2i:
	var left := gust.x - SIZE.x if gust.side > 0 else gust.x
	return Rect2i(Vector2i(left, gust.y - SIZE.y), SIZE)


## It comes from the side of the one who dances, over the floor of the rival.
static func _add_gust(state: FightState, stage: StageData) -> void:
	var rival := state.fighters[1 - state.dance_owner]
	var gust := PetalGust.new()
	gust.side = 1 if rival.x >= state.fighters[state.dance_owner].x else -1
	gust.x = -MARGIN
	if gust.side < 0:
		gust.x = stage.width * FightSimulation.UNITS_PER_PIXEL + MARGIN
	gust.y = stage.get_floor_y(rival.x, rival.y)
	state.gusts.append(gust)
