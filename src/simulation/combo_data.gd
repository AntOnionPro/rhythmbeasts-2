class_name ComboData
extends AttackData
## Combo of always the same keys, that works in every stage. Its values are the ones of its last
## hit, that is a move of its own instead of the usual attack.

## What the last hit does, apart from its damage and its push.
enum Effect {
	NONE,
	## Goes over the rival and falls behind them.
	BEHIND,
	## Throws the rival up, to go on hitting them in the air.
	LIFT,
	## Throws the rival over the fighter, and they fall on the other side.
	OVER,
}

## The most keys that one can have.
const MAX_KEYS := 4

@export var title := ""
## What it does, for the list of moves.
@export var summary := ""
## Number of each attack. One must not be inside of another of the same character. They need two
## equal ones together and a different one: pressing always the same attack, or both in turns, has
## to be free for the combos of the song.
@export var keys: Array[int] = []
@export var effect := Effect.NONE
## Only if the previous combo was not the same one.
@export var bonus_damage := 10
## Times that it burns the rival after the hit. See [Burning].
@export var burn_hits := 0
## Whether the fans that it threw go back to its hands.
@export var calls_fans := false
## Steps in which the rival is left dizzy, without being able to do anything. See [WindMove].
@export var dizzy_steps := 0
## Whether the push lasts until it stops moving, so that the rival goes in front of it.
@export var carries := false
## Whether the rival ends beside it instead of being pushed away.
@export var pulls := false
## Number of the special move that sounds like its last hit.
@export var sound := 3
## Step from which the next attack or a jump can interrupt it, if it connected.
@export var chain_step := 24

@export_group("Movement")
## Step in which it leaves the floor or moves forward.
@export var move_step := 0
## How long it moves. If it jumps, it is back on the floor at the end.
@export var move_steps := 0
@export var move_height := 0
## If it jumps, it does not go farther than the side of the rival. Below zero, it goes away.
@export var move_distance := 0
## Speed at which the rival is thrown up, in units of the simulation.
@export var lift_speed := 0
## Steps that something thrown takes to get to its whole reach, or 0 if it is there at once.
@export var flight_steps := 0
## Step in which it starts to come back. Until then it takes the rival with it.
@export var return_step := 0


func get_reach(step: int) -> int:
	if not flight_steps:
		return reach
	@warning_ignore("integer_division")
	return reach * clampi(step - startup_steps, 0, flight_steps) / flight_steps


func is_moving(step: int) -> bool:
	return step >= move_step and step < move_step + move_steps


## Returns the speed that takes it to its height and back in its time.
func get_jump_speed() -> int:
	if not move_height:
		return 0
	@warning_ignore("integer_division")
	return 4 * move_height * FightSimulation.UNITS_PER_PIXEL / move_steps


func get_gravity() -> int:
	@warning_ignore("integer_division")
	return 2 * get_jump_speed() / move_steps
