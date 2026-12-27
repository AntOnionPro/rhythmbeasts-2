class_name FanState
extends RefCounted
## A fan of a fighter, that is thrown and has to be picked up. In the units of the simulation.

enum Status {
	HELD,
	FLYING,
	## Without hurting anybody.
	FALLING,
	LANDED,
	## Going back by itself to the hand of its owner.
	RETURNING,
}

var status := Status.HELD
## Its middle, or the floor under it when it has landed.
var x := 0
var y := 0
var speed := 0
var fall_speed := 0
## Steps since the status started.
var steps := 0
## Steps since it hit, or 0 if the impact is not seen anymore, and where.
var burst_steps := 0
var burst_x := 0
var burst_y := 0


func change(new_status: Status) -> void:
	status = new_status
	steps = 0


func copy() -> FanState:
	var other := FanState.new()
	other.status = status
	other.x = x
	other.y = y
	other.speed = speed
	other.fall_speed = fall_speed
	other.steps = steps
	other.burst_steps = burst_steps
	other.burst_x = burst_x
	other.burst_y = burst_y
	return other


func to_array() -> Array:
	return [status, x, y, speed, fall_speed, steps, burst_steps, burst_x, burst_y]
