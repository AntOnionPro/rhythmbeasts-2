class_name FighterView
extends Node2D
## Shows a fighter as a box, until there is art.

const FLASH_TIME := 0.15
const FACE_SIZE := Vector2(26, 26)

@export var color := Color.WHITE

var _facing := 1
var _flash_color := Color.TRANSPARENT


## Places the box between two states, since the screen may be faster than the simulation.
func show_state(previous: FighterState, current: FighterState, weight: float) -> void:
	var from := Vector2(previous.x, previous.y)
	var to := Vector2(current.x, current.y)
	position = from.lerp(to, weight) / FightSimulation.UNITS_PER_PIXEL
	if _facing != current.facing:
		_facing = current.facing
		queue_redraw()


func flash(flash_color: Color) -> void:
	_flash_color = flash_color
	queue_redraw()
	await get_tree().create_timer(FLASH_TIME).timeout
	_flash_color = Color.TRANSPARENT
	queue_redraw()


func _draw() -> void:
	var size := (
		Vector2(FightSimulation.BODY_WIDTH, FightSimulation.BODY_HEIGHT)
		/ FightSimulation.UNITS_PER_PIXEL
	)
	var body := Rect2(Vector2(-size.x / 2, -size.y), size)
	draw_rect(body, color.blend(_flash_color))
	draw_rect(body, Color.BLACK, false, 6.0)
	# A square on the side it is looking at.
	var face := Vector2(_facing * (size.x / 2 - FACE_SIZE.x), -size.y * 0.8)
	draw_rect(Rect2(face - FACE_SIZE / 2, FACE_SIZE), Color.BLACK)
