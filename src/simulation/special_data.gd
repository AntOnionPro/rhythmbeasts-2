class_name SpecialData
extends Resource
## Values of the special move of a character and of the bar that it spends.
##
## Times are in steps of the simulation (60 per second) and distances in pixels.

@export_group("Bar")
## Hits on the beat, from the third one of a combo, that fill the bar.
@export var hits_to_fill := 8
## How long the whole bar lasts.
@export var duration_steps := 120
## Part of the bar that the lava gives when it burns the fighter.
@export_range(0, 100, 5, "suffix:%") var burn_percent := 0

@export_group("Swipes")
@export var damage := 3
## Steps before the first swipe.
@export var startup_steps := 4
## Between two swipes at least, no matter how fast the keys are pressed.
@export var swipe_steps := 6
## The move ends if this long passes without the other key.
@export var max_gap_steps := 14
@export var reach := 90
@export var height := 100
## Distance from the feet to the middle of the hit area.
@export var altitude := 110

@export_group("Movement")
## Pixels per second.
@export var speed := 720
@export var blocked_speed := 240
## How far the rival is thrown at the end.
@export var knockback := 80
@export var stun_steps := 18
## Steps to be free again. More if nobody was hit.
@export var recovery_steps := 10
@export var miss_steps := 30


## Whether it is two keys pressed in turns. The other special moves have their own rules.
func has_swipes() -> bool:
	return true
