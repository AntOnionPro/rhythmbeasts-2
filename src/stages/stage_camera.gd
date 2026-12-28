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


## Moves a world that was already placed away from the screen, or closer to it. Its top stays
## still, because there is nothing over the stages.
static func move_away(world: Node2D, zoom: float) -> void:
	var pivot := Vector2(PIVOT.x, 0.0)
	world.scale *= zoom
	world.position = pivot + (world.position - pivot) * zoom


## Moves a world that was already placed closer, with [param focus] in the place [param at] of
## the screen, without showing what is out of [param area]. [param amount] goes from 0, where it
## was, to 1.
static func move_closer(
	world: Node2D, focus: Vector2, at: Vector2, zoom: float, amount: float, area: Rect2
) -> void:
	var view := world.get_viewport_rect().size
	var scale := WORLD_SCALE * zoom
	var place := at - focus * scale
	place = place.max(view - area.end * scale).min(-area.position * scale)
	world.position = world.position.lerp(place, amount)
	world.scale = world.scale.lerp(Vector2.ONE * scale, amount)
