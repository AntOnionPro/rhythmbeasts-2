class_name PandaSkin
extends AcrobatSkin
## Draws the panda, that sits if it is still, and the petals and the bamboo around it. Its fans on
## the stage are of [PandaEffects].

## Seconds that it has been still, even if it has made gestures.
var _rest_time := 0.0


func show_state(fighter: FighterState, attack: AttackData, moved: float, beat: float) -> void:
	_rest_time = _rest_time + get_process_delta_time() if _is_still(fighter, moved) else 0.0
	super(fighter, attack, moved, beat)


func _get_special_frame(fighter: FighterState, beat: float) -> int:
	return PandaFrames.get_frame(fighter, beat)


func _get_move_frame(fighter: FighterState) -> int:
	return PandaFrames.get_move_frame(fighter)


func _get_turn_frame(fighter: FighterState) -> int:
	return FighterFrames.get_turn_frame(fighter, PandaFrames.TURN)


func _get_still_frame(idle_frame: int, delta: float) -> int:
	return PandaFrames.get_seated_frame(super(idle_frame, delta), _rest_time)


func _show_details(fighter: FighterState, _attack: AttackData) -> void:
	_show_around(fighter, PandaFrames.MOVES, _sprite.frame >= PandaFrames.MOVES)
