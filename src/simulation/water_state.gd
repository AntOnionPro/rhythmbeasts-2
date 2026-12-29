class_name WaterState
extends RefCounted
## The bubble and the wave of a fighter, in units of the simulation.

## Middle of the bubble, its speed, or 0 if there is none, and steps since it was thrown.
var bubble_x := 0
var bubble_y := 0
var bubble_speed := 0
var bubble_steps := 0
## Steps since it burst, or 0 if that is not seen anymore.
var burst_steps := 0
## Middle of the bottom of the wave, its speed, or 0 if there is none, and steps since it started.
var wave_x := 0
var wave_y := 0
var wave_speed := 0
var wave_steps := 0
var wave_has_hit := false


func copy() -> WaterState:
	var other := WaterState.new()
	other.bubble_x = bubble_x
	other.bubble_y = bubble_y
	other.bubble_speed = bubble_speed
	other.bubble_steps = bubble_steps
	other.burst_steps = burst_steps
	other.wave_x = wave_x
	other.wave_y = wave_y
	other.wave_speed = wave_speed
	other.wave_steps = wave_steps
	other.wave_has_hit = wave_has_hit
	return other


func to_array() -> Array:
	return [
		bubble_x,
		bubble_y,
		bubble_speed,
		bubble_steps,
		burst_steps,
		wave_x,
		wave_y,
		wave_speed,
		wave_steps,
		wave_has_hit,
	]
