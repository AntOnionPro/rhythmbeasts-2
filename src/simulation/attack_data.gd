class_name AttackData
extends Resource
## Values of an attack. They never change during a fight.
##
## Times are in steps of the simulation (60 per second) and distances in pixels.

@export var damage := 10
## Steps before the attack can connect.
@export var startup_steps := 4
## Steps in which it can connect.
@export var active_steps := 4
## Steps to be free again. If it connects, the next attack can interrupt them.
@export var recovery_steps := 10
## How far it gets from the edge of the body.
@export var reach := 90
@export var height := 60
## Distance from the feet to the middle of the hit area.
@export var altitude := 150
## How far it pushes the rival. Half if they block.
@export var knockback := 40
## Steps in which the rival cannot do anything.
@export var stun_steps := 12
## Speed at which it sends down a rival who is in the air, or 0 to keep them there.
@export var slam_speed := 0


## Returns how far it gets in a step.
func get_reach(_step: int) -> int:
	return reach


func is_active(step: int) -> bool:
	return step > startup_steps and step <= startup_steps + active_steps


func is_last_active(step: int) -> bool:
	return step == startup_steps + active_steps


func is_finished(step: int) -> bool:
	return step >= startup_steps + active_steps + recovery_steps
