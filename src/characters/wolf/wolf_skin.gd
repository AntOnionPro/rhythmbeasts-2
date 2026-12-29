class_name WolfSkin
extends FighterSkin
## Draws the wolf, the marks of its claws and its fists while they are hot.

## Steps in which the marks of the claws are still seen after the attack.
const TRAIL_FADE := 4
## Frames of the marks of each attack: on the beat first and then off it.
const TRAIL_COUNT := 3
## First row of the marks of the special move: one for each arm.
const SPECIAL_TRAIL := 2
## Steps of the special move until each frame of the marks ends.
const SPECIAL_TRAIL_ENDS: Array[int] = [2, 6, 9]

@onready var _trail: Sprite2D = %Trail
@onready var _fists: Sprite2D = %Fists


func _get_bodies() -> Array[Sprite2D]:
	return [_sprite, _fists]


func _get_own_frame(fighter: FighterState, _beat: float) -> int:
	if fighter.status == FighterState.Status.SPECIAL:
		return WolfFrames.get_special_frame(fighter)
	return -1


func _show_details(fighter: FighterState, attack: AttackData) -> void:
	_fists.frame = _sprite.frame
	_fists.visible = fighter.hot_meter > 0
	_show_trail(fighter, attack)


## Marks left by the claws. They are orange on the beat and gray off it.
func _show_trail(fighter: FighterState, attack: AttackData) -> void:
	if fighter.status == FighterState.Status.SPECIAL:
		_show_special_trail(fighter)
		return
	var age := fighter.attack_step - attack.startup_steps if attack else 0
	_trail.visible = age > 0 and age <= attack.active_steps + TRAIL_FADE
	if not _trail.visible:
		return
	var column := 0
	if age > 1:
		column = 1 if age <= attack.active_steps else 2
	if not fighter.attack_on_time:
		column += TRAIL_COUNT
	_trail.frame_coords = Vector2i(column, fighter.attack - 1)


## The marks are on fire while there is heat of the lava left.
func _show_special_trail(fighter: FighterState) -> void:
	var column := 0
	while column < TRAIL_COUNT and fighter.special_step >= SPECIAL_TRAIL_ENDS[column]:
		column += 1
	_trail.visible = fighter.special_swipes > 0 and column < TRAIL_COUNT
	if not _trail.visible:
		return
	if fighter.hot_meter:
		column += TRAIL_COUNT
	_trail.frame_coords = Vector2i(column, SPECIAL_TRAIL + WolfFrames.get_arm(fighter))
