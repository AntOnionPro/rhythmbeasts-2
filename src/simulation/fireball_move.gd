class_name FireballMove
extends RefCounted
## Rules of the fire that is charged and thrown. It crosses the stage in a straight line, over
## the floors, until it finds the rival.

## Number of the move in the events.
const ATTACK := 4
## Steps that its impact is seen.
const BURST_STEPS := 18
## From the edge of the body to where it appears.
const START_DISTANCE := 20 * FightSimulation.UNITS_PER_PIXEL


static func can_start(fighter: FighterState, data: FireballData) -> bool:
	var has_bar := fighter.meter >= data.get_step_cost() * data.min_charge_steps
	return has_bar and not fighter.ball_speed and not fighter.special_key


static func start(fighter: FighterState) -> void:
	fighter.status = FighterState.Status.SPECIAL
	fighter.attack = 0
	fighter.attack_step = 0
	fighter.buffer_steps = 0
	fighter.special_rest = 0
	fighter.charge_steps = 0
	# The keys have to be released before the next one.
	fighter.special_key = SpecialMove.Hand.FIRST


## [param is_held] is whether both keys are still pressed.
static func advance(fighter: FighterState, is_held: bool, data: FireballData) -> void:
	if not is_held:
		fighter.special_key = SpecialMove.Hand.NONE
	if fighter.ball_burst_steps:
		fighter.ball_burst_steps = (fighter.ball_burst_steps + 1) % (BURST_STEPS + 1)
	if not SpecialMove.is_active(fighter):
		return
	fighter.charge_steps += 1
	fighter.meter = maxi(fighter.meter - data.get_step_cost(), 0)
	fighter.hot_meter = mini(fighter.hot_meter, fighter.meter)
	if fighter.charge_steps < data.min_charge_steps:
		return
	if not is_held or not fighter.meter or fighter.charge_steps >= data.max_charge_steps:
		_throw(fighter, data)


## Ends the charge without throwing anything.
static func stop(fighter: FighterState, data: FireballData) -> void:
	fighter.charge_steps = 0
	fighter.special_rest = data.recovery_steps


static func get_area(fighter: FighterState, data: FireballData) -> Rect2i:
	var size := data.ball_size * FightSimulation.UNITS_PER_PIXEL
	@warning_ignore("integer_division")
	return Rect2i(Vector2i(fighter.ball_x, fighter.ball_y) - size / 2, size)


static func _throw(fighter: FighterState, data: FireballData) -> void:
	@warning_ignore("integer_division")
	var distance := FightSimulation.BODY_WIDTH / 2 + START_DISTANCE
	fighter.ball_x = fighter.x + fighter.facing * distance
	fighter.ball_y = fighter.y - data.ball_altitude * FightSimulation.UNITS_PER_PIXEL
	@warning_ignore("integer_division")
	fighter.ball_speed = (
		fighter.facing
		* data.ball_speed
		* FightSimulation.UNITS_PER_PIXEL
		/ FightSimulation.STEPS_PER_SECOND
	)
	fighter.ball_power = fighter.charge_steps
	fighter.ball_burst_steps = 0
	stop(fighter, data)


## Moves the ball of the fighter [param index], that ends when it finds the rival or a wall.
static func resolve(
	fighters: Array[FighterState],
	index: int,
	data: FireballData,
	stage: StageData,
	events: Array[FightEvent]
) -> void:
	var owner := fighters[index]
	var victim := fighters[1 - index]
	if not owner.ball_speed:
		return
	var side := signi(owner.ball_speed)
	owner.ball_x += owner.ball_speed
	var right := stage.width * FightSimulation.UNITS_PER_PIXEL
	var is_out := owner.ball_x < 0 or owner.ball_x > right
	if is_out or not stage.is_open(stage.clamp_x(owner.ball_x), owner.ball_y):
		owner.ball_speed = 0
	elif FightSimulation.can_be_hit(victim):
		if get_area(owner, data).intersects(FightSimulation.get_body_rect(victim)):
			owner.ball_speed = 0
			owner.ball_burst_steps = 1
			var damage := data.get_damage(owner.ball_power)
			events.append(HitEffects.connect_throw(index, victim, data, ATTACK, damage, side))
