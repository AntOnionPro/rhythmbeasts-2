class_name TurtleSkin
extends FighterSkin
## Draws the turtle, that swims in the water. Its bubble, its wave and its storm are of
## [TurtleEffects].


func _get_own_frame(fighter: FighterState, beat: float) -> int:
	return TurtleFrames.get_frame(fighter, beat, _distance)


## In the water it always swims.
func _is_still(fighter: FighterState, moved: float) -> bool:
	return super(fighter, moved) and not fighter.is_in_water
