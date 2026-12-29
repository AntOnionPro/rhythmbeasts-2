class_name Swim
extends RefCounted
## Rules of the water of a stage. Everybody moves slowly in it and swims up with the key of the
## jump, over and over, until they are close enough to its surface to jump out of it. Who can
## swim is faster there than running, and jumps out from the bottom.

## How deep the feet have to be to be in the water.
const DEPTH := 60 * FightSimulation.UNITS_PER_PIXEL
## Closer than this to the surface, with that depth, anybody can jump out.
const LEAP_DEPTH := 110 * FightSimulation.UNITS_PER_PIXEL
const SPEED := 400
const SWIMMER_SPEED := 1900
const GRAVITY := 55
const SINK_SPEED := 420
const STROKE_SPEED := 1000


static func is_in(fighter: FighterState, stage: StageData) -> bool:
	return get_depth(fighter, stage) >= DEPTH


## Returns how far under the surface the feet are, or 0 if there is no water around them.
static func get_depth(fighter: FighterState, stage: StageData) -> int:
	var water := stage.water
	if fighter.x < water.position.x * FightSimulation.UNITS_PER_PIXEL:
		return 0
	if fighter.x > water.end.x * FightSimulation.UNITS_PER_PIXEL:
		return 0
	return maxi(fighter.y - water.position.y * FightSimulation.UNITS_PER_PIXEL, 0)


## Must be called on each step instead of the gravity and the jump. It also stops who falls into
## it, no matter how.
static func advance(
	fighter: FighterState, command: FighterCommand, stage: StageData, is_swimmer: bool
) -> void:
	fighter.velocity_y = mini(fighter.velocity_y + GRAVITY, SINK_SPEED)
	if not command.jump or fighter.status != FighterState.Status.FREE:
		return
	var can_leap := is_swimmer or get_depth(fighter, stage) <= LEAP_DEPTH
	fighter.velocity_y = -FightSimulation.JUMP_SPEED if can_leap else -STROKE_SPEED
