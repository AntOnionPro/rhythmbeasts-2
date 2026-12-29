class_name StoryStorm
extends Control
## The clouds, the rain, the light of each lightning and the mist of the sea. It goes over the
## introduction and the map, to join them while the camera goes down.

## The rain stops over the map.
const STOP_TIME := 1.4
## Pixels per second of the drops at the back and at the front.
const FALLS: Array[Vector2] = [Vector2(-105, 420), Vector2(-180, 720)]
const DROPS: Array[Texture2D] = [
	preload("res://assets/story/intro/raindrops_0.png"),
	preload("res://assets/story/intro/raindrops_1.png"),
]
const CLOUDS: Array[Texture2D] = [
	preload("res://assets/story/intro/storm_clouds_0.png"),
	preload("res://assets/story/intro/storm_clouds_1.png"),
]
const MIST := preload("res://assets/story/intro/sea_mist.png")
const MIST_SPEED := 22.0
## Faint, because the sky already lights up behind the name of the game.
const LIGHT := Color(0.82, 0.9, 1.0, 0.08)

var _time := 0.0


func show_time(time: float) -> void:
	_time = time
	visible = time >= StoryIntro.HILL_TIME and time < StoryIntro.END_TIME + STOP_TIME
	if visible:
		queue_redraw()


## [param time] counts from the arrival of the name, and before it is negative.
static func draw_clouds(canvas: CanvasItem, time: float, place: Vector2) -> void:
	for i in CLOUDS.size():
		var width := CLOUDS[i].get_width()
		var x := -fposmod(time * (7.0 + i * 9.0) + i * 300.0, width)
		for start: float in [x, x + width]:
			canvas.draw_texture(CLOUDS[i], (Vector2(start, 0) + place).round())


func _draw() -> void:
	var start := StoryIntro.TITLE_TIME
	var left := 1.0 - smoothstep(0.0, STOP_TIME, _time - StoryIntro.END_TIME)
	var shown := Color(1, 1, 1, left)
	var fall := StoryIntro.get_fall(_time)
	if fall > 0.0:
		var x := -fposmod(_time * MIST_SPEED, MIST.get_width())
		var y := roundf(size.y * (1.0 - fall)) - MIST.get_height() / 2.0
		for place: float in [x, x + MIST.get_width()]:
			draw_texture(MIST, Vector2(place, y).round(), shown)
	for i in DROPS.size():
		var area := DROPS[i].get_size()
		var fallen := FALLS[i] * (_time - start) - Vector2(0, fall * size.y)
		var corner := (fallen.posmodv(area) - area).round()
		for x in 2:
			for y in 2:
				draw_texture(DROPS[i], corner + area * Vector2(x, y), shown)
	for lightning in StoryIntro.LIGHTNINGS:
		var light := StoryIntro.get_lightning(_time, lightning)
		if light > 0.0:
			var color := Color(LIGHT, LIGHT.a * light * Settings.get_flash_strength())
			draw_rect(Rect2(Vector2.ZERO, size), color)
