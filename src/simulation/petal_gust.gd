class_name PetalGust
extends RefCounted
## Wind full of petals that crosses the stage. In the units of the simulation.

## Its front, over the floor.
var x := 0
var y := 0
## -1 goes left, 1 goes right.
var side := 1
var has_hit := false


func copy() -> PetalGust:
	var other := PetalGust.new()
	other.x = x
	other.y = y
	other.side = side
	other.has_hit = has_hit
	return other


func to_array() -> Array:
	return [x, y, side, has_hit]
