class_name WolfFrames
extends RefCounted
## Chooses the frame of the wolf from the state of the fighter. The frames are in the
## order of the tags of art/characters/wolf/wolf.ase.

## Things that it does when it has been still for a while.
enum Gesture { STRETCH, SCRATCH, LOOK_AT_FIST }

const IDLE := 0
const BLINK := 4
const STRETCH := 5
const SCRATCH := 8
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
const SPECIAL := 54

const IDLE_COUNT := 4
const SPIN_COUNT := 8
const STEP_COUNT := 8
## Pixels of the game that a whole cycle of steps advances.
const WALK_CYCLE := 190.0
const RUN_CYCLE := 330.0
## Pixels that it flies in each step of its turns after a KO.
const SPIN_DISTANCE := 95.0
const SCRATCH_TIME := 0.11
## Seconds that a gesture lasts, and that it takes to raise and lower the arms.
const GESTURE_TIME := 2.2
const GESTURE_FADE := 0.25
## Speed, compared to the one of the jump, under which it is at the top of it.
const TOP_SPEED := 0.3
## Steps in which an arm goes down in each swipe of the special move.
const SWIPE_STEPS := 3


## [param speed] is how far it moves forward per step of the simulation, in pixels, and
## [param distance] what it has walked.
static func get_frame(
	fighter: FighterState, attack: AttackData, beat: float, speed: float, distance: float
) -> int:
	match fighter.status:
		FighterState.Status.ATTACKING:
			if attack:
				return _get_attack_frame(fighter, attack)
		FighterState.Status.BLOCKING:
			return BLOCK + posmod(floori(beat * 2.0), 2)
		FighterState.Status.HIT, FighterState.Status.LAUNCHED:
			return _get_hurt_frame(fighter)
		FighterState.Status.KO:
			return _get_spin_frame(fighter)
		FighterState.Status.SPECIAL:
			return _get_special_frame(fighter)
	return _get_free_frame(fighter, beat, speed, distance)


static func get_gesture_frame(gesture: Gesture, time: float) -> int:
	match gesture:
		Gesture.STRETCH:
			if time < GESTURE_FADE or time > GESTURE_TIME - GESTURE_FADE:
				return STRETCH
			return STRETCH + 1 + posmod(floori(time * 3.0), 2)
		Gesture.SCRATCH:
			return SCRATCH + posmod(floori(time / SCRATCH_TIME), 2)
	return LOOK + posmod(floori(time * 2.0), 2)


static func _get_hurt_frame(fighter: FighterState) -> int:
	if fighter.status == FighterState.Status.LAUNCHED:
		return LAUNCHED + posmod(floori(fighter.status_steps / 5.0), 2)
	return HIT if fighter.status_steps > 5 else HIT + 1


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


## One arm in each swipe. It is prepared before the first one and tired at the end.
static func _get_special_frame(fighter: FighterState) -> int:
	if fighter.special_rest:
		return SPECIAL + 5
	if not fighter.special_swipes:
		return SPECIAL
	var first := SPECIAL + 1 + 2 * get_arm(fighter)
	return first if fighter.special_step < SWIPE_STEPS else first + 1


## Returns 0 if the last swipe was with the far arm and 1 if it was with the near one.
static func get_arm(fighter: FighterState) -> int:
	return posmod(fighter.special_swipes - 1, 2)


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
