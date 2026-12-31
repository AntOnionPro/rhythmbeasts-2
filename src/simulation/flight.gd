class_name Flight
extends RefCounted
## Rules of who can fly: a second jump in the air and falling slowly while the key is held. In
## exchange, it cannot attack while it falls, unless a hit in the air has just held it up.

const JUMP_SPEED := 2400
## A third of the speed at which a jump ends.
const GLIDE_SPEED := 900
## In the stages with high winds. This jump goes up half as much again.
const HIGH_JUMP_SPEED := 2940
const HIGH_GLIDE_SPEED := 600


static func can_attack(fighter: FighterState) -> bool:
	if fighter.on_floor or fighter.velocity_y <= 0:
		return true
	return fighter.is_carried and not fighter.is_gliding


## Must be called on each step after the gravity.
static func advance(fighter: FighterState, command: FighterCommand, stage: StageData) -> void:
	fighter.is_gliding = false
	if fighter.on_floor:
		fighter.has_air_jumped = false
		return
	if fighter.status != FighterState.Status.FREE:
		return
	if command.jump and not fighter.has_air_jumped:
		fighter.has_air_jumped = true
		fighter.velocity_y = -HIGH_JUMP_SPEED if stage.has_high_winds else -JUMP_SPEED
		return
	var limit := HIGH_GLIDE_SPEED if stage.has_high_winds else GLIDE_SPEED
	if command.glide and fighter.velocity_y >= limit:
		fighter.velocity_y = limit
		fighter.is_gliding = true
