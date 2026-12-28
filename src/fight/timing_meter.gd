class_name TimingMeter
extends Control
## Marks run to the paw in the middle and get there on each beat: that is when to hit. In the
## practice it also shows how far from the beat the last hits were.

const MAX_HITS := 16
const COLORS: Dictionary[BeatJudge.Timing, Color] = {
	BeatJudge.Timing.EARLY: Color("4fb3ff"),
	BeatJudge.Timing.ON_TIME: Color("5dff8f"),
	BeatJudge.Timing.LATE: Color("ff8a4c"),
}
## Blue, yellow and orange, that are never mistaken.
const SAFE_COLORS: Dictionary[BeatJudge.Timing, Color] = {
	BeatJudge.Timing.EARLY: Color("56b4e9"),
	BeatJudge.Timing.ON_TIME: Color("f0e442"),
	BeatJudge.Timing.LATE: Color("e0660a"),
}
const TEXTS: Dictionary[BeatJudge.Timing, String] = {
	BeatJudge.Timing.EARLY: "¡PRONTO!",
	BeatJudge.Timing.ON_TIME: "¡A TIEMPO!",
	BeatJudge.Timing.LATE: "¡TARDE!",
}
const BEATS_PER_BAR := 4
## Beats that each side of the track shows.
const SEEN_BEATS := 2
const PIXEL := 3.0
const DARK := Color("0c0916")
const FRAME_COLOR := Color("dc9a3a")
const TRACK_COLOR := Color("241a34")
const MARK_COLOR := Color("cfc4e6")
## The first beat of each bar.
const BAR_COLOR := Color("ffd25a")
const HALF_COLOR := Color("ff7a2a")
const TRACK_HEIGHT := 36.0
const MARK_WIDTH := 9.0
const PAW_PIXEL := 6.0
const PAW_PULSE := 3.0
const TEXT_TIME := 0.6
const TEXT_Y := 64.0
const ARROW_GAP := 15.0
const ARROW_STEPS := 4
const HISTORY_RECT := Rect2(0, 84, 540, 27)

var window_ms := 0
## Half of a beat: no hit can be farther.
var range_ms := 1.0
var beat := 0.0
var shows_history := false
## Moments between two beats in which there is a hit to do.
var half_beats: Array[float] = []

var _offsets: Array[int] = []
var _last_timing := BeatJudge.Timing.ON_TIME
var _text_time := 0.0


func _process(delta: float) -> void:
	_text_time = maxf(_text_time - delta, 0.0)
	queue_redraw()


func add_hit(offset_ms: int, timing: BeatJudge.Timing) -> void:
	_offsets.append(offset_ms)
	if _offsets.size() > MAX_HITS:
		_offsets.pop_front()
	_last_timing = timing
	_text_time = TEXT_TIME


static func get_color(timing: BeatJudge.Timing) -> Color:
	return SAFE_COLORS[timing] if Settings.has_safe_colors else COLORS[timing]


func clear() -> void:
	_offsets.clear()


func get_hit_count() -> int:
	return _offsets.size()


func get_average_ms() -> int:
	if _offsets.is_empty():
		return 0
	var total := 0
	for offset in _offsets:
		total += offset
	return roundi(float(total) / _offsets.size())


func _draw() -> void:
	var track := Rect2(0, 0, size.x, TRACK_HEIGHT)
	draw_rect(track.grow(PIXEL), DARK)
	draw_rect(track, FRAME_COLOR)
	draw_rect(track.grow(-PIXEL), TRACK_COLOR)
	_draw_window(track.grow(-PIXEL))
	for i in range(1, SEEN_BEATS + 1):
		var index := floori(beat) + i
		var is_bar := posmod(index, BEATS_PER_BAR) == 0
		_draw_marks(index, BAR_COLOR if is_bar else MARK_COLOR, 6.0 if is_bar else 15.0)
	for half in half_beats:
		if half > beat and half < beat + SEEN_BEATS:
			_draw_marks(half, HALF_COLOR, 15.0)
	_draw_paw()
	if _text_time > 0.0:
		var text_color := Color(get_color(_last_timing), minf(_text_time * 4.0, 1.0))
		MenuText.draw(self, TEXTS[_last_timing], Vector2(size.x / 2.0, TEXT_Y), 2.0, text_color)
		_draw_side(text_color)
	if shows_history:
		_draw_history()


## An arrow at the left of the text if it was early, or at its right if it was late.
func _draw_side(arrow_color: Color) -> void:
	if _last_timing == BeatJudge.Timing.ON_TIME:
		return
	var side := -1.0 if _last_timing == BeatJudge.Timing.EARLY else 1.0
	var reach := MenuText.get_width(TEXTS[_last_timing], 2.0) / 2.0 + ARROW_GAP
	var middle := Vector2(size.x / 2.0 + side * reach, TEXT_Y)
	for i in ARROW_STEPS:
		var height := PIXEL * 2.0 * (ARROW_STEPS - i)
		var corner := middle + Vector2(side * i * PIXEL * 2.0 - PIXEL, -height)
		var step := Rect2(corner, Vector2(PIXEL * 2.0, height * 2.0))
		draw_rect(step.grow(PIXEL), DARK)
		draw_rect(step, arrow_color)


func _get_beat_width() -> float:
	return size.x / 2.0 / SEEN_BEATS


## Where the marks are when a hit counts as being on time.
func _draw_window(inside: Rect2) -> void:
	var reach := roundf(_get_beat_width() * window_ms / (range_ms * 2.0) / PIXEL) * PIXEL
	var middle := inside.get_center().x
	var window := Rect2(middle - reach, inside.position.y, reach * 2.0, inside.size.y)
	draw_rect(window, Color(get_color(BeatJudge.Timing.ON_TIME), 0.3))


## One mark comes from each side. [param gap] is how much shorter than the track it is.
func _draw_marks(at: float, color: Color, gap: float) -> void:
	var distance := (at - beat) * _get_beat_width()
	# They appear little by little at the ends.
	var alpha := clampf((SEEN_BEATS - (at - beat)) * 3.0, 0.0, 1.0)
	var mark_color := Color(color, alpha)
	var height := TRACK_HEIGHT - gap
	for side: int in [-1, 1]:
		var x := size.x / 2.0 + side * distance - MARK_WIDTH / 2.0
		x = clampf(roundf(x / PIXEL) * PIXEL, PIXEL, size.x - MARK_WIDTH - PIXEL)
		draw_rect(Rect2(x, (TRACK_HEIGHT - height) / 2.0, MARK_WIDTH, height), mark_color)


## It grows and lights up on the beat, and with the color of a hit when there is one.
func _draw_paw() -> void:
	var pulse := pow(1.0 - fposmod(beat, 1.0), 3.0)
	var pixel := PAW_PIXEL + roundf(PAW_PULSE * pulse)
	var paw_color := MARK_COLOR.lerp(BAR_COLOR, 0.4 + 0.6 * pulse)
	if _text_time > 0.0:
		paw_color = get_color(_last_timing)
	var corner := Vector2(size.x, TRACK_HEIGHT) / 2.0 - Paw.SIZE * pixel / 2.0
	for offset: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
		Paw.draw(self, corner + offset * PIXEL, pixel, DARK)
	Paw.draw(self, corner, pixel, paw_color)


## Early hits are at the left and late ones at the right.
func _draw_history() -> void:
	var rect := HISTORY_RECT
	draw_rect(rect, Color(DARK, 0.75))
	var window := rect.size.x * window_ms / range_ms
	var window_rect := Rect2(rect.get_center().x - window / 2, rect.position.y, window, 27)
	draw_rect(window_rect, Color(get_color(BeatJudge.Timing.ON_TIME), 0.25))
	_draw_hit(0, Color.WHITE, PIXEL)
	for i in _offsets.size():
		var newest := i == _offsets.size() - 1
		var hit_color := get_color(_last_timing) if newest else Color(1, 1, 1, 0.35)
		_draw_hit(_offsets[i], hit_color, PIXEL * (3.0 if newest else 1.0))


func _draw_hit(offset_ms: int, hit_color: Color, width: float) -> void:
	var x := HISTORY_RECT.size.x / 2.0 * (1.0 + offset_ms / range_ms) - width / 2.0
	draw_rect(Rect2(x, HISTORY_RECT.position.y, width, HISTORY_RECT.size.y), hit_color)
