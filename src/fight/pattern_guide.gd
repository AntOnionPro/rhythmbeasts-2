class_name PatternGuide
extends Control
## Rhythm of a combo of the song: a paw for each hit, as far from the others as they sound. It
## is only shown if it has already been discovered, or in the practice.

const PAW_PIXEL := 4.0
const EDGE := 3.0
const HALF_BEAT_WIDTH := 27.0
const TITLE_SCALE := 2.0
const TITLE_GAP := 33.0
const PADDING := 15.0
const HEIGHT := 48.0
const BACK_COLOR := Color(0.05, 0.035, 0.09, 0.8)
const REST_COLOR := Color("6a5880")
const NEXT_COLOR := Color("efe6ff")
const DONE_COLOR := Color("ffd25a")
const COMPLETE_COLOR := Color("ff7a2a")
const COMPLETE_TIME := 1.2
const BLINKS := 6.0

var pattern: SongPattern

var _progress := 0
var _complete_time := 0.0


func _process(delta: float) -> void:
	if _complete_time > 0.0:
		_complete_time -= delta
		queue_redraw()


func show_progress(fighter: FighterState) -> void:
	var progress := PatternTracker.get_progress(fighter, pattern)
	if progress != _progress:
		_progress = progress
		queue_redraw()


func complete() -> void:
	_complete_time = COMPLETE_TIME
	queue_redraw()


## Returns the beats of the hits between two beats that are still to come.
func get_next_half_beats(fighter: FighterState) -> Array[float]:
	var beats: Array[float] = []
	if _progress < 2:
		return beats
	var start := fighter.pattern_hits[-_progress]
	for i in range(_progress, pattern.notes.size()):
		if pattern.notes[i] % 2:
			beats.append((start + pattern.notes[i]) / 2.0)
	return beats


func _draw() -> void:
	if not pattern:
		return
	var title_width := MenuText.get_width(pattern.title, TITLE_SCALE)
	var first := PADDING + title_width + TITLE_GAP
	var last: int = pattern.notes.back()
	var width := first + last * HALF_BEAT_WIDTH + Paw.SIZE.x * PAW_PIXEL + PADDING
	draw_rect(Rect2(0, 0, width, HEIGHT), BACK_COLOR)
	var is_complete := _complete_time > 0.0
	var is_steady := Settings.flashes > 0
	var is_lit := is_complete and (is_steady or fmod(_complete_time * BLINKS, 1.0) < 0.5)
	var title_color := COMPLETE_COLOR if is_lit else Color.WHITE
	var middle := Vector2(PADDING + title_width / 2.0, HEIGHT / 2.0)
	MenuText.draw(self, pattern.title, middle, TITLE_SCALE, title_color)
	for i in pattern.notes.size():
		var corner := Vector2(first + pattern.notes[i] * HALF_BEAT_WIDTH, 0)
		corner.y = (HEIGHT - Paw.SIZE.y * PAW_PIXEL) / 2.0
		var paw_color := REST_COLOR
		if is_complete:
			paw_color = COMPLETE_COLOR if is_lit else DONE_COLOR
		elif i < _progress:
			paw_color = DONE_COLOR
		elif i == _progress:
			paw_color = NEXT_COLOR
		Paw.draw(self, corner + Vector2.ONE * EDGE, PAW_PIXEL, Color.BLACK)
		Paw.draw(self, corner, PAW_PIXEL, paw_color)
