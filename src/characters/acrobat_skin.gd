class_name AcrobatSkin
extends FighterSkin
## Draws a fighter who has frames for its combos of always the same keys, for its attacks of the
## air and for turning when it jumps while running. What surrounds the body in them is in two
## sheets, one behind it and one over it, that start in the first of those frames.

## What surrounds an attack of the air is brighter on the beat.
@export var on_time_color := Color.WHITE
@export var off_beat_color := Color(0.62, 0.64, 0.7, 0.6)

var _has_jumped := false

@onready var _around: Array[Sprite2D] = [%MoveBack, %MoveFront]


func _show_look() -> void:
	super()
	if not _character:
		return
	for sprite in _around:
		ArtStyle.dress(sprite, ArtStyle.get_shown(_character.art_style as ArtStyle.Kind))


func _get_own_frame(fighter: FighterState, beat: float) -> int:
	var frame := _get_special_frame(fighter, beat)
	if frame < 0:
		frame = _get_move_frame(fighter)
	if frame >= 0:
		return frame
	# Going off a ledge is not a jump: the turn would start in the middle.
	_has_jumped = not fighter.on_floor and (_has_jumped or fighter.velocity_y < 0)
	return _get_turn_frame(fighter) if _has_jumped else -1


func _get_special_frame(_fighter: FighterState, _beat: float) -> int:
	return -1


## Returns the frame of the last hit of a combo or of an attack of the air, or -1.
func _get_move_frame(_fighter: FighterState) -> int:
	return -1


## Returns the frame of a jump while running, or -1.
func _get_turn_frame(_fighter: FighterState) -> int:
	return -1


## [param first] is the first frame of the body that has something around.
func _show_around(fighter: FighterState, first: int, is_seen: bool) -> void:
	var color := Color.WHITE
	if fighter.attack_in_air:
		color = on_time_color if fighter.attack_on_time else off_beat_color
	for sprite in _around:
		sprite.visible = is_seen
		if is_seen:
			sprite.frame = _sprite.frame - first
			sprite.modulate = color
