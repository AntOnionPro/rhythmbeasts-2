class_name HitEffects
extends RefCounted
## What being hit does to a fighter, no matter with what.


static func end_attack(fighter: FighterState, status: FighterState.Status) -> void:
	fighter.status = status
	fighter.attack = 0
	fighter.attack_step = 0
	fighter.attack_in_air = false
	fighter.finisher = 0


## Stops whatever it was doing. Who is held by the wind stays so.
static func interrupt(fighter: FighterState, steps: int) -> void:
	if fighter.finisher:
		# Its jump is much faster than the usual ones.
		fighter.velocity_y = maxi(fighter.velocity_y, 0)
	var caught := fighter.status if WindMove.is_caught(fighter) else FighterState.Status.HIT
	end_attack(fighter, caught)
	if caught == FighterState.Status.HIT:
		fighter.status_steps = steps
	fighter.combo = 0
	fighter.special_rest = 0
	fighter.charge_steps = 0
	fighter.drag_speed = 0


static func push(fighter: FighterState, distance: int, steps: int) -> void:
	@warning_ignore("integer_division")
	fighter.push_speed = distance / steps
	fighter.push_steps = steps


## Something thrown reaches the rival of the fighter [param index]. [param side] is where it goes.
static func connect_throw(
	index: int, victim: FighterState, data: SpecialData, attack: int, damage: int, side: int
) -> FightEvent:
	var blocked := victim.status == FighterState.Status.BLOCKING
	var hit := FightEvent.new(FightEvent.Type.BLOCK if blocked else FightEvent.Type.HIT, index)
	hit.attack = attack
	if victim.has_hay:
		hit.type = FightEvent.Type.HAY
		victim.has_hay = false
		return hit
	hit.damage = DamageCalculator.get_damage(damage, 0, blocked)
	victim.health = maxi(victim.health - hit.damage, 0)
	var distance := side * data.knockback * FightSimulation.UNITS_PER_PIXEL
	if blocked:
		@warning_ignore("integer_division")
		push(victim, distance / 2, FightSimulation.PUSH_STEPS)
	else:
		interrupt(victim, data.stun_steps)
		push(victim, distance, FightSimulation.PUSH_STEPS)
	return hit


## Moves a fighter that comes back beside the rival if both do not fit in the same place.
static func make_room(fighter: FighterState, rival: FighterState, stage: StageData) -> void:
	if absi(fighter.y - rival.y) >= FightSimulation.BODY_HEIGHT:
		return
	if absi(fighter.x - rival.x) >= FightSimulation.BODY_WIDTH:
		return
	var side := 1 if fighter.x >= rival.x else -1
	@warning_ignore("integer_division")
	var margin := FightSimulation.BODY_WIDTH / 2
	var right := stage.width * FightSimulation.UNITS_PER_PIXEL - margin
	var beside := rival.x + side * FightSimulation.BODY_WIDTH
	if beside < margin or beside > right:
		beside = rival.x - side * FightSimulation.BODY_WIDTH
	fighter.x = beside
