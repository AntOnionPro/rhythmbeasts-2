class_name BodyFire
extends Sprite2D
## Flames over a fighter who was left on fire. They get smaller when they are about to go out.

const SHEET := preload("res://assets/effects/body_fire.png")
const FRAMES := 8
const FRAME_STEPS := 4
## Middle of the feet in each frame.
const FEET := Vector2(32, 68)
## Steps that they take to go out.
const FADE_STEPS := 18.0


func _init() -> void:
	texture = SHEET
	texture_filter = TEXTURE_FILTER_NEAREST
	hframes = FRAMES
	centered = false
	offset = -FEET
	hide()


func show_state(fighter: FighterState) -> void:
	visible = fighter.fire_steps > 0
	if not visible:
		return
	@warning_ignore("integer_division")
	frame = FRAMES - 1 - fighter.fire_steps / FRAME_STEPS % FRAMES
	var strength := minf(fighter.fire_steps / FADE_STEPS, 1.0)
	scale = Vector2(fighter.facing, lerpf(0.4, 1.0, strength)) * StageView.PIXEL_SIZE
	modulate.a = lerpf(0.3, 1.0, strength)
