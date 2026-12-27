class_name MatchStats
extends RefCounted
## Counts what each fighter did in a match, to show it at the end. It only reads the fight.

## Steps of fight, without the introductions nor the end of each round.
var steps := 0
var best_combos: Array[int] = [0, 0]
var damage_received: Array[int] = [0, 0]

var _presses: Array[int] = [0, 0]
var _presses_on_time: Array[int] = [0, 0]


## Must be called after each step, with the state that there was before it.
func add_step(previous: FightState, current: FightState, events: Array[FightEvent]) -> void:
	if previous.phase != FightState.Phase.FIGHT:
		return
	steps += 1
	for i in current.fighters.size():
		best_combos[i] = maxi(best_combos[i], current.fighters[i].combo)
		damage_received[i] += maxi(previous.fighters[i].health - current.fighters[i].health, 0)
	for event in events:
		if event.type == FightEvent.Type.PRESS:
			_presses[event.fighter] += 1
			if event.timing == BeatJudge.Timing.ON_TIME:
				_presses_on_time[event.fighter] += 1


## Returns how many of each hundred attacks were pressed on the beat.
func get_on_time_percent(fighter: int) -> int:
	return roundi(100.0 * _presses_on_time[fighter] / maxi(_presses[fighter], 1))


## Returns the minutes and seconds of fight.
func get_time_text() -> String:
	@warning_ignore("integer_division")
	var seconds := steps / FightSimulation.STEPS_PER_SECOND
	@warning_ignore("integer_division")
	return "%d:%02d" % [seconds / 60, seconds % 60]
