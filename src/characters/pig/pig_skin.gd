class_name PigSkin
extends FighterSkin
## Draws the pig. Its fire on the stage is of [PigEffects].


func _get_own_frame(fighter: FighterState, _beat: float) -> int:
	return PigFrames.get_frame(fighter)


## Under the ground only the arrow is seen.
func _show_details(fighter: FighterState, _attack: AttackData) -> void:
	_sprite.visible = not Burrow.is_hidden(fighter)
