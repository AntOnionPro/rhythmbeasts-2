class_name LavaBurst
extends Node2D
## Eruption of the combo of the song: lava comes out under the rival and from the volcano of
## the background. Its units are pixels of the art.

const COLORS: Array[Color] = [
	Color("fff3b0"), Color("ffd25a"), Color("fda23a"), Color("f57a2a"), Color("e2502a")
]
## Mouths of the volcanoes, and how high their lava goes.
const VOLCANOES: Array[Vector2] = [Vector2(399, 201), Vector2(359, 304)]
const POWERS: Array[float] = [88.0, 80.0]
const VOLCANO_TIME := 2.6
const DROPS := 130
## How far the drops open to the sides in a second.
const SPREAD := 74.0
const DROP_LIFE := 1.3
const DROP_GRAVITY := 85.0

var _volcano_time := VOLCANO_TIME
var _was_active := false

@onready var _explosion: Sprite2D = $Explosion


## Returns how strong the eruption is, from 0 to 1, to light up the rest of the lava.
func show_state(state: FightState) -> float:
	var is_active := state.burst_steps > 0
	if is_active and not _was_active:
		_volcano_time = 0.0
	_was_active = is_active
	_explosion.visible = is_active
	if is_active:
		_show_explosion(state)
	if _volcano_time < VOLCANO_TIME:
		_volcano_time += get_process_delta_time()
		queue_redraw()
	return clampf(1.0 - _volcano_time / VOLCANO_TIME, 0.0, 1.0)


## The drawing goes from the first drop to the last piece of the cloud.
func _show_explosion(state: FightState) -> void:
	var scale_to_art := FightSimulation.UNITS_PER_PIXEL * StageView.PIXEL_SIZE
	_explosion.position = (Vector2(state.burst_x, state.burst_y) / scale_to_art).round()
	var part := float(state.burst_steps - 1) / PatternTracker.BURST_STEPS
	_explosion.frame = floori(part * _explosion.hframes * _explosion.vframes)


func _draw() -> void:
	if _volcano_time >= VOLCANO_TIME:
		return
	for i in VOLCANOES.size():
		_draw_volcano(VOLCANOES[i], POWERS[i])


## Each drop goes up and falls, and gets darker as it gets cold.
func _draw_volcano(mouth: Vector2, power: float) -> void:
	for i in DROPS:
		var born := (VOLCANO_TIME - DROP_LIFE) * pow(float(i) / DROPS, 1.6)
		var age := _volcano_time - born
		if age < 0.0 or age > DROP_LIFE:
			continue
		var side := fposmod(i * 0.618, 1.0) - 0.5
		# The ones of the middle go higher: together they have the shape of a cloud.
		var middle := 1.0 - 1.6 * side * side
		var speed := power * middle * (0.5 + 0.5 * sqrt(fposmod(i * 0.377, 1.0)))
		var at := mouth + Vector2(side * SPREAD * age, DROP_GRAVITY * age * age / 2.0 - speed * age)
		if at.y > mouth.y + 14.0:
			continue
		var color := COLORS[mini(floori(age / DROP_LIFE * COLORS.size()), COLORS.size() - 1)]
		var size := Vector2.ONE * (3.0 if age < DROP_LIFE * 0.6 else 2.0)
		draw_rect(Rect2(at.round(), size), color)
