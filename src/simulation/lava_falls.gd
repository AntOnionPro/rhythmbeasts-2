class_name LavaFalls
extends RefCounted
## Rules of the lava that falls on the stage. It starts on a beat chosen at random.

enum Phase { WAITING, WARNING, FALLING }

const DAMAGE := 12
const WARNING_BEATS := 2
const FALLING_BEATS := 4
## Beats without lava, at least and at most.
const MIN_WAIT := 6
const MAX_WAIT := 16
## Steps that the lava takes to reach the floor.
const DROP_STEPS := 10
const STUN_STEPS := 12
const PUSH_DISTANCE := 200 * FightSimulation.UNITS_PER_PIXEL
const PUSH_STEPS := 10
## Steps in which it does not burn again the same fighter.
const IMMUNE_STEPS := 45


## Counts the beats left of each fall. A song that is not playing has no beats.
static func advance_beat(state: FightState, count: int, beat: int) -> void:
	state.beat_steps += 1
	if beat == state.beat:
		return
	state.beat = beat
	state.beat_steps = 0
	if state.fall_beats.size() != count:
		state.fall_beats.resize(count)
		state.fall_beats.fill(0)
	for i in count:
		state.fall_beats[i] = maxi(state.fall_beats[i] - 1, 0)
		if not state.fall_beats[i]:
			var wait := MIN_WAIT + state.next_random(MAX_WAIT - MIN_WAIT + 1)
			state.fall_beats[i] = wait + WARNING_BEATS + FALLING_BEATS


static func get_phase(state: FightState, index: int) -> Phase:
	if index >= state.fall_beats.size():
		return Phase.WAITING
	var beats := state.fall_beats[index]
	if beats > WARNING_BEATS + FALLING_BEATS:
		return Phase.WAITING
	return Phase.WARNING if beats > FALLING_BEATS else Phase.FALLING


static func is_burning(state: FightState, index: int) -> bool:
	if get_phase(state, index) != Phase.FALLING:
		return false
	return state.fall_beats[index] < FALLING_BEATS or state.beat_steps >= DROP_STEPS


## Returns the area of a fall in units of the simulation.
static func get_area(stage: StageData, index: int) -> Rect2i:
	var area := stage.lava_falls[index]
	return Rect2i(
		area.position * FightSimulation.UNITS_PER_PIXEL, area.size * FightSimulation.UNITS_PER_PIXEL
	)
