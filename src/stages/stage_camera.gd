class_name StageCamera
extends RefCounted
## Where the world of a fight is on the screen. The selection screen uses the same place, so
## that the fight starts without any jump.

const WORLD_SCALE := 0.8
## Each pixel of the art takes four of the screen instead of three.
const CLOSE_ZOOM := 4.0 / 3.0
## Middle of the main floor, that stays still with any zoom.
const PIVOT := Vector2(960, 996)


static func place(world: Node2D, zoom: float, offset := Vector2.ZERO) -> void:
	world.scale = Vector2.ONE * WORLD_SCALE * zoom
	world.position = PIVOT * (1.0 - zoom) + offset
