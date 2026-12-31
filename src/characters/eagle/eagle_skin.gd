class_name EagleSkin
extends AcrobatSkin
## Draws the eagle, that meditates if it is still and flies over its shadow in its hunt, and the
## strokes of wind around it. The wind of its special and the shadow are of [EagleEffects].

## Seconds that it has been still, even if it has made gestures.
var _rest_time := 0.0
var _altitude := 0
var _falls := false


func show_state(fighter: FighterState, attack: AttackData, moved: float, beat: float) -> void:
	_rest_time = _rest_time + get_process_delta_time() if _is_still(fighter, moved) else 0.0
	if fighter.altitude != _altitude:
		_falls = fighter.altitude < _altitude
		_altitude = fighter.altitude
	super(fighter, attack, moved, beat)


func _get_special_frame(fighter: FighterState, beat: float) -> int:
	return EagleFrames.get_frame(fighter, beat, _falls)


func _get_move_frame(fighter: FighterState) -> int:
	return EagleFrames.get_move_frame(fighter)


func _get_turn_frame(fighter: FighterState) -> int:
	return EagleFrames.get_turn_frame(fighter)


func _get_still_frame(idle_frame: int, delta: float) -> int:
	return EagleFrames.get_meditating_frame(super(idle_frame, delta), _rest_time)


func _show_details(fighter: FighterState, _attack: AttackData) -> void:
	_show_around(fighter, EagleFrames.MOVES, _sprite.frame >= EagleFrames.MOVES)
	_sprite.position.y = -float(fighter.altitude) / FightSimulation.UNITS_PER_PIXEL / scale.y
	_sprite.visible = fighter.altitude < SkyHunt.ALTITUDE
