class_name FightState
extends RefCounted
## Everything needed to continue a fight from a given step.

var step := 0
var fighters: Array[FighterState] = []


func copy() -> FightState:
	var other := FightState.new()
	other.step = step
	for fighter in fighters:
		other.fighters.append(fighter.copy())
	return other


## Returns every value, to compare or send states.
func to_array() -> Array:
	var values: Array = [step]
	for fighter in fighters:
		values.append(fighter.to_array())
	return values
