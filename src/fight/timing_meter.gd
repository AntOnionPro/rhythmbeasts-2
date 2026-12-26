class_name TimingMeter
extends Control
## Shows the beat and how far from it the last hits were.

const MAX_HITS := 16
const COLORS: Dictionary[BeatJudge.Timing, Color] = {
	BeatJudge.Timing.EARLY: Color("4fb3ff"),
	BeatJudge.Timing.ON_TIME: Color("5dff8f"),
	BeatJudge.Timing.LATE: Color("ff8a4c"),
}
const BEATS_PER_BAR := 4
const LIGHT_SIZE := 44.0
const LIGHT_GAP := 24.0

var window_ms := 0
## Half of a beat: no hit can be farther.
var range_ms := 1.0
var beat := 0.0

var _offsets: Array[int] = []
var _last_color := Color.WHITE


func _process(_delta: float) -> void:
	queue_redraw()


func add_hit(offset_ms: int, timing: BeatJudge.Timing) -> void:
	_offsets.append(offset_ms)
	if _offsets.size() > MAX_HITS:
		_offsets.pop_front()
	_last_color = COLORS[timing]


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
	_draw_beat_lights()
	var bar := Rect2(0, size.y - 60, size.x, 60)
	draw_rect(bar, Color(0, 0, 0, 0.6))
	var window := size.x * window_ms / range_ms
	draw_rect(
		Rect2(size.x / 2 - window / 2, bar.position.y, window, bar.size.y),
		Color(COLORS[BeatJudge.Timing.ON_TIME], 0.25)
	)
	_draw_mark(bar, 0, Color.WHITE, 4.0)
	for i in _offsets.size():
		var newest := i == _offsets.size() - 1
		var mark_color := _last_color if newest else Color(1, 1, 1, 0.35)
		_draw_mark(bar, _offsets[i], mark_color, 10.0 if newest else 4.0)


func _draw_mark(bar: Rect2, offset_ms: int, color: Color, width: float) -> void:
	var x := size.x / 2 * (1.0 + offset_ms / range_ms)
	draw_line(Vector2(x, bar.position.y), Vector2(x, bar.end.y), color, width)


## One light per beat of the bar. The current one shines on the beat and fades out.
func _draw_beat_lights() -> void:
	var width := BEATS_PER_BAR * LIGHT_SIZE + (BEATS_PER_BAR - 1) * LIGHT_GAP
	var current := posmod(floori(beat), BEATS_PER_BAR)
	for i in BEATS_PER_BAR:
		var x := (size.x - width) / 2 + i * (LIGHT_SIZE + LIGHT_GAP)
		var light := 1.0 - fposmod(beat, 1.0) if i == current else 0.0
		var light_color := Color(0.25, 0.25, 0.3).lerp(Color("ffdc4a"), light)
		draw_rect(Rect2(x, 0, LIGHT_SIZE, LIGHT_SIZE), light_color)
