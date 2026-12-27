class_name WindState
extends RefCounted
## The whirl and the gust of a fighter, in units of the simulation.

## Middle of its bottom, and steps since it appeared, or 0 if there is none.
var whirl_x := 0
var whirl_y := 0
var whirl_steps := 0
var whirl_has_hit := false
## Middle of the gust, its speed, or 0 if there is none, and steps since it was blown.
var gust_x := 0
var gust_y := 0
var gust_speed := 0
var gust_steps := 0


func copy() -> WindState:
	var other := WindState.new()
	other.whirl_x = whirl_x
	other.whirl_y = whirl_y
	other.whirl_steps = whirl_steps
	other.whirl_has_hit = whirl_has_hit
	other.gust_x = gust_x
	other.gust_y = gust_y
	other.gust_speed = gust_speed
	other.gust_steps = gust_steps
	return other


func to_array() -> Array:
	return [
		whirl_x,
		whirl_y,
		whirl_steps,
		whirl_has_hit,
		gust_x,
		gust_y,
		gust_speed,
		gust_steps,
	]
