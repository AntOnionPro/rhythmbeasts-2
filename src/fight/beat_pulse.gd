class_name BeatPulse
extends Control
## Lights the edges of the screen on each beat, to follow the rhythm without hearing the song.

const WIDTH := 21.0
const COLOR := Color("cfc4e6")
## The first beat of each bar.
const BAR_COLOR := Color("ffd25a")
const STRENGTH := 0.75

var beat := 0.0


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var is_bar := posmod(floori(beat), TimingMeter.BEATS_PER_BAR) == 0
	var strength := STRENGTH * pow(1.0 - fposmod(beat, 1.0), 2.0)
	var edge := Color(BAR_COLOR if is_bar else COLOR, strength)
	draw_rect(Rect2(0, 0, size.x, WIDTH), edge)
	draw_rect(Rect2(0, size.y - WIDTH, size.x, WIDTH), edge)
	draw_rect(Rect2(0, WIDTH, WIDTH, size.y - WIDTH * 2.0), edge)
	draw_rect(Rect2(size.x - WIDTH, WIDTH, WIDTH, size.y - WIDTH * 2.0), edge)
