class_name KnockoutBurst
extends Sprite2D
## Burst in the edge of the screen through which a defeated fighter leaves.

const FRAME_TIME := 0.05
## Middle of the body, from the feet.
const BODY_CENTER := Vector2(0, -110)

var _has_left := false
var _time := 0.0


func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	var next := floori(_time / FRAME_TIME)
	if next < hframes:
		frame = next
	else:
		hide()


func show_state(fighter: FighterState, stage: StageData) -> void:
	if fighter.status != FighterState.Status.KO:
		_has_left = false
		return
	var center := Vector2(fighter.x, fighter.y) / FightSimulation.UNITS_PER_PIXEL + BODY_CENTER
	var view := Rect2(0, 0, stage.width, stage.width * 9.0 / 16.0)
	# It may leave by the top and come back, so only the sides and the bottom count.
	if _has_left or (center.x > 0.0 and center.x < view.end.x and center.y < view.end.y):
		return
	_has_left = true
	position = center.clamp(view.position, view.end)
	_time = 0.0
	frame = 0
	show()
