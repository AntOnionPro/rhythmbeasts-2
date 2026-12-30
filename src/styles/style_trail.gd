class_name StyleTrail
extends SubViewport
## Remembers where each style was painted. Each color channel is a style and white is another
## one. The newest one covers the others, and all of them dry after some seconds.

const BRUSH := preload("res://assets/styles/brush.png")
const COLORS: Dictionary[ArtStyle.Kind, Color] = {
	ArtStyle.Kind.PIXEL: Color.RED,
	ArtStyle.Kind.WATERCOLOR: Color.GREEN,
	ArtStyle.Kind.FLAT: Color.BLUE,
	ArtStyle.Kind.JELLY: Color.WHITE,
}
const APPEAR_TIME := 0.16
const DRY_TIME := 1.3
## It opens a little after touching the stage.
const OPEN_TIME := 0.5
const FIRST_SIZE := 0.7

## Seconds before it starts to dry.
var stay_time := 2.8

var _stamps: Array[Stamp] = []
var _time := 0.0
var _sheet := Node2D.new()


class Stamp:
	var place: Vector2
	var radius: float
	var color: Color
	var born: float


## [param area] is the size of what is painted, in pixels of its art.
func _init(area: Vector2i) -> void:
	size = area
	disable_3d = true
	render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	render_target_update_mode = SubViewport.UPDATE_ONCE
	var ground := ColorRect.new()
	ground.color = Color.BLACK
	ground.size = area
	add_child(ground)
	add_child(_sheet)
	_sheet.draw.connect(_draw_stamps)


func is_empty() -> bool:
	return _stamps.is_empty()


func clear() -> void:
	_stamps.clear()


## Moves all that was painted. [param move] receives each place and returns the new one.
func drift(move: Callable) -> void:
	for one in _stamps:
		one.place = move.call(one.place)


func stamp(place: Vector2, radius: float, kind: ArtStyle.Kind) -> void:
	var new := Stamp.new()
	new.place = place
	new.radius = radius
	new.color = COLORS[kind]
	new.born = _time
	_stamps.append(new)


func advance(delta: float) -> void:
	if is_empty():
		return
	_time += delta
	while _stamps and _time - _stamps[0].born > APPEAR_TIME + stay_time + DRY_TIME:
		_stamps.pop_front()
	render_target_update_mode = SubViewport.UPDATE_ONCE
	_sheet.queue_redraw()


func _draw_stamps() -> void:
	for one in _stamps:
		var age := _time - one.born
		var left := APPEAR_TIME + stay_time + DRY_TIME - age
		var strength := minf(age / APPEAR_TIME, 1.0) * clampf(left / DRY_TIME, 0.0, 1.0)
		var radius := one.radius * lerpf(FIRST_SIZE, 1.0, minf(age / OPEN_TIME, 1.0))
		var half := Vector2.ONE * radius
		var area := Rect2(one.place - half, half * 2.0)
		_sheet.draw_texture_rect(BRUSH, area, false, Color(one.color, strength))
