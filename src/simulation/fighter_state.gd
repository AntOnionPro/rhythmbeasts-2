class_name FighterState
extends RefCounted
## Everything about a fighter that changes during the fight.
## Distances are in hundredths of a pixel and times in steps.

## Middle of the feet. As in Godot, y grows downwards.
var x := 0
var y := 0
var velocity_y := 0
var on_floor := true
## -1 looks left, 1 looks right.
var facing := 1
var running := false
## Direction held in the previous step, to know when a key has just been pressed.
var last_move := 0
## Direction of the last tap and steps left to repeat it and run.
var tap_direction := 0
var tap_steps := 0


func copy() -> FighterState:
	var other := FighterState.new()
	other.x = x
	other.y = y
	other.velocity_y = velocity_y
	other.on_floor = on_floor
	other.facing = facing
	other.running = running
	other.last_move = last_move
	other.tap_direction = tap_direction
	other.tap_steps = tap_steps
	return other


## Returns every value, to compare or send states.
func to_array() -> Array:
	return [x, y, velocity_y, on_floor, facing, running, last_move, tap_direction, tap_steps]
