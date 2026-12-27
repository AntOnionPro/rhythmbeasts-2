class_name FighterState
extends RefCounted
## Everything about a fighter that changes during the fight.
## Distances are in hundredths of a pixel and times in steps.

## Being in the air is being free without touching the floor.
enum Status { FREE, ATTACKING, BLOCKING, HIT, LAUNCHED, KO }
enum Contact { NONE, HIT, BLOCKED }

const MAX_HEALTH := 300

## Middle of the feet. As in Godot, y grows downwards.
var x := 0
var y := 0
var velocity_y := 0
var on_floor := true
## -1 looks left, 1 looks right.
var facing := 1
var running := false
## Direction held in the previous step, to know when a key has just been pressed.
var last_move := 0
## Direction of the last tap and steps left to repeat it and run.
var tap_direction := 0
var tap_steps := 0

var health := MAX_HEALTH
var rounds_won := 0
var status := Status.FREE
## Steps left to recover, when hit or launched.
var status_steps := 0

## Number of the attack being done, or 0.
var attack := 0
var attack_step := 0
var attack_on_time := false
var attack_contact := Contact.NONE
## Attack pressed while busy, that starts if the fighter is free soon.
var buffered_attack := 0
var buffered_on_time := false
var buffer_steps := 0
## Hits in a row on the beat.
var combo := 0
## Steps without attacking since the last hit of the combo ended.
var combo_idle_steps := 0

## Speed and steps left of the push received.
var push_speed := 0
var push_steps := 0

## Hits blocked in a row, and steps left to forget them.
var guard_hits := 0
var guard_memory_steps := 0
## Steps left without being able to block.
var guard_lock_steps := 0

## Steps left without being burnt again by the lava.
var burn_steps := 0
## Whether the next hit does nothing.
var has_hay := false


func copy() -> FighterState:
	var other := FighterState.new()
	other.x = x
	other.y = y
	other.velocity_y = velocity_y
	other.on_floor = on_floor
	other.facing = facing
	other.running = running
	other.last_move = last_move
	other.tap_direction = tap_direction
	other.tap_steps = tap_steps
	other.health = health
	other.rounds_won = rounds_won
	other.status = status
	other.status_steps = status_steps
	other.attack = attack
	other.attack_step = attack_step
	other.attack_on_time = attack_on_time
	other.attack_contact = attack_contact
	other.buffered_attack = buffered_attack
	other.buffered_on_time = buffered_on_time
	other.buffer_steps = buffer_steps
	other.combo = combo
	other.combo_idle_steps = combo_idle_steps
	other.push_speed = push_speed
	other.push_steps = push_steps
	other.guard_hits = guard_hits
	other.guard_memory_steps = guard_memory_steps
	other.guard_lock_steps = guard_lock_steps
	other.burn_steps = burn_steps
	other.has_hay = has_hay
	return other


## Returns every value, to compare or send states.
func to_array() -> Array:
	return [
		x,
		y,
		velocity_y,
		on_floor,
		facing,
		running,
		last_move,
		tap_direction,
		tap_steps,
		health,
		rounds_won,
		status,
		status_steps,
		attack,
		attack_step,
		attack_on_time,
		attack_contact,
		buffered_attack,
		buffered_on_time,
		buffer_steps,
		combo,
		combo_idle_steps,
		push_speed,
		push_steps,
		guard_hits,
		guard_memory_steps,
		guard_lock_steps,
		burn_steps,
		has_hay,
	]
