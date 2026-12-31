class_name FighterState
extends RefCounted
## Everything about a fighter that changes during the fight.
## Distances are in hundredths of a pixel and times in steps.

## Being in the air is being free without touching the floor.
enum Status {
	FREE,
	ATTACKING,
	BLOCKING,
	HIT,
	LAUNCHED,
	KO,
	SPECIAL,
	## Raising the arms to start a combo of the song.
	CASTING,
	DIVING,
	## Under the ground.
	BURROWED,
	EMERGING,
	## In the combo of the petals, that protect it.
	DANCING,
	## Out of the screen, looking for the rival with its shadow. See [SkyHunt].
	HUNTING,
	## In the air, held by a whirl. See [WindMove].
	LIFTED,
	## Without being able to do anything, even if it is hit.
	STUNNED,
}
enum Contact { NONE, HIT, BLOCKED }

const MAX_HEALTH := 300
## Before any attack is pressed.
const NO_HALF_BEAT := -1_000_000

## Its place in the fight, to find the data of its character.
var index := 0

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
## Steps left of the status, if it ends by itself.
var status_steps := 0

## Number of the attack being done, or 0.
var attack := 0
var attack_step := 0
## Always, in a free fight.
var attack_on_time := false
## Moment of the song for which it was pressed, in half beats.
var attack_half_beat := 0
var attack_contact := Contact.NONE
## Whether it is one of the attacks of the air.
var attack_in_air := false
## Attack pressed while busy, that starts if the fighter is free soon.
var buffered_attack := 0
var buffered_on_time := false
var buffered_half_beat := 0
var buffer_steps := 0
## Moment of the song of the last attack that was pressed, to count only one for each beat.
var pressed_half_beat := NO_HALF_BEAT
## Hits in a row on the beat.
var combo := 0
## Steps without attacking since the last hit of the combo ended.
var combo_idle_steps := 0
## Half beats of the last hits of the combo, to follow the ones of the song.
var pattern_hits: Array[int] = []
## Last attacks of the combo that connected, to follow the ones of always the same keys.
var combo_keys: Array[int] = []
## Number of the combo whose last hit is being done, or 0. See [FixedCombos].
var finisher := 0
## Number of the last one that was completed.
var last_combo := 0
## How far from its body is what a combo has thrown. It stays there while it comes back.
var thrown_distance := 0
## Hits received in the air since it left the floor. See [AirFight].
var air_hits := 0
## Whether its last hit in the air holds it up, to hit again although it falls. See [Flight].
var is_carried := false

## Speed and steps left of the push received.
var push_speed := 0
var push_steps := 0

## Hits blocked in a row, and steps left to forget them.
var guard_hits := 0
var guard_memory_steps := 0
## Steps left without being able to block.
var guard_lock_steps := 0

## Steps that it has been trying to block, for the ones who are slow to do it.
var guard_wait := 0

## Steps left without being burnt again by the lava.
var burn_steps := 0
## Steps left on fire. See [Burning].
var fire_steps := 0
## Whether the next hit does nothing.
var has_hay := false

## What it has to spend in the special move, up to [constant SpecialMove.FULL].
var meter := 0
## Part of it that comes from the lava.
var hot_meter := 0
## Last key of the special move, and steps left to press the other one.
var special_key := 0
var special_gap := 0
## Steps left until the next swipe, and whether it has been pressed.
var special_wait := 0
var special_pending := false
## Swipes done, and steps since the last one.
var special_swipes := 0
var special_step := 0
var special_contact := Contact.NONE
## Steps left to be free after the move.
var special_rest := 0
## Speed at which the special move of the rival takes it.
var drag_speed := 0

## Steps that it has been charging its fire.
var charge_steps := 0
## Fire already thrown: its middle, its speed, or 0 if there is none, and its steps of charge.
var ball_x := 0
var ball_y := 0
var ball_speed := 0
var ball_power := 0
## Steps since it hit, or 0 if it is not seen anymore.
var ball_burst_steps := 0

## Times that it has gone under the ground in this round, and beats left to come out.
var burrow_count := 0
var burrow_beats := 0

## The ones that it throws, if its character has them. See [FanMove].
var fans: Array[FanState] = [FanState.new(), FanState.new()]

## Whether it has already jumped in the air, and whether it is falling slowly. See [Flight].
var has_air_jumped := false
var is_gliding := false
## How far over its shadow it is while it hunts.
var altitude := 0
## Steps since a whirl lifted it.
var lift_steps := 0
var wind := WindState.new()
## Whether its feet are deep in the water of the stage. See [Swim].
var is_in_water := false
var water := WaterState.new()


func copy() -> FighterState:
	var other := FighterState.new()
	other.index = index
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
	other.attack_half_beat = attack_half_beat
	other.attack_contact = attack_contact
	other.attack_in_air = attack_in_air
	other.buffered_attack = buffered_attack
	other.buffered_on_time = buffered_on_time
	other.buffered_half_beat = buffered_half_beat
	other.buffer_steps = buffer_steps
	other.pressed_half_beat = pressed_half_beat
	other.combo = combo
	other.combo_idle_steps = combo_idle_steps
	other.pattern_hits = pattern_hits.duplicate()
	other.combo_keys = combo_keys.duplicate()
	other.finisher = finisher
	other.last_combo = last_combo
	other.thrown_distance = thrown_distance
	other.air_hits = air_hits
	other.is_carried = is_carried
	other.push_speed = push_speed
	other.push_steps = push_steps
	other.guard_hits = guard_hits
	other.guard_memory_steps = guard_memory_steps
	other.guard_lock_steps = guard_lock_steps
	other.burn_steps = burn_steps
	other.fire_steps = fire_steps
	other.has_hay = has_hay
	other.meter = meter
	other.hot_meter = hot_meter
	other.special_key = special_key
	other.special_gap = special_gap
	other.special_wait = special_wait
	other.special_pending = special_pending
	other.special_swipes = special_swipes
	other.special_step = special_step
	other.special_contact = special_contact
	other.special_rest = special_rest
	other.drag_speed = drag_speed
	other.guard_wait = guard_wait
	other.charge_steps = charge_steps
	other.ball_x = ball_x
	other.ball_y = ball_y
	other.ball_speed = ball_speed
	other.ball_power = ball_power
	other.ball_burst_steps = ball_burst_steps
	other.burrow_count = burrow_count
	other.burrow_beats = burrow_beats
	for i in fans.size():
		other.fans[i] = fans[i].copy()
	other.has_air_jumped = has_air_jumped
	other.is_gliding = is_gliding
	other.altitude = altitude
	other.lift_steps = lift_steps
	other.wind = wind.copy()
	other.is_in_water = is_in_water
	other.water = water.copy()
	return other


## Returns every value, to compare or send states.
func to_array() -> Array:
	return [
		index,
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
		attack_half_beat,
		attack_contact,
		attack_in_air,
		buffered_attack,
		buffered_on_time,
		buffered_half_beat,
		buffer_steps,
		pressed_half_beat,
		combo,
		combo_idle_steps,
		pattern_hits.duplicate(),
		combo_keys.duplicate(),
		finisher,
		last_combo,
		thrown_distance,
		air_hits,
		is_carried,
		push_speed,
		push_steps,
		guard_hits,
		guard_memory_steps,
		guard_lock_steps,
		burn_steps,
		fire_steps,
		has_hay,
		meter,
		hot_meter,
		special_key,
		special_gap,
		special_wait,
		special_pending,
		special_swipes,
		special_step,
		special_contact,
		special_rest,
		drag_speed,
		guard_wait,
		charge_steps,
		ball_x,
		ball_y,
		ball_speed,
		ball_power,
		ball_burst_steps,
		burrow_count,
		burrow_beats,
		fans.map(func(fan: FanState) -> Array: return fan.to_array()),
		has_air_jumped,
		is_gliding,
		altitude,
		lift_steps,
		wind.to_array(),
		is_in_water,
		water.to_array(),
	]
