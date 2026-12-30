class_name Threads
extends RefCounted
## Turns a drawing into threads that the hole swallows.

const WIDTH := 2


## A number from 0 to 1 that is always the same for the same values.
static func get_noise(index: int, kind: int) -> float:
	return fposmod(sin(index * 127.1 + kind * 311.7) * 43758.5453, 1.0)


## [param part] is the drawing in its sheet, [param corner] where it was, [param amount] how much
## of the way it has gone, and [param target] where it goes.
## [param pixel] is how many pixels of the sheet are in one of the art.
static func draw(
	canvas: CanvasItem,
	sheet: Texture2D,
	part: Rect2,
	corner: Vector2,
	amount: float,
	target: Vector2,
	is_flipped := false,
	pixel := 1.0
) -> void:
	var size := part.size / pixel
	for x in range(0, int(size.x), WIDTH):
		var middle := absf(x / size.x - 0.5)
		var gone := clampf(amount * 1.6 - get_noise(x, 4) * 0.45 - 0.15 * middle, 0.0, 1.0)
		if gone >= 1.0:
			continue
		var from := corner + Vector2(x + 1, size.y / 2.0)
		var head := from.lerp(target, pow(gone, 1.8))
		var tail := from.lerp(target, pow(clampf(gone * 1.6 - 0.6, 0.0, 1.0), 1.5))
		var length := size.y * (1.0 - gone * 0.5) + head.distance_to(tail)
		var way := (target - from).angle() + PI / 2.0
		var turn := lerp_angle(0.0, way, smoothstep(0.0, 0.35, gone))
		var width := maxf(WIDTH * (1.0 - gone * 0.5), 1.0)
		var column := size.x - WIDTH - x if is_flipped else float(x)
		var piece := Rect2(
			part.position + Vector2(column * pixel, 0), Vector2(WIDTH * pixel, part.size.y)
		)
		canvas.draw_set_transform(((head + tail) / 2.0).round(), turn)
		canvas.draw_texture_rect_region(
			sheet, Rect2(-width / 2.0, -length / 2.0, width, length), piece
		)
	canvas.draw_set_transform(Vector2.ZERO)
