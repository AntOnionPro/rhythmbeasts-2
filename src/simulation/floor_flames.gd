class_name FloorFlames
extends RefCounted
## Flames of a combo of the song. They burn one floor after another, starting with the one of
## the rival, who can jump to a different one.

enum Phase { NONE, WARNING, BURNING }

## Floors that burn, and steps that each one does.
const FLOORS := 3
const BURNING_STEPS := 2 * FightSimulation.STEPS_PER_SECOND
## Sparks before each one. The ones of the next floor start before the current one ends.
const WARNING_STEPS := 30
const TOTAL_STEPS := WARNING_STEPS + FLOORS * BURNING_STEPS
## Steps that the fighter who starts them keeps the arms up.
const CAST_STEPS := 36
## How far over the floor they burn the feet.
const HEIGHT := 90 * FightSimulation.UNITS_PER_PIXEL
const STUN_STEPS := 16
const LIFT := 1500
## Smaller floors only burn if the rival is on them.
const MIN_WIDTH := 300


static func start(state: FightState, owner: int, stage: StageData) -> void:
	state.flame_steps = 1
	state.flame_owner = owner
	state.flame_has_hit = false
	state.flame_floors = [_find_floor(stage, state.fighters[1 - owner])] as Array[int]


static func stop(state: FightState) -> void:
	state.flame_steps = 0
	state.flame_floors.clear()


static func advance(state: FightState, stage: StageData) -> void:
	if not state.flame_steps:
		return
	state.flame_steps += 1
	if state.flame_steps > TOTAL_STEPS:
		stop(state)
		return
	var count := state.flame_floors.size()
	if count < FLOORS and state.flame_steps > count * BURNING_STEPS:
		state.flame_floors.append(_choose_next(state, stage))
	if get_step(state, get_burning(state)) == WARNING_STEPS + 1:
		state.flame_has_hit = false


## Returns the steps since the sparks of a floor started. [param index] is its place in
## [member FightState.flame_floors].
static func get_step(state: FightState, index: int) -> int:
	return state.flame_steps - index * BURNING_STEPS


static func get_phase(state: FightState, index: int) -> Phase:
	var step := get_step(state, index)
	if not state.flame_steps or step <= 0 or step > WARNING_STEPS + BURNING_STEPS:
		return Phase.NONE
	return Phase.WARNING if step <= WARNING_STEPS else Phase.BURNING


## Returns the place in [member FightState.flame_floors] of the one that burns now, or -1.
static func get_burning(state: FightState) -> int:
	for i in state.flame_floors.size():
		if get_phase(state, i) == Phase.BURNING:
			return i
	return -1


## Returns whether the floor that burns has to hurt a fighter now. Only once per floor.
static func reaches(state: FightState, stage: StageData, fighter: FighterState) -> bool:
	var index := get_burning(state)
	return index >= 0 and not state.flame_has_hit and is_over(state, stage, fighter, index)


static func is_over(state: FightState, stage: StageData, fighter: FighterState, index: int) -> bool:
	var floor_rect := stage.get_floors()[state.flame_floors[index]]
	var top := floor_rect.position.y * FightSimulation.UNITS_PER_PIXEL
	return fighter.y <= top and fighter.y > top - HEIGHT and stage.is_over(floor_rect, fighter.x)


## The floor under the feet, even if it is in the air.
static func _find_floor(stage: StageData, fighter: FighterState) -> int:
	var top := stage.get_floor_y(fighter.x, fighter.y)
	var floors := stage.get_floors()
	for i in range(floors.size() - 1, 0, -1):
		if floors[i].position.y * FightSimulation.UNITS_PER_PIXEL == top:
			if stage.is_over(floors[i], fighter.x):
				return i
	return 0


## Follows the rival. If their floor has already burned, the closest of the others is the next.
static func _choose_next(state: FightState, stage: StageData) -> int:
	var rival := state.fighters[1 - state.flame_owner]
	var current := _find_floor(stage, rival)
	if current not in state.flame_floors:
		return current
	var floors := stage.get_floors()
	var feet := Vector2i(rival.x, rival.y) / FightSimulation.UNITS_PER_PIXEL
	var best := current
	var best_distance := -1
	for i in floors.size():
		if i in state.flame_floors or floors[i].size.x < MIN_WIDTH:
			continue
		var closest_x := clampi(feet.x, floors[i].position.x, floors[i].end.x)
		var distance := absi(closest_x - feet.x) + absi(floors[i].position.y - feet.y)
		if best_distance < 0 or distance < best_distance:
			best = i
			best_distance = distance
	return best
