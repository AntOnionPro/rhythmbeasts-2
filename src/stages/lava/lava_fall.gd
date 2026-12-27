class_name LavaFall
extends Node2D
## Draws one of the falls of lava. Its units are pixels of the art.

const FRAMES_PER_SECOND := 14.0
## Seconds that the last of the lava takes to reach the floor.
const END_TIME := 0.2
const DROP_COLORS: Array[Color] = [Color("ffd25a"), Color("fda23a"), Color("f57a2a")]
const GLOW_COLOR := Color("ff9a35")
const DROPS := 14
const DROP_SPEED := 150.0

## Where the lava is inside the frames of the art.
@export var stream_left := 0
@export var stream_width := 0
## Whether a light warns where the lava comes from. Not needed if its source is seen.
@export var has_source_light := true

var _time := 0.0
var _end := 1.0
var _phase := LavaFalls.Phase.WAITING
var _beat := 0.0

@onready var _stream: Sprite2D = $Stream
@onready var _splash: Sprite2D = $Splash
@onready var _height := _stream.texture.get_height()


## [param drop] is how much of the way to the floor the lava has done, from 0 to 1.
func show_phase(phase: LavaFalls.Phase, drop: float, beat: float) -> void:
	_beat = beat
	_time += get_process_delta_time()
	if _phase == LavaFalls.Phase.FALLING and phase != _phase:
		_end = 0.0
	_phase = phase
	var falls := phase == LavaFalls.Phase.FALLING
	if falls:
		_end = 0.0
	else:
		_end = minf(_end + get_process_delta_time() / END_TIME, 1.0)
	_stream.visible = falls or _end < 1.0
	_splash.visible = _stream.visible and (not falls or drop >= 1.0)
	var frame := posmod(floori(_time * FRAMES_PER_SECOND), _stream.hframes)
	_stream.frame = frame
	_splash.frame = frame
	var cut: ShaderMaterial = _stream.material
	cut.set_shader_parameter("from", _end)
	cut.set_shader_parameter("to", drop if falls else 1.0)
	queue_redraw()


func _draw() -> void:
	if _phase == LavaFalls.Phase.WAITING:
		return
	var pulse := 1.0 - 0.45 * fposmod(_beat, 1.0)
	_draw_glow(_height, -1, pulse)
	if _phase == LavaFalls.Phase.WARNING:
		if has_source_light:
			_draw_glow(0, 1, pulse)
		_draw_drops()


## Light on the floor or on the source, made of rows that get shorter.
func _draw_glow(y: int, direction: int, strength: float) -> void:
	const ROWS := 12
	for i in ROWS:
		var width := roundi((stream_width + 20) * sqrt(1.0 - float(i) / ROWS))
		var left := stream_left + roundi((stream_width - width) / 2.0)
		var row := y + i if direction > 0 else y - 1 - i
		var alpha := strength * (1.0 - float(i) / ROWS)
		draw_rect(Rect2(left, row, width, 1), Color(GLOW_COLOR, snappedf(alpha, 0.15)))


func _draw_drops() -> void:
	var way := _height + 20.0
	for i in DROPS:
		var x := stream_left + 2 + posmod(i * i * 7 + i * 3, stream_width - 4)
		var y := fposmod(_time * DROP_SPEED + i * 0.618 * way, way) - 6.0
		if y < _height - 3:
			draw_rect(Rect2(x, floorf(y), 1 + i % 2, 4 + i % 4), DROP_COLORS[i % 3])
