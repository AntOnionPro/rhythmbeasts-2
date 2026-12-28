class_name FireballData
extends SpecialData
## Values of a special move that is charged by holding both keys and then thrown. The longer it
## is charged, the more bar it spends and the more it hurts.
##
## From [SpecialData] it uses the bar, the push and the times of the end.

@export_group("Charge")
## It cannot be thrown before this.
@export var min_charge_steps := 20
## It spends the whole bar.
@export var max_charge_steps := 80
@export var min_damage := 12
@export var max_damage := 50

@export_group("Ball")
## Pixels per second.
@export var ball_speed := 1500
@export var ball_size := Vector2i(90, 90)
@export var ball_altitude := 105


func has_swipes() -> bool:
	return false


## Returns the bar that each step of charge spends.
func get_step_cost() -> int:
	@warning_ignore("integer_division")
	return SpecialMove.FULL / max_charge_steps


func get_damage(charge_steps: int) -> int:
	var charged := charge_steps - min_charge_steps
	@warning_ignore("integer_division")
	return (
		min_damage
		+ (max_damage - min_damage) * charged / maxi(max_charge_steps - min_charge_steps, 1)
	)
