class_name SkyHunt
extends RefCounted
## Combo of the song in which the fighter flies out of the screen. Its shadow follows the rival,
## stops one beat before each dive, and whoever is still there is hit. It cannot be blocked.

## Beats that it lasts. It dives three beats after the start and then every two.
const BEATS := 7
const DIVES := 3
const TAKEOFF_STEPS := 20
## Steps from being out of the screen to the floor, in which it hits, and to be out again.
const DIVE_STEPS := 7
const HIT_STEPS := 4
const RISE_STEPS := 14
## From the floor to where it is not seen.
const ALTITUDE := 1300 * FightSimulation.UNITS_PER_PIXEL
const SHADOW_SPEED := 1800
const SIZE := Vector2i(120, 260) * FightSimulation.UNITS_PER_PIXEL
const STUN_STEPS := 16


static func start(state: FightState, owner: int, damage: int) -> void:
	state.hunt_beats = BEATS
	state.hunt_owner = owner
	state.hunt_damage = damage
	state.hunt_steps = 0
	state.hunt_has_hit = false
	var fighter := state.fighters[owner]
	fighter.status_steps = TAKEOFF_STEPS
	fighter.running = false
	fighter.push_steps = 0


static func is_hunting(fighter: FighterState) -> bool:
	return fighter.status == FighterState.Status.HUNTING


## Whether the shadow has already chosen where to fall.
static func is_locked(state: FightState) -> bool:
	if state.hunt_steps:
		return state.hunt_steps <= DIVE_STEPS + HIT_STEPS
	return state.hunt_beats < BEATS - 1 and state.hunt_beats % 2 == 1


## Must be called when the beat changes.
static func advance_beat(state: FightState) -> void:
	if not state.hunt_beats:
		return
	state.hunt_beats -= 1
	if state.hunt_beats < DIVES * 2 - 1 and state.hunt_beats % 2 == 0:
		state.hunt_steps = 1
		state.hunt_has_hit = false


## Must be called on each step. Returns whether it has to hurt the rival in this one.
static func advance(state: FightState, stage: StageData, rival: Rect2i) -> bool:
	var fighter := state.fighters[state.hunt_owner]
	if not is_locked(state):
		_follow(fighter, state.fighters[1 - state.hunt_owner], stage)
	fighter.velocity_y = 0
	fighter.on_floor = true
	if not state.hunt_steps:
		fighter.status_steps = maxi(fighter.status_steps - 1, 0)
		@warning_ignore("integer_division")
		fighter.altitude = ALTITUDE - ALTITUDE * fighter.status_steps / TAKEOFF_STEPS
		return false
	fighter.status_steps = 0
	fighter.altitude = _get_dive_altitude(state.hunt_steps)
	var hits := state.hunt_steps >= DIVE_STEPS and state.hunt_steps < DIVE_STEPS + HIT_STEPS
	var has_reached := hits and not state.hunt_has_hit and get_area(fighter).intersects(rival)
	state.hunt_has_hit = state.hunt_has_hit or has_reached
	state.hunt_steps += 1
	if state.hunt_steps == DIVE_STEPS + HIT_STEPS and not state.hunt_beats:
		stop(state, stage)
	elif state.hunt_steps > DIVE_STEPS + HIT_STEPS + RISE_STEPS:
		state.hunt_steps = 0
	return has_reached


## It lands where its shadow is.
static func stop(state: FightState, stage: StageData) -> void:
	if state.hunt_owner == FightState.NOBODY:
		return
	var fighter := state.fighters[state.hunt_owner]
	if is_hunting(fighter):
		fighter.status = FighterState.Status.FREE
		HitEffects.make_room(fighter, state.fighters[1 - state.hunt_owner], stage)
	fighter.altitude = 0
	state.hunt_owner = FightState.NOBODY
	state.hunt_beats = 0
	state.hunt_steps = 0


## Returns the area that a dive hits, over its shadow.
static func get_area(fighter: FighterState) -> Rect2i:
	@warning_ignore("integer_division")
	return Rect2i(Vector2i(fighter.x - SIZE.x / 2, fighter.y - SIZE.y), SIZE)


static func _follow(fighter: FighterState, rival: FighterState, stage: StageData) -> void:
	if fighter.status_steps:
		return
	fighter.x += clampi(rival.x - fighter.x, -SHADOW_SPEED, SHADOW_SPEED)
	fighter.y = stage.get_floor_y(rival.x, rival.y)


static func _get_dive_altitude(step: int) -> int:
	if step < DIVE_STEPS:
		@warning_ignore("integer_division")
		return ALTITUDE * (DIVE_STEPS - step) / DIVE_STEPS
	var rise := maxi(step - DIVE_STEPS - HIT_STEPS, 0)
	@warning_ignore("integer_division")
	return ALTITUDE * rise / RISE_STEPS
