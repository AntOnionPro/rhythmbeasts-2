class_name Burning
extends RefCounted
## Rules of a fighter who was left on fire by a combo. It hurts little by little, without stopping
## what they do, and it never takes the last of their health: someone has to hit them.

const DAMAGE := 2
@warning_ignore("integer_division") const HIT_STEPS := FightSimulation.STEPS_PER_SECOND / 2


## If they were already on fire, it starts again instead of adding up.
static func start(fighter: FighterState, hits: int) -> void:
	fighter.fire_steps = hits * HIT_STEPS


static func advance(fighters: Array[FighterState], events: Array[FightEvent]) -> void:
	for fighter in fighters:
		# The water and the mud put it out.
		if fighter.is_in_water or Burrow.is_hidden(fighter) or not fighter.health:
			fighter.fire_steps = 0
		if not fighter.fire_steps:
			continue
		fighter.fire_steps -= 1
		if fighter.fire_steps % HIT_STEPS:
			continue
		var event := FightEvent.new(FightEvent.Type.SCORCH, 1 - fighter.index)
		event.damage = mini(DAMAGE, fighter.health - 1)
		fighter.health -= event.damage
		events.append(event)
