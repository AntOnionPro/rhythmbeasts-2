class_name PigSkin
extends AcrobatSkin
## Draws the pig, the fire around it and the fist that it throws. The rest of its fire, that stays
## on the stage, is of [PigEffects].

## Height of the fist that flies away, in pixels of the art.
const FIST_Y := -25.0
## Where it leaves from, and where the other hand catches it.
const FIST_START := 4.0
const FIST_END := -12.0
## Steps in which it leaves and is caught.
const FIST_FIRST := 9
const FIST_LAST := 26
## Its frames: leaving with a short tail, flying on fire, and coming back.
const LEAVE_FRAMES := 2
const FIRE_FRAMES := 6
const BACK_FRAMES := 2
const FIRE_STEPS := 2

@onready var _fist: Sprite2D = %Fist


func _get_bodies() -> Array[Sprite2D]:
	return [_sprite, _fist]


func _get_special_frame(fighter: FighterState, _beat: float) -> int:
	return PigFrames.get_frame(fighter)


func _get_move_frame(fighter: FighterState) -> int:
	return PigFrames.get_move_frame(fighter)


func _get_turn_frame(fighter: FighterState) -> int:
	return FighterFrames.get_turn_frame(fighter, PigFrames.TURN)


## Under the ground only the arrow is seen. It also turns without fire.
func _show_details(fighter: FighterState, attack: AttackData) -> void:
	_sprite.visible = not Burrow.is_hidden(fighter)
	var is_in_air := fighter.attack > 0 and fighter.attack_in_air
	_show_around(fighter, PigFrames.MOVES, fighter.finisher > 0 or is_in_air)
	_show_fist(fighter, attack)


func _show_fist(fighter: FighterState, attack: AttackData) -> void:
	var step := fighter.attack_step
	_fist.visible = (
		fighter.finisher == PigFrames.ROCKET and step >= FIST_FIRST and step <= FIST_LAST
	)
	if not _fist.visible:
		return
	var rocket := attack as ComboData
	var far := fighter.thrown_distance / FightSimulation.UNITS_PER_PIXEL / StageView.PIXEL_SIZE
	var at := far
	@warning_ignore("integer_division")
	var frame := step / FIRE_STEPS
	if step <= rocket.startup_steps:
		at = lerpf(
			FIST_START, far, float(step - FIST_FIRST) / (rocket.startup_steps - FIST_FIRST + 1)
		)
		_fist.frame = frame % LEAVE_FRAMES
	elif step < rocket.return_step:
		_fist.frame = LEAVE_FRAMES + frame % FIRE_FRAMES
	else:
		var part := float(step - rocket.return_step + 1) / (FIST_LAST - rocket.return_step + 1)
		at = lerpf(far, FIST_END, part)
		_fist.frame = LEAVE_FRAMES + FIRE_FRAMES + frame % BACK_FRAMES
	_fist.position = Vector2(at, FIST_Y)
