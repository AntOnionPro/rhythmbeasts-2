class_name SpecialMove
extends RefCounted
## Rules of the bar and of the special move: two keys pressed in turns, as fast as possible.
## It is the only one that does not follow the beat. The bar is earned on it.

enum Hand { NONE, FIRST, SECOND }

## Whole bar. It can be divided by the usual numbers without decimals.
const FULL := 1200
## Hit of a combo from which the bar grows.
const FIRST_COMBO_HIT := 3
## In a free fight every hit counts, so it takes this percent of the usual ones to fill the bar.
const FREE_HITS_PERCENT := 150
## Number of the move in the events.
const ATTACK := 3
## Steps that a held rival stays still after each step of the move.
const HOLD_STEPS := 3


static func add_hit(fighter: FighterState, data: SpecialData) -> void:
	if fighter.combo >= FIRST_COMBO_HIT:
		@warning_ignore("integer_division")
		fighter.meter = mini(fighter.meter + FULL / data.hits_to_fill, FULL)


## In a free fight there is no beat to follow.
static func add_free_hit(fighter: FighterState, data: SpecialData) -> void:
	@warning_ignore("integer_division")
	var gain := FULL * 100 / (data.hits_to_fill * FREE_HITS_PERCENT)
	fighter.meter = mini(fighter.meter + gain, FULL)


## The part that comes from the lava is also counted apart.
static func add_burn(fighter: FighterState, data: SpecialData) -> void:
	@warning_ignore("integer_division")
	var gain := FULL * data.burn_percent / 100
	fighter.meter = mini(fighter.meter + gain, FULL)
	fighter.hot_meter = mini(fighter.hot_meter + gain, fighter.meter)


static func start(fighter: FighterState, key: Hand, data: SpecialData) -> void:
	fighter.status = FighterState.Status.SPECIAL
	fighter.attack = 0
	fighter.attack_step = 0
	fighter.buffer_steps = 0
	fighter.special_key = key
	fighter.special_gap = data.max_gap_steps
	fighter.special_wait = data.startup_steps
	fighter.special_pending = true
	fighter.special_swipes = 0
	fighter.special_step = 0
	fighter.special_contact = FighterState.Contact.NONE
	fighter.special_rest = 0


## Only the other key counts.
static func press(fighter: FighterState, key: Hand, data: SpecialData) -> void:
	if key == fighter.special_key:
		return
	fighter.special_key = key
	fighter.special_gap = data.max_gap_steps
	fighter.special_pending = true


## Whether it is still going forward, and not recovering at the end.
static func is_active(fighter: FighterState) -> bool:
	return fighter.status == FighterState.Status.SPECIAL and not fighter.special_rest


static func advance(fighter: FighterState, data: SpecialData) -> void:
	if fighter.special_rest:
		fighter.special_rest -= 1
		if not fighter.special_rest:
			fighter.status = FighterState.Status.FREE
		return
	@warning_ignore("integer_division")
	fighter.meter = maxi(fighter.meter - FULL / data.duration_steps, 0)
	fighter.hot_meter = mini(fighter.hot_meter, fighter.meter)
	fighter.special_gap -= 1
	fighter.special_wait = maxi(fighter.special_wait - 1, 0)
	fighter.special_step += 1
	if not fighter.meter or fighter.special_gap <= 0:
		stop(fighter, data)


static func stop(fighter: FighterState, data: SpecialData) -> void:
	var missed := fighter.special_contact == FighterState.Contact.NONE
	fighter.special_rest = data.miss_steps if missed else data.recovery_steps
	fighter.special_pending = false


## Returns whether the fighter scratches in this step.
static func take_swipe(fighter: FighterState, data: SpecialData) -> bool:
	if not is_active(fighter) or not fighter.special_pending or fighter.special_wait:
		return false
	fighter.special_pending = false
	fighter.special_wait = data.swipe_steps
	fighter.special_swipes += 1
	fighter.special_step = 0
	return true


## Returns how far it goes in each step, with its direction.
static func get_speed(fighter: FighterState, data: SpecialData) -> int:
	if not is_active(fighter):
		return 0
	var is_blocked := fighter.special_contact == FighterState.Contact.BLOCKED
	var speed := data.blocked_speed if is_blocked else data.speed
	@warning_ignore("integer_division")
	return (
		fighter.facing * speed * FightSimulation.UNITS_PER_PIXEL / FightSimulation.STEPS_PER_SECOND
	)


static func get_area(fighter: FighterState, data: SpecialData) -> Rect2i:
	return FightSimulation.get_hit_rect(fighter, data.reach, data.height, data.altitude)
