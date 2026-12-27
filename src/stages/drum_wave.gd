class_name DrumWave
extends Node2D
## Ring that grows from the drum. Its units are pixels of the art.

const COLORS: Array[Color] = [Color("fff6d8"), Color("ffd25a"), Color("e0407c")]
const RING_GAP := 5.0
const DASHES := 12

var _radius := 0.0
var _strength := 0.0


func show_state(state: FightState) -> void:
	var radius := float(state.wave_steps * Drum.WAVE_SPEED) / FightSimulation.UNITS_PER_PIXEL
	_show_wave(radius / StageView.PIXEL_SIZE, 1.0 - float(state.wave_steps) / Drum.WAVE_STEPS)


## [param radius] is 0 if there is no wave, and [param strength] goes from 1 to 0.
func _show_wave(radius: float, strength: float) -> void:
	if radius == _radius:
		return
	_radius = radius
	_strength = strength
	queue_redraw()


func _draw() -> void:
	for ring in COLORS.size():
		var radius := _radius - ring * RING_GAP
		if radius <= 0.0:
			return
		var color := COLORS[ring]
		color.a = snappedf(minf(_strength * 2.0, 1.0), 0.25)
		var count := ceili(radius * TAU / 2.0)
		for i in count:
			var turn := float(i) / count
			# The rings of behind are broken.
			if ring and fposmod(turn * DASHES + ring * 0.5, 1.0) > 0.6:
				continue
			var at := Vector2.from_angle(turn * TAU) * radius
			draw_rect(Rect2(at.floor(), Vector2(3, 3)), color)
