class_name HitRing
extends RefCounted
## The key that has to be pressed, with a ring that closes around it when it is the moment. The
## fights of the story share it.

## Beats that it takes to close.
const APPROACH := 2.0
const BADGE := 10.0
const START := 42.0
const COLORS: Array[Color] = [Color("6ee7ff"), Color("ffd25a"), Color("ff86bd"), Color("b99bff")]
const DARK := Color("120c1c")
const PAPER := Color("fff4dc")


## [param left] is how many beats are left.
static func draw(canvas: CanvasItem, middle: Vector2, key: HarvestChart.Kick, left: float) -> void:
	if left > APPROACH:
		return
	var color := COLORS[key]
	var radius := lerpf(BADGE, START, maxf(left, 0.0) / APPROACH) + 1.5
	var shown := minf((APPROACH - left) * 3.0, 1.0)
	canvas.draw_circle(middle, BADGE + 1.0, Color(DARK, shown))
	canvas.draw_circle(middle, BADGE - 1.0, Color(color, shown))
	canvas.draw_circle(middle, BADGE - 2.0, Color(DARK, shown))
	canvas.draw_arc(middle, radius, 0, TAU, 48, Color(DARK, 0.7 * shown), 4.0)
	canvas.draw_arc(middle, radius, 0, TAU, 48, Color(color, shown), 2.0)
	var letter := Controls.get_text(HarvestChart.ACTIONS[key])
	MenuText.draw(canvas, letter, middle + Vector2(0.5, 1), 1.0, Color(PAPER, shown))


## Lines that jump out of a hit.
static func draw_burst(canvas: CanvasItem, middle: Vector2, age: float) -> void:
	if age >= 0.45:
		return
	var size := 9.0 + age * 60.0
	for i in 8:
		var way := Vector2.from_angle(TAU * i / 8.0 + 0.2)
		canvas.draw_line(middle + way * (size - 4.0 - age * 24.0), middle + way * size, PAPER, 2.0)
