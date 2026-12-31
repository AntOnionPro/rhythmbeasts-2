class_name AirFight
extends RefCounted
## Rules of hitting in the air. Each hit keeps both fighters up for about a beat, so that the next
## one also finds the rival there.

## Going up and down at this speed takes 26 steps: a beat at 140 beats per minute.
const BOUNCE_SPEED := 1690
## Then the rival falls, no matter how many more they receive.
const MAX_HITS := 3


## Whether it can jump while it attacks. The last hit of [param combo] has to connect first, and
## then it does not have to wait for the floor: the rival would already be falling.
static func can_jump(fighter: FighterState, combo: ComboData) -> bool:
	if fighter.status != FighterState.Status.ATTACKING or fighter.is_in_water:
		return false
	if combo:
		return FixedCombos.can_chain(fighter, combo)
	return fighter.on_floor and fighter.velocity_y >= 0


## The attack goes on in the air. The last hit of a combo ends, to follow a rival who was thrown
## up, and does not take it any farther.
static func jump(fighter: FighterState) -> void:
	fighter.velocity_y = -FightSimulation.JUMP_SPEED
	if fighter.finisher:
		HitEffects.end_attack(fighter, FighterState.Status.FREE)
		fighter.push_steps = 0
	else:
		fighter.attack_in_air = true


## Must be called after a hit on time has stunned the rival.
static func bounce(attacker: FighterState, victim: FighterState, data: AttackData) -> void:
	if victim.on_floor or victim.is_in_water or victim.air_hits >= MAX_HITS:
		return
	victim.air_hits += 1
	if data.slam_speed:
		victim.velocity_y = data.slam_speed
		return
	victim.velocity_y = -BOUNCE_SPEED
	if attacker.attack_in_air:
		attacker.velocity_y = -BOUNCE_SPEED
		attacker.is_carried = true


## The attack that touches the floor ends if it had already passed, and goes on as one of the
## floor if not.
static func land(fighter: FighterState, data: AttackData) -> void:
	if not fighter.on_floor:
		return
	fighter.air_hits = 0
	fighter.is_carried = false
	if not fighter.attack_in_air:
		return
	fighter.attack_in_air = false
	if fighter.attack and fighter.attack_step > data.startup_steps + data.active_steps:
		HitEffects.end_attack(fighter, FighterState.Status.FREE)
