class_name FighterFrames
extends RefCounted
## Chooses the frame of a fighter from its state. The first ones are in the same order in every
## character: the one of the tags of art/characters/wolf/wolf.ase.

## Things that it does when it has been still for a while.
enum Gesture { LONG, SHORT, LOOK }

const IDLE := 0
const BLINK := 4
const LONG_GESTURE := 5
const SHORT_GESTURE := 8
const LOOK := 10
const WALK := 12
const RUN := 20
const JUMP := 28
const ATTACK_1 := 31
const ATTACK_2 := 35
const BLOCK := 40
const HIT := 42
const LAUNCHED := 44
const KNOCKED_OUT := 46
## First one of the ones that are only of a character.
const OWN := 54

const IDLE_COUNT := 4
const SPIN_COUNT := 8
const STEP_COUNT := 8
## Pixels of the game that a whole cycle of steps advances.
const WALK_CYCLE := 190.0
const RUN_CYCLE := 330.0
## Pixels that it flies in each step of its turns after a KO.
const SPIN_DISTANCE := 95.0
const SHORT_TIME := 0.11
## Seconds that a gesture lasts, and that it takes to raise and lower the arms.
const GESTURE_TIME := 2.2
const GESTURE_FADE := 0.25
## Speed, compared to the one of the jump, under which it is at the top of it.
const TOP_SPEED := 0.3
## Turns of a jump while running, and part of the speed of the jump between which they are seen.
const TURN_COUNT := 5
const TURN_SPEED := 0.75


## Without the moves that are only of a character. [param speed] is how far it moves forward per
## step of the simulation, in pixels, and [param distance] what it has walked.
static func get_frame(
	fighter: FighterState, attack: AttackData, beat: float, speed: float, distance: float
) -> int:
	if attack and fighter.status == FighterState.Status.ATTACKING:
		return _get_attack_frame(fighter, attack)
	match fighter.status:
		FighterState.Status.BLOCKING:
			return BLOCK + posmod(floori(beat * 2.0), 2)
		FighterState.Status.HIT, FighterState.Status.LAUNCHED:
			return _get_hurt_frame(fighter)
		FighterState.Status.LIFTED, FighterState.Status.STUNNED:
			return _get_caught_frame(fighter, beat)
		FighterState.Status.KO:
			return _get_spin_frame(fighter)
	return _get_free_frame(fighter, beat, speed, distance)


## A jump while running is a turn in the air. Returns -1 if it is not turning. [param first] is the
## first of its frames.
static func get_turn_frame(fighter: FighterState, first: int) -> int:
	if fighter.on_floor or not fighter.running or fighter.status != FighterState.Status.FREE:
		return -1
	var rise := float(fighter.velocity_y) / FightSimulation.JUMP_SPEED / TURN_SPEED
	if absf(rise) >= 1.0:
		return -1
	return first + floori((rise + 1.0) / 2.0 * TURN_COUNT)


## Returns how many frames have already passed. [param ends] has the last step of each one.
static func count_ended(ends: Array, step: int) -> int:
	return ends.filter(func(end: int) -> bool: return step > end).size()


static func get_gesture_frame(gesture: Gesture, time: float) -> int:
	match gesture:
		Gesture.LONG:
			if time < GESTURE_FADE or time > GESTURE_TIME - GESTURE_FADE:
				return LONG_GESTURE
			return LONG_GESTURE + 1 + posmod(floori(time * 3.0), 2)
		Gesture.SHORT:
			return SHORT_GESTURE + posmod(floori(time / SHORT_TIME), 2)
	return LOOK + posmod(floori(time * 2.0), 2)


static func _get_hurt_frame(fighter: FighterState) -> int:
	if fighter.status == FighterState.Status.LAUNCHED:
		return LAUNCHED + posmod(floori(fighter.status_steps / 5.0), 2)
	return HIT if fighter.status_steps > 5 else HIT + 1


## The wind holds it until its time is over.
static func _get_caught_frame(fighter: FighterState, beat: float) -> int:
	if fighter.status == FighterState.Status.LIFTED:
		return LAUNCHED + posmod(floori(beat * 2.0), 2)
	return HIT + posmod(floori(beat), 2)


## Turns backwards while it flies away.
static func _get_spin_frame(fighter: FighterState) -> int:
	if fighter.status_steps:
		return HIT
	var flown := float(fighter.x) / FightSimulation.UNITS_PER_PIXEL / SPIN_DISTANCE
	return KNOCKED_OUT + posmod(floori(flown * -fighter.facing), SPIN_COUNT)


static func _get_free_frame(
	fighter: FighterState, beat: float, speed: float, distance: float
) -> int:
	if not fighter.on_floor:
		var rise := float(fighter.velocity_y) / FightSimulation.JUMP_SPEED
		if rise < -TOP_SPEED:
			return JUMP
		return JUMP + 1 if rise < TOP_SPEED else JUMP + 2
	if absf(speed) < 1.0:
		# It breathes once every four beats.
		return IDLE + posmod(floori(beat), IDLE_COUNT)
	var first := RUN if fighter.running else WALK
	var cycle := RUN_CYCLE if fighter.running else WALK_CYCLE
	return first + posmod(floori(distance / cycle * STEP_COUNT), STEP_COUNT)


## The fist is at its farthest in the first step in which the attack can connect.
static func _get_attack_frame(fighter: FighterState, attack: AttackData) -> int:
	var step := fighter.attack_step
	var active_end := attack.startup_steps + attack.active_steps
	var recovers := step - active_end > attack.recovery_steps / 2.0
	if fighter.attack == 1:
		if step <= attack.startup_steps:
			return ATTACK_1
		if step <= active_end:
			return ATTACK_1 + 1
		return ATTACK_1 + 3 if recovers else ATTACK_1 + 2
	if step <= attack.startup_steps:
		return ATTACK_2 if step < attack.startup_steps - 1 else ATTACK_2 + 1
	if step <= active_end:
		return ATTACK_2 + 2
	return ATTACK_2 + 4 if recovers else ATTACK_2 + 3
