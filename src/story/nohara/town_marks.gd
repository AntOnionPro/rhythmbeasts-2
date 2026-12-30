class_name TownMarks
extends Node2D
## Arrows over who has something to say, also at the edge of the screen when they are far, and the
## key to talk. It is drawn over the town, in pixels of the screen.

const GOLD := Color("ffd25a")
const DARK := Color("120c1c")
const HEAD := 42.0
const MARGIN := 16.0
## The arrows do not go over what is at the bottom.
const BOTTOM := 74.0

var town: NoharaTown
## Places in the town that have something to say.
var goals: Array[Vector2] = []
## Where the key to talk or to open something is shown, if there is something.
var has_action := false
var action_place := Vector2.ZERO

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	if not town:
		return
	var inside := Rect2(Vector2.ZERO, NoharaTown.VIEW).grow(-MARGIN)
	inside.size.y -= BOTTOM - MARGIN
	for goal in goals:
		var place := goal + town.position - Vector2(0, HEAD)
		if inside.has_point(place):
			var jump := roundf(absf(sin(_time * 4.5)) * 5.0)
			_draw_arrow(place - Vector2(0, jump), PI / 2.0)
		else:
			var edge := place.clamp(inside.position, inside.end)
			_draw_arrow(edge, (place - edge).angle())
	if has_action:
		var place := action_place + town.position + Vector2(0, 14)
		var text := Controls.fill("{attack_1}")
		var width := AlbumText.get_width(text) + 8.0
		var key := Rect2(place - Vector2(roundf(width / 2.0), 5), Vector2(width, 13))
		draw_rect(key, DARK)
		draw_rect(key.grow(-1.0), Color("d8c8b8"))
		AlbumText.draw(self, text, key.position + Vector2(4, 2))


func _draw_arrow(tip: Vector2, angle: float) -> void:
	for layer: Array in [[8.0, DARK], [5.0, GOLD]]:
		var size: float = layer[0]
		var points: PackedVector2Array = []
		for corner: Vector2 in [Vector2(size, 0), Vector2(-size, -size), Vector2(-size, size)]:
			points.append((tip + corner.rotated(angle)).round())
		draw_colored_polygon(points, layer[1])
