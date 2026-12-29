class_name WaterMove
extends RefCounted
## Rules of the water: a slow bubble that lifts the rival, and a wave over the floor that carries
## them away. Both can be blocked, and the wave can be jumped.

## Number of the move in the events.
const ATTACK := 7
const BUBBLE_KEY := SpecialMove.Hand.FIRST
const WAVE_KEY := SpecialMove.Hand.SECOND
## Steps that the bubble is seen bursting.
const BURST_STEPS := 15
## From the edge of the body to where they appear.
const START_DISTANCE := 20 * FightSimulation.UNITS_PER_PIXEL


static func can_start(fighter: FighterState, key: SpecialMove.Hand, data: WaterData) -> bool:
	if key == SpecialMove.Hand.NONE or fighter.meter < data.get_cost():
		return false
	return not (fighter.water.bubble_speed if key == BUBBLE_KEY else fighter.water.wave_speed)


## The bar is spent when the water comes out.
static func start(fighter: FighterState, key: SpecialMove.Hand) -> void:
	HitEffects.end_attack(fighter, FighterState.Status.SPECIAL)
	fighter.buffer_steps = 0
	fighter.special_rest = 0
	fighter.special_step = 0
	fighter.special_key = key


static func advance(fighter: FighterState, data: WaterData, stage: StageData) -> void:
	if not SpecialMove.is_active(fighter):
		return
	fighter.special_step += 1
	if fighter.special_step <= data.startup_steps:
		return
	if fighter.special_key == BUBBLE_KEY:
		_blow_bubble(fighter, data)
	else:
		_raise_wave(fighter, data, stage)
	fighter.meter = maxi(fighter.meter - data.get_cost(), 0)
	fighter.hot_meter = mini(fighter.hot_meter, fighter.meter)
	stop(fighter, data)


## Ends the move without throwing anything.
static func stop(fighter: FighterState, data: WaterData) -> void:
	fighter.special_rest = data.recovery_steps


static func calm(water: WaterState) -> void:
	if water.bubble_speed:
		_burst(water)
	water.wave_speed = 0


static func get_bubble_area(water: WaterState, data: WaterData) -> Rect2i:
	var size := data.bubble_size * FightSimulation.UNITS_PER_PIXEL
	@warning_ignore("integer_division")
	return Rect2i(Vector2i(water.bubble_x, water.bubble_y) - size / 2, size)


static func get_wave_area(water: WaterState, data: WaterData) -> Rect2i:
	var size := data.wave_size * FightSimulation.UNITS_PER_PIXEL
	@warning_ignore("integer_division")
	return Rect2i(Vector2i(water.wave_x - size.x / 2, water.wave_y - size.y), size)


## Moves the water of the fighter [param index] and does what it has to do to the rival.
static func resolve(
	state: FightState, index: int, data: WaterData, stage: StageData, events: Array[FightEvent]
) -> void:
	var water := state.fighters[index].water
	var victim := state.fighters[1 - index]
	_move_bubble(water, data, stage)
	_move_wave(water, data, stage)
	if not FightSimulation.can_be_hit(victim):
		return
	var body := FightSimulation.get_body_rect(victim)
	if water.bubble_speed and get_bubble_area(water, data).intersects(body):
		var side := signi(water.bubble_speed)
		_burst(water)
		var hit := HitEffects.connect_throw(index, victim, data, ATTACK, data.damage, side)
		if hit.type == FightEvent.Type.HIT:
			victim.velocity_y = -data.bubble_lift
		events.append(hit)
	if not water.wave_speed or water.wave_has_hit:
		return
	if get_wave_area(water, data).intersects(body):
		var side := signi(water.wave_speed)
		water.wave_has_hit = true
		var hit := HitEffects.connect_throw(index, victim, data, ATTACK, data.wave_damage, side)
		if hit.type == FightEvent.Type.HIT:
			var distance := side * data.wave_knockback * FightSimulation.UNITS_PER_PIXEL
			HitEffects.push(victim, distance, data.stun_steps)
		events.append(hit)


static func _get_step(fighter: FighterState, speed: int) -> int:
	@warning_ignore("integer_division")
	return (
		fighter.facing * speed * FightSimulation.UNITS_PER_PIXEL / FightSimulation.STEPS_PER_SECOND
	)


static func _get_start_x(fighter: FighterState) -> int:
	@warning_ignore("integer_division")
	return fighter.x + fighter.facing * (FightSimulation.BODY_WIDTH / 2 + START_DISTANCE)


static func _blow_bubble(fighter: FighterState, data: WaterData) -> void:
	var water := fighter.water
	water.bubble_x = _get_start_x(fighter)
	water.bubble_y = fighter.y - data.bubble_altitude * FightSimulation.UNITS_PER_PIXEL
	water.bubble_speed = _get_step(fighter, data.bubble_speed)
	water.bubble_steps = 0
	water.burst_steps = 0


static func _raise_wave(fighter: FighterState, data: WaterData, stage: StageData) -> void:
	var water := fighter.water
	water.wave_x = _get_start_x(fighter)
	water.wave_y = stage.get_floor_y(fighter.x, fighter.y)
	if water.wave_y == stage.get_bed_y(fighter.x):
		water.wave_y = stage.get_wave_y(water.wave_x, water.wave_y)
	water.wave_speed = _get_step(fighter, data.wave_speed)
	water.wave_steps = 0
	water.wave_has_hit = false


static func _burst(water: WaterState) -> void:
	water.bubble_speed = 0
	water.burst_steps = 1


static func _move_bubble(water: WaterState, data: WaterData, stage: StageData) -> void:
	if water.burst_steps:
		water.burst_steps = (water.burst_steps + 1) % (BURST_STEPS + 1)
	if not water.bubble_speed:
		return
	water.bubble_steps += 1
	water.bubble_x += water.bubble_speed
	var flown := absi(water.bubble_speed) * water.bubble_steps
	var is_far := flown >= data.bubble_distance * FightSimulation.UNITS_PER_PIXEL
	if is_far or not stage.is_open(water.bubble_x, water.bubble_y):
		_burst(water)


## It needs a floor under it, or the water of the stage: it ends at the edge of the others.
static func _move_wave(water: WaterState, data: WaterData, stage: StageData) -> void:
	if not water.wave_speed:
		return
	water.wave_steps += 1
	var is_on_main := water.wave_y == stage.get_wave_y(water.wave_x, water.wave_y)
	water.wave_x += water.wave_speed
	if is_on_main:
		water.wave_y = stage.get_wave_y(water.wave_x, water.wave_y)
	var flown := absi(water.wave_speed) * water.wave_steps
	var is_far := flown >= data.wave_distance * FightSimulation.UNITS_PER_PIXEL
	var floor_y := stage.get_floor_y(water.wave_x, water.wave_y)
	var has_floor := is_on_main or floor_y == water.wave_y
	if is_far or not has_floor or water.wave_x != stage.clamp_x(water.wave_x):
		water.wave_speed = 0
