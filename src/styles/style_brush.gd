class_name StyleBrush
extends RefCounted
## Paints with the style of a fighter wherever it goes. Its places are in pixels of the art.

const RADIUS := 66.0
## Loose spots around it, so that the edge is not a perfect circle.
const SPOTS := 2
const SPOT_DISTANCE := Vector2(44, 72)
const SPOT_RADIUS := Vector2(8, 18)
## It paints again after moving this far, or after some seconds without moving.
const STEP := 13.0
const REPEAT_TIME := 0.5

var kind := ArtStyle.Kind.PIXEL

var _last := Vector2.INF
var _wait := 0.0


func advance(delta: float, canvas: StyleCanvas, place: Vector2, size := 1.0) -> void:
	_wait -= delta
	if _wait > 0.0 and place.distance_to(_last) < STEP * size:
		return
	_wait = REPEAT_TIME
	_last = place
	canvas.stamp(place, RADIUS * size, kind)
	for i in SPOTS:
		var away := Vector2.from_angle(randf() * TAU)
		away *= randf_range(SPOT_DISTANCE.x, SPOT_DISTANCE.y) * size
		canvas.stamp(place + away, randf_range(SPOT_RADIUS.x, SPOT_RADIUS.y) * size, kind)
