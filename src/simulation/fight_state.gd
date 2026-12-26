class_name FightState
extends RefCounted
## Everything needed to continue a fight from a given step.

## Training has no rounds nor time, and nobody loses.
enum Phase { TRAINING, INTRO, FIGHT, ROUND_END, MATCH_END }

const NOBODY := -1

var step := 0
var phase := Phase.TRAINING
## Steps left of the phase, if it ends by itself.
var phase_steps := 0
var round_number := 1
## Index of the fighter that won the round that has just ended, or [constant NOBODY].
var round_winner := NOBODY
var fighters: Array[FighterState] = []


## Returns whether the fighters can act.
func is_fighting() -> bool:
	return phase == Phase.TRAINING or phase == Phase.FIGHT


func copy() -> FightState:
	var other := FightState.new()
	other.step = step
	other.phase = phase
	other.phase_steps = phase_steps
	other.round_number = round_number
	other.round_winner = round_winner
	for fighter in fighters:
		other.fighters.append(fighter.copy())
	return other


## Returns every value, to compare or send states.
func to_array() -> Array:
	var values: Array = [step, phase, phase_steps, round_number, round_winner]
	for fighter in fighters:
		values.append(fighter.to_array())
	return values
