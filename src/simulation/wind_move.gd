class_name WindMove
extends RefCounted
## Rules of the wind: a whirl that lifts the rival, who can be hit and is hurt when it falls, and
## a gust that flies straight and stuns. Both can be blocked.

## Number of the move in the events.
const ATTACK := 6
const LIFT_KEY := SpecialMove.Hand.FIRST
const STUN_KEY := SpecialMove.Hand.SECOND
## The rival goes up at this speed during these steps and then floats.
const LIFT_SPEED := 900
const RISE_STEPS := 12
const FALL_SPEED := 1200
## From the edge of the body to where the gust appears.
const START_DISTANCE := 20 * FightSimulation.UNITS_PER_PIXEL


static func can_start(fighter: FighterState, key: SpecialMove.Hand, data: WindData) -> bool:
	if key == SpecialMove.Hand.NONE or fighter.meter < data.get_cost():
		return false
	return not (fighter.wind.whirl_steps if key == LIFT_KEY else fighter.wind.gust_speed)


## The bar is spent when the wind comes out.
static func start(fighter: FighterState, key: SpecialMove.Hand) -> void:
	HitEffects.end_attack(fighter, FighterState.Status.SPECIAL)
	fighter.buffer_steps = 0
	fighter.special_rest = 0
	fighter.special_step = 0
	fighter.special_key = key


static func advance(
	fighter: FighterState, rival: FighterState, data: WindData, stage: StageData
) -> void:
	if not SpecialMove.is_active(fighter):
		return
	fighter.special_step += 1
	if fighter.special_step <= data.startup_steps:
		return
	if fighter.special_key == LIFT_KEY:
		_raise_whirl(fighter, rival, data, stage)
	else:
		_blow(fighter, data)
	fighter.meter = maxi(fighter.meter - data.get_cost(), 0)
	fighter.hot_meter = mini(fighter.hot_meter, fighter.meter)
	stop(fighter, data)


## Ends the move without blowing anything.
static func stop(fighter: FighterState, data: WindData) -> void:
	fighter.special_rest = data.recovery_steps


## Leaves the rival as a gust does.
static func daze(victim: FighterState, steps: int) -> void:
	_catch(victim, FighterState.Status.STUNNED, steps)


static func calm(wind: WindState) -> void:
	wind.whirl_steps = 0
	wind.gust_speed = 0


## Whether the wind holds it, so that a hit does not set it free.
static func is_caught(fighter: FighterState) -> bool:
	return fighter.status in [FighterState.Status.LIFTED, FighterState.Status.STUNNED]


## Must be called on each step while it is lifted, instead of the gravity.
static func hold(fighter: FighterState) -> void:
	if not fighter.status_steps:
		fighter.velocity_y += FightSimulation.GRAVITY
		return
	fighter.status_steps -= 1
	fighter.lift_steps += 1
	fighter.velocity_y = -LIFT_SPEED if fighter.lift_steps <= RISE_STEPS else 0
	if not fighter.status_steps:
		fighter.velocity_y = FALL_SPEED


static func get_whirl_area(wind: WindState, data: WindData) -> Rect2i:
	var size := data.whirl_size * FightSimulation.UNITS_PER_PIXEL
	@warning_ignore("integer_division")
	return Rect2i(Vector2i(wind.whirl_x - size.x / 2, wind.whirl_y - size.y), size)


static func get_gust_area(wind: WindState, data: WindData) -> Rect2i:
	var size := data.gust_size * FightSimulation.UNITS_PER_PIXEL
	@warning_ignore("integer_division")
	return Rect2i(Vector2i(wind.gust_x, wind.gust_y) - size / 2, size)


## Moves the wind of the fighter [param index] and does what it has to do to the rival.
static func resolve(
	state: FightState, index: int, data: WindData, stage: StageData, events: Array[FightEvent]
) -> void:
	var wind := state.fighters[index].wind
	var victim := state.fighters[1 - index]
	_move(wind, data, stage)
	if victim.status == FighterState.Status.LIFTED:
		_check_landing(state, index, data, events)
	if not FightSimulation.can_be_hit(victim):
		return
	var body := FightSimulation.get_body_rect(victim)
	if wind.gust_speed and get_gust_area(wind, data).intersects(body):
		var side := signi(wind.gust_speed)
		wind.gust_speed = 0
		var hit := HitEffects.connect_throw(index, victim, data, ATTACK, data.gust_damage, side)
		if hit.type == FightEvent.Type.HIT:
			_catch(victim, FighterState.Status.STUNNED, data.gust_stun_steps)
		events.append(hit)
	var can_lift := wind.whirl_steps > data.whirl_delay_steps and not wind.whirl_has_hit
	if can_lift and get_whirl_area(wind, data).intersects(body):
		wind.whirl_has_hit = true
		var hit := HitEffects.connect_throw(index, victim, data, ATTACK, 0, 0)
		if hit.type == FightEvent.Type.HIT:
			_catch(victim, FighterState.Status.LIFTED, data.lift_steps)
		events.append(hit)


static func _raise_whirl(
	fighter: FighterState, rival: FighterState, data: WindData, stage: StageData
) -> void:
	var wind := fighter.wind
	var limit := data.whirl_distance * FightSimulation.UNITS_PER_PIXEL
	wind.whirl_x = stage.clamp_x(fighter.x + clampi(rival.x - fighter.x, -limit, limit))
	wind.whirl_y = stage.get_floor_y(wind.whirl_x, rival.y)
	wind.whirl_steps = 1
	wind.whirl_has_hit = false


static func _blow(fighter: FighterState, data: WindData) -> void:
	var wind := fighter.wind
	@warning_ignore("integer_division")
	var distance := FightSimulation.BODY_WIDTH / 2 + START_DISTANCE
	wind.gust_x = fighter.x + fighter.facing * distance
	wind.gust_y = fighter.y - data.gust_altitude * FightSimulation.UNITS_PER_PIXEL
	@warning_ignore("integer_division")
	wind.gust_speed = (
		fighter.facing
		* data.gust_speed
		* FightSimulation.UNITS_PER_PIXEL
		/ FightSimulation.STEPS_PER_SECOND
	)
	wind.gust_steps = 0


static func _move(wind: WindState, data: WindData, stage: StageData) -> void:
	if wind.whirl_steps:
		wind.whirl_steps = (wind.whirl_steps + 1) % (data.whirl_steps + 1)
	if not wind.gust_speed:
		return
	wind.gust_steps += 1
	wind.gust_x += wind.gust_speed
	var flown := absi(wind.gust_speed) * wind.gust_steps
	var is_out := not stage.is_open(wind.gust_x, wind.gust_y)
	if is_out or flown >= data.gust_distance * FightSimulation.UNITS_PER_PIXEL:
		wind.gust_speed = 0


static func _catch(victim: FighterState, status: FighterState.Status, steps: int) -> void:
	victim.status = status
	victim.status_steps = steps
	victim.lift_steps = 0


## Falling hurts, but not between rounds.
static func _check_landing(
	state: FightState, index: int, data: WindData, events: Array[FightEvent]
) -> void:
	var victim := state.fighters[1 - index]
	if victim.status_steps or not victim.on_floor:
		return
	victim.status = FighterState.Status.FREE
	if not state.is_fighting():
		return
	var hit := FightEvent.new(FightEvent.Type.HIT, index)
	hit.attack = ATTACK
	hit.damage = data.damage
	victim.health = maxi(victim.health - hit.damage, 0)
	HitEffects.interrupt(victim, data.stun_steps)
	events.append(hit)
