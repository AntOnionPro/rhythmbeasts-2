class_name ComicClash
extends Control
## The lines of speed of the start of a round, on the sides of the screen while a clash lasts.

## It lasts much longer than the start, so who wants less flashes sees them slower.
const SLOW_LINES_TIME := 0.3

@export var lines: Texture2D

var _time := 0.0


func _ready() -> void:
	hide()


func _process(delta: float) -> void:
	if visible:
		_time += delta
		queue_redraw()


## [param amount] goes from 0 to 1.
func show_amount(amount: float) -> void:
	visible = amount > 0.0
	modulate.a = amount


## Without flashes, they stay still.
func get_frame() -> int:
	if not Settings.get_flash_strength():
		return 0
	var frame_time := SLOW_LINES_TIME if Settings.flashes else ComicStart.LINES_TIME
	return floori(_time / frame_time) % ComicStart.LINES_FRAMES


func _draw() -> void:
	ComicStart.draw_lines(self, lines, get_frame())
