class_name WaterData
extends SpecialData
## Values of a special move that throws a slow bubble with one key and a wave with the other one.
##
## From [SpecialData] it uses the bar, the times, and the damage and the push of the bubble.

@export_group("Bubble")
## Part of the bar that each one spends.
@export_range(0, 100, 5, "suffix:%") var cost_percent := 50
## Pixels per second.
@export var bubble_speed := 660
@export var bubble_distance := 1200
@export var bubble_size := Vector2i(130, 130)
@export var bubble_altitude := 110
## Speed at which it lifts who is hit, in units of the simulation per step.
@export var bubble_lift := 1700

@export_group("Wave")
@export var wave_damage := 15
@export var wave_speed := 1080
@export var wave_distance := 900
@export var wave_size := Vector2i(210, 120)
## It carries the rival away.
@export var wave_knockback := 320


func has_swipes() -> bool:
	return false


func get_cost() -> int:
	@warning_ignore("integer_division")
	return SpecialMove.FULL * cost_percent / 100
