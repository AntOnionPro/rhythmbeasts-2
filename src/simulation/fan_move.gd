class_name FanMove
extends RefCounted
## Rules of the fans: they fly straight, fall to the floor and wait for their owner to walk over
## them. Without them there is no special move.

## Number of the move in the events.
const ATTACK := 5
const COUNT := 2
## Steps that the impact is seen.
const BURST_STEPS := 18
## From the edge of the body to where they appear.
const START_DISTANCE := 20 * FightSimulation.UNITS_PER_PIXEL
const GRAVITY := 70
## Going up a little when they stop.
const FALL_LIFT := 700
## Part of its speed that it keeps while it falls.
const FALL_SPEED_DIVISOR := 5
## How far from the body they can be picked up.
const PICK_MARGIN := 25 * FightSimulation.UNITS_PER_PIXEL
## Steps that they take to go back by themselves.
const RETURN_STEPS := 22


static func can_start(fighter: FighterState, key: SpecialMove.Hand, data: FanData) -> bool:
	if key == SpecialMove.Hand.NONE or fighter.meter < data.get_cost():
		return false
	return fighter.fans[key - 1].status == FanState.Status.HELD


## The bar is spent when the fan comes out.
static func start(fighter: FighterState, key: SpecialMove.Hand) -> void:
	fighter.status = FighterState.Status.SPECIAL
	fighter.attack = 0
	fighter.attack_step = 0
	fighter.buffer_steps = 0
	fighter.special_rest = 0
	fighter.special_step = 0
	fighter.special_key = key


static func advance(fighter: FighterState, data: FanData) -> void:
	if not SpecialMove.is_active(fighter):
		return
	fighter.special_step += 1
	if fighter.special_step > data.startup_steps:
		_throw(fighter, data)


## Ends the move without throwing anything.
static func stop(fighter: FighterState, data: FanData) -> void:
	fighter.special_rest = data.recovery_steps


static func get_area(fan: FanState, data: FanData) -> Rect2i:
	var size := data.fan_size * FightSimulation.UNITS_PER_PIXEL
	@warning_ignore("integer_division")
	return Rect2i(Vector2i(fan.x, fan.y) - size / 2, size)


static func move(fighter: FighterState, data: FanData, stage: StageData) -> void:
	for fan in fighter.fans:
		fan.steps += 1
		if fan.burst_steps:
			fan.burst_steps = (fan.burst_steps + 1) % (BURST_STEPS + 1)
		match fan.status:
			FanState.Status.FLYING:
				_fly(fan, data, stage)
			FanState.Status.FALLING:
				_fall(fan, stage)
			FanState.Status.LANDED:
				if stage.fan_return_steps and fan.steps >= stage.fan_return_steps:
					fan.change(FanState.Status.RETURNING)
				else:
					_pick_up(fighter, fan)
			FanState.Status.RETURNING:
				_return(fighter, fan, data)


## Stops where it is and falls.
static func drop(fan: FanState) -> void:
	fan.speed /= FALL_SPEED_DIVISOR
	fan.fall_speed = -FALL_LIFT
	fan.change(FanState.Status.FALLING)


static func hit(fan: FanState) -> void:
	fan.burst_steps = 1
	fan.burst_x = fan.x
	fan.burst_y = fan.y
	drop(fan)


## Takes back at once the ones that are not in its hands.
static func recover(fighter: FighterState) -> void:
	for fan in fighter.fans:
		fan.change(FanState.Status.HELD)


## The ones that are not in its hands fly back to them.
static func call_back(fighter: FighterState) -> void:
	for fan in fighter.fans:
		if fan.status not in [FanState.Status.HELD, FanState.Status.RETURNING]:
			fan.change(FanState.Status.RETURNING)


static func _throw(fighter: FighterState, data: FanData) -> void:
	var fan := fighter.fans[fighter.special_key - 1]
	@warning_ignore("integer_division")
	var distance := FightSimulation.BODY_WIDTH / 2 + START_DISTANCE
	fan.x = fighter.x + fighter.facing * distance
	fan.y = fighter.y - data.fan_altitude * FightSimulation.UNITS_PER_PIXEL
	@warning_ignore("integer_division")
	fan.speed = (
		fighter.facing
		* data.fan_speed
		* FightSimulation.UNITS_PER_PIXEL
		/ FightSimulation.STEPS_PER_SECOND
	)
	fan.burst_steps = 0
	fan.change(FanState.Status.FLYING)
	fighter.meter = maxi(fighter.meter - data.get_cost(), 0)
	fighter.hot_meter = mini(fighter.hot_meter, fighter.meter)
	stop(fighter, data)


static func _fly(fan: FanState, data: FanData, stage: StageData) -> void:
	_advance_x(fan, stage)
	if absi(fan.speed) * fan.steps >= data.fan_distance * FightSimulation.UNITS_PER_PIXEL:
		drop(fan)


static func _fall(fan: FanState, stage: StageData) -> void:
	_advance_x(fan, stage)
	fan.fall_speed += GRAVITY
	var floor_y := stage.get_floor_y(fan.x, fan.y)
	fan.y += fan.fall_speed
	if fan.y >= floor_y:
		fan.y = floor_y
		fan.speed = 0
		fan.fall_speed = 0
		fan.change(FanState.Status.LANDED)


## It never leaves the stage, or it could not be picked up.
static func _advance_x(fan: FanState, stage: StageData) -> void:
	@warning_ignore("integer_division")
	var margin := FightSimulation.BODY_WIDTH / 2
	var right := stage.width * FightSimulation.UNITS_PER_PIXEL - margin
	fan.x = clampi(fan.x + fan.speed, margin, right)


static func _pick_up(fighter: FighterState, fan: FanState) -> void:
	if fighter.status == FighterState.Status.KO:
		return
	if FightSimulation.get_body_rect(fighter).grow(PICK_MARGIN).has_point(Vector2i(fan.x, fan.y)):
		fan.change(FanState.Status.HELD)


static func _return(fighter: FighterState, fan: FanState, data: FanData) -> void:
	var left := RETURN_STEPS - fan.steps
	if left <= 0:
		fan.change(FanState.Status.HELD)
		return
	var chest_y := fighter.y - data.fan_altitude * FightSimulation.UNITS_PER_PIXEL
	@warning_ignore("integer_division")
	fan.x += (fighter.x - fan.x) / left
	@warning_ignore("integer_division")
	fan.y += (chest_y - fan.y) / left


## Moves the fans of the fighter [param index]. They also move between rounds, but nobody is hurt
## then because they fall.
static func resolve(
	fighters: Array[FighterState],
	index: int,
	data: FanData,
	stage: StageData,
	events: Array[FightEvent]
) -> void:
	var owner := fighters[index]
	var victim := fighters[1 - index]
	move(owner, data, stage)
	for fan in owner.fans:
		if fan.status != FanState.Status.FLYING or not FightSimulation.can_be_hit(victim):
			continue
		if get_area(fan, data).intersects(FightSimulation.get_body_rect(victim)):
			var side := signi(fan.speed)
			hit(fan)
			events.append(HitEffects.connect_throw(index, victim, data, ATTACK, data.damage, side))
