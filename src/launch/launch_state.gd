class_name LaunchState
extends RefCounted
## Everything needed to continue a launch fight from a given step.

enum Phase { INTRO, FIGHT, END }

const NOBODY := -1

var step := 0
var phase := Phase.INTRO
## Thousandths of a beat since the fight started. It is negative during the intro.
var clock := 0
## Side to which the hole pulls, or will pull.
var pull_side := 1
## Side of the small hole, or 0 if there is none.
var visit_side := 0
var had_visit := true
var winner := NOBODY
var fighters: Array[LaunchFighter] = []
var random_seed := 1


## Returns a number from 0 to [param limit], without including it.
func next_random(limit: int) -> int:
	random_seed = (random_seed * 1_103_515_245 + 12_345) & 0x7fffffff
	return (random_seed >> 8) % limit


func copy() -> LaunchState:
	var other := LaunchState.new()
	other.step = step
	other.phase = phase
	other.clock = clock
	other.pull_side = pull_side
	other.visit_side = visit_side
	other.had_visit = had_visit
	other.winner = winner
	other.random_seed = random_seed
	for fighter in fighters:
		other.fighters.append(fighter.copy())
	return other


## Returns every value, to compare or send states.
func to_array() -> Array:
	var values: Array = [step, phase, clock, pull_side, visit_side, had_visit, winner, random_seed]
	for fighter in fighters:
		values.append(fighter.to_array())
	return values
