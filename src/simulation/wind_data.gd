class_name WindData
extends SpecialData
## Values of a special move that controls the wind: a key lifts the rival and the other stuns.
##
## From [SpecialData] it uses the bar, the push and the times. The damage is the one of falling
## after being lifted.

@export_group("Wind")
## Part of the bar that each one spends.
@export_range(0, 100, 5, "suffix:%") var cost_percent := 50

@export_group("Whirl")
## How far from the fighter it can appear.
@export var whirl_distance := 960
@export var whirl_size := Vector2i(130, 150)
## Steps that it is seen before it catches anybody, and that it lasts.
@export var whirl_delay_steps := 20
@export var whirl_steps := 36
## Steps that the rival is in the air.
@export var lift_steps := 60

@export_group("Gust")
@export var gust_damage := 5
## Pixels per second.
@export var gust_speed := 1380
@export var gust_distance := 1150
@export var gust_size := Vector2i(100, 90)
@export var gust_altitude := 70
## Steps that the rival cannot do anything, even if it is hit.
@export var gust_stun_steps := 90


func has_swipes() -> bool:
	return false


func get_cost() -> int:
	@warning_ignore("integer_division")
	return SpecialMove.FULL * cost_percent / 100
