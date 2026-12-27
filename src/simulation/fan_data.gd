class_name FanData
extends SpecialData
## Values of a special move that throws two fans, one with each key.
##
## From [SpecialData] it uses the bar, the damage, the push and the times. The recovery does not
## depend on whether they hit.

@export_group("Fans")
## Part of the bar that each one spends.
@export_range(0, 100, 5, "suffix:%") var cost_percent := 50
## Pixels per second.
@export var fan_speed := 1320
## Pixels that it flies before falling.
@export var fan_distance := 1280
@export var fan_size := Vector2i(90, 80)
@export var fan_altitude := 105


func has_swipes() -> bool:
	return false


func get_cost() -> int:
	@warning_ignore("integer_division")
	return SpecialMove.FULL * cost_percent / 100
