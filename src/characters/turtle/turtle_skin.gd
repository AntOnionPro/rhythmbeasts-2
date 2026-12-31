class_name TurtleSkin
extends AcrobatSkin
## Draws the turtle, that swims in the water, and the water around it. Its bubble, its wave, its
## geyser and its storm are of [TurtleEffects].


func _get_special_frame(fighter: FighterState, beat: float) -> int:
	return TurtleFrames.get_frame(fighter, beat, _distance)


func _get_move_frame(fighter: FighterState) -> int:
	return TurtleFrames.get_move_frame(fighter)


func _get_turn_frame(fighter: FighterState) -> int:
	return FighterFrames.get_turn_frame(fighter, TurtleFrames.TURN)


## In the water it always swims.
func _is_still(fighter: FighterState, moved: float) -> bool:
	return super(fighter, moved) and not fighter.is_in_water


func _show_details(fighter: FighterState, _attack: AttackData) -> void:
	_show_around(fighter, TurtleFrames.MOVES, _sprite.frame >= TurtleFrames.MOVES)
