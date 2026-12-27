class_name ComicStart
extends Control
## Announces that the fight starts, with a burst and lines of speed on the sides.

const TEXT := "¡A PELEAR!"
## Steps of the fight in which it is shown.
const STEPS := 45
const POP_TIME := 0.18
const POP := 1.5
## Middle of the burst, as a part of the screen.
const PLACE := Vector2(0.5, 0.37)
const LINES_FRAMES := 3
const LINES_TIME := 0.08

@export var burst: Texture2D
@export var lines: Texture2D
@export var look: ComicLook

var _pop := 1.0
var _time := 0.0
var _tween: Tween


func _ready() -> void:
	hide()


func _process(delta: float) -> void:
	if visible:
		_time += delta
		queue_redraw()


func show_state(state: FightState) -> void:
	var started := MatchRules.ROUND_STEPS - state.phase_steps
	var is_starting := state.phase == FightState.Phase.FIGHT and started < STEPS
	if is_starting and not visible:
		_time = 0.0
		if _tween:
			_tween.kill()
		_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_tween.tween_property(self, "_pop", 1.0, POP_TIME).from(POP)
	visible = is_starting


func _draw() -> void:
	var frame := Vector2(lines.get_width() / float(LINES_FRAMES), lines.get_height())
	var index := floori(_time / LINES_TIME) % LINES_FRAMES
	var region := Rect2(Vector2(frame.x * index, 0), frame)
	draw_texture_rect_region(lines, Rect2(Vector2.ZERO, size), region)
	draw_set_transform((size * PLACE).round(), 0.0, Vector2.ONE * _pop)
	var burst_size := burst.get_size() * ComicText.PIXEL
	draw_texture_rect(burst, Rect2(-burst_size / 2.0, burst_size), false)
	ComicText.draw(self, TEXT, Vector2.ZERO, look)
	draw_set_transform(Vector2.ZERO)
