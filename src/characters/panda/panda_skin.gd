class_name PandaSkin
extends FighterSkin
## Draws the panda, that sits if it is still. Its fans on the stage are of [PandaEffects].

## Seconds that it has been still, even if it has made gestures.
var _rest_time := 0.0


func show_state(fighter: FighterState, attack: AttackData, moved: float, beat: float) -> void:
	_rest_time = _rest_time + get_process_delta_time() if _is_still(fighter, moved) else 0.0
	super(fighter, attack, moved, beat)


func _get_own_frame(fighter: FighterState, beat: float) -> int:
	return PandaFrames.get_frame(fighter, beat)


func _get_still_frame(idle_frame: int, delta: float) -> int:
	return PandaFrames.get_seated_frame(super(idle_frame, delta), _rest_time)
