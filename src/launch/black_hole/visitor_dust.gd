class_name VisitorDust
extends Node2D
## Dust that goes around the small hole and falls into it. It shows how far it pulls.

const COUNT := 44
const START := 165.0
const TIME := 1.7
const DARK := Color("140f2e")
const COLORS: Array[Color] = [Color("fffdf6"), Color("63f0d0"), Color("ff9ccc")]

var _lens: BlackHoleLens


func show_state(lens: BlackHoleLens) -> void:
	_lens = lens
	visible = lens.visitor_size > 0.0
	queue_redraw()


func _draw() -> void:
	if not _lens or _lens.visitor_size <= 0.0:
		return
	var amount := minf(_lens.visitor_size / BlackHoleView.VISITOR_SIZE, 1.0)
	for i in int(COUNT * amount):
		var age := _lens.time / TIME * (0.7 + 0.6 * Threads.get_noise(i, 21))
		age += Threads.get_noise(i, 22)
		var part := fposmod(age, 1.0)
		var angle := Threads.get_noise(i + floori(age) * 17, 23) * TAU
		var trail := PackedVector2Array()
		# The trail is where it was a moment ago.
		for k in 3 + int(part * 7.0):
			trail.append(_get_place(angle, maxf(part - k * 0.014, 0.0)))
		draw_polyline(trail, DARK, 4.0)
		draw_polyline(trail, COLORS[i % COLORS.size()], 2.0)


func _get_place(angle: float, part: float) -> Vector2:
	var radius := lerpf(START, _lens.visitor_size + 3.0, pow(part, 1.4))
	return (_lens.visitor + Vector2.from_angle(angle + 2.6 * part * part) * radius).floor()
