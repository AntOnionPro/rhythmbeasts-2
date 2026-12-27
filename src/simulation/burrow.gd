class_name Burrow
extends RefCounted
## Rules to go under the ground from a puddle and come out of any of them. Nobody can be hit
## while hidden.

const DIVE_STEPS := 18
const EMERGE_STEPS := 24
## Beats that it can be hidden. Then it comes out where the arrow is.
const MAX_BEATS := 4
const USES_PER_ROUND := 2


## The training has no rounds, so it has no limit.
static func can_start(state: FightState, fighter: FighterState, stage: StageData) -> bool:
	var has_uses := (
		fighter.burrow_count < USES_PER_ROUND or state.phase == FightState.Phase.TRAINING
	)
	return (
		has_uses
		and stage.mud.size() > 1
		and fighter.status == FighterState.Status.FREE
		and fighter.on_floor
		and stage.is_mud(fighter.x, fighter.y)
	)


static func start(fighter: FighterState) -> void:
	fighter.status = FighterState.Status.DIVING
	fighter.status_steps = DIVE_STEPS
	fighter.burrow_count += 1
	fighter.running = false
	fighter.push_steps = 0


## It is already where the arrow is: the other puddle at first.
static func hide(fighter: FighterState, stage: StageData) -> void:
	fighter.status = FighterState.Status.BURROWED
	fighter.burrow_beats = MAX_BEATS
	var puddle := _find_puddle(fighter, stage)
	_go_to(fighter, stage, puddle + 1 if puddle + 1 < stage.mud.size() else puddle - 1)


## Must be called on each step while it is hidden, before its last move is updated.
static func advance(
	fighter: FighterState, command: FighterCommand, stage: StageData, rival: FighterState
) -> void:
	if command.move and command.move != fighter.last_move:
		_go_to(fighter, stage, _find_puddle(fighter, stage) + command.move)
	if fighter.burrow_beats <= 0 or command.drop or command.jump:
		emerge(fighter, rival)


static func emerge(fighter: FighterState, rival: FighterState) -> void:
	fighter.status = FighterState.Status.EMERGING
	fighter.status_steps = EMERGE_STEPS
	fighter.burrow_beats = 0
	var is_beside := absi(fighter.y - rival.y) < FightSimulation.BODY_HEIGHT
	if is_beside and absi(fighter.x - rival.x) < FightSimulation.BODY_WIDTH:
		# Both do not fit in the same place.
		var side := 1 if fighter.x >= rival.x else -1
		fighter.x = rival.x + side * FightSimulation.BODY_WIDTH


static func is_hidden(fighter: FighterState) -> bool:
	return fighter.status == FighterState.Status.BURROWED


static func _find_puddle(fighter: FighterState, stage: StageData) -> int:
	var best := 0
	for i in stage.mud.size():
		if absi(_get_x(stage, i) - fighter.x) < absi(_get_x(stage, best) - fighter.x):
			best = i
	return best


static func _go_to(fighter: FighterState, stage: StageData, puddle: int) -> void:
	fighter.x = _get_x(stage, clampi(puddle, 0, stage.mud.size() - 1))


static func _get_x(stage: StageData, puddle: int) -> int:
	return stage.mud[puddle].get_center().x * FightSimulation.UNITS_PER_PIXEL
