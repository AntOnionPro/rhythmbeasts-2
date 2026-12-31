class_name SpeedLines
extends Node2D
## What a fighter that moves fast leaves behind: thin lines of air, or the drawings of its
## character. They are part of the strength of the effects.

## Pixels per step from which they are seen: more than walking, even for the fastest one.
const MIN_SPEED := 10.0
const FADE_TIME := 0.12
const COLOR := Color("d6e8fa")
## The most that they are seen, for each strength of the effects.
const ALPHAS: Array[float] = [0.0, 0.3, 0.45, 0.6]
## Height from the feet, length and moment of each one. In pixels of the art and in parts.
const LINES: Array[Vector3] = [
	Vector3(9, 15, 0.0),
	Vector3(20, 22, 0.55),
	Vector3(31, 18, 0.25),
	Vector3(43, 26, 0.8),
	Vector3(52, 14, 0.4),
]
const START := 14.0
const TRAVEL := 26.0
const LOOPS := 3.4
## The drawings go around in all these frames, with the heels in the lower right corner.
const MARK_FRAMES := 8
const MARK_LOOPS := 1.5
const MARK_START := 4.0
const MARK_ALPHAS: Array[float] = [0.0, 0.5, 0.8, 1.0]

var _amount := 0.0
var _side := 1.0
var _time := 0.0
var _character: CharacterData
## The drawings in the style that is seen, or null if it leaves air.
var _marks: Texture2D


func _ready() -> void:
	Settings.graphics_changed.connect(_show_look)


func set_character(character: CharacterData) -> void:
	_character = character
	_show_look()


func _show_look() -> void:
	_marks = null
	if not _character or not _character.run_marks:
		return
	_marks = ArtStyle.pick(_character.run_marks, _character.art_style as ArtStyle.Kind)
	texture_filter = ArtStyle.get_filter(_marks != _character.run_marks)


## [param moved] is how far it went in the last step, in pixels.
func show_speed(moved: float, delta: float) -> void:
	var is_fast := absf(moved) >= MIN_SPEED
	if is_fast:
		_side = signf(moved)
	_amount = move_toward(_amount, float(is_fast), delta / FADE_TIME)
	visible = _amount > 0.0 and Settings.style_strength > 0
	_time += delta * (MARK_LOOPS if _marks else LOOPS)
	if visible:
		queue_redraw()


func _draw() -> void:
	if _marks:
		_draw_marks()
		return
	var pixel := StageView.PIXEL_SIZE
	var alpha := ALPHAS[clampi(Settings.style_strength, 0, ALPHAS.size() - 1)] * _amount
	for line in LINES:
		var part := fposmod(_time + line.z, 1.0)
		# Each one is born beside the body, gets longer and is left behind.
		var length := roundf(line.y * sin(PI * part))
		var from := roundf(START + TRAVEL * part)
		var strength := alpha * (1.0 - part)
		for piece: Vector2 in [Vector2(0.0, 1.0), Vector2(0.5, 0.5)]:
			var width := roundf(length * piece.y)
			var x := from + roundf(length * piece.x)
			var left := -(x + width) if _side > 0.0 else x
			var rect := Rect2(left, -line.x, width, 1.0)
			# The half that is farther is also seen less.
			draw_rect(Rect2(rect.position * pixel, rect.size * pixel), Color(COLOR, strength * 0.6))


func _draw_marks() -> void:
	var source := Vector2(_marks.get_width() / float(MARK_FRAMES), _marks.get_height())
	var size := source / ArtStyle.get_detail(_marks, _character.run_marks)
	var frame := floori(fposmod(_time, 1.0) * MARK_FRAMES)
	var alpha := MARK_ALPHAS[clampi(Settings.style_strength, 0, MARK_ALPHAS.size() - 1)] * _amount
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(_side, 1.0) * StageView.PIXEL_SIZE)
	var area := Rect2(Vector2(-MARK_START - size.x, -size.y), size)
	var region := Rect2(Vector2(frame * source.x, 0.0), source)
	draw_texture_rect_region(_marks, area, region, Color(Color.WHITE, alpha))
