class_name PigEffects
extends FighterEffects
## Fire that the pig throws, its impact and the flames of its combo of the song.

const FLY_STEPS := 4
## Size of the fire with the shortest charge and with the longest one.
const SMALL := 0.6
const BIG := 1.15
## Longest charge, in steps, for that size.
const FULL_CHARGE := 80.0
const FLAME_SIZE := Vector2(96, 64)
## Frames of the flames: they start, burn in a cycle and end.
const START_FRAMES := 3
const BURN_FRAMES := 8
const END_FRAMES := 3
const FRAME_STEPS := 4
## Sparks that announce a floor, in pixels of the art between them, and how high they go.
const SPARK_GAP := 7.0
const SPARK_HEIGHT := 26.0
const SPARK_COLORS: Array[Color] = [Color("fde272"), Color("fbb040"), Color("cf452f")]

@export var flames: Texture2D

var _state: FightState
var _index := 0

@onready var _ball: Sprite2D = $Ball
@onready var _impact: Sprite2D = $Impact


func show_state(previous: FightState, current: FightState, index: int, weight: float) -> void:
	_state = current
	_index = index
	var before := previous.fighters[index]
	var fighter := current.fighters[index]
	var power := lerpf(SMALL, BIG, clampf(fighter.ball_power / FULL_CHARGE, 0.0, 1.0))
	var at := Vector2(fighter.ball_x, fighter.ball_y)
	_ball.visible = fighter.ball_speed != 0
	if _ball.visible:
		if before.ball_speed:
			at = Vector2(before.ball_x, before.ball_y).lerp(at, weight)
		_ball.position = at / FightSimulation.UNITS_PER_PIXEL
		var size := StageView.PIXEL_SIZE * power
		_ball.scale = Vector2(size * signf(fighter.ball_speed), size)
		@warning_ignore("integer_division")
		_ball.frame = current.step / FLY_STEPS % (_ball.hframes * _ball.vframes)
	_impact.visible = fighter.ball_burst_steps > 0
	if _impact.visible:
		_impact.position = at / FightSimulation.UNITS_PER_PIXEL
		_impact.scale = Vector2.ONE * StageView.PIXEL_SIZE * power
		var part := float(fighter.ball_burst_steps - 1) / FireballMove.BURST_STEPS
		_impact.frame = floori(part * _impact.hframes)
	queue_redraw()


func _draw() -> void:
	if not _state or not _state.flame_steps or _state.flame_owner != _index:
		return
	var floors := stage.get_floors()
	for i in _state.flame_floors.size():
		var area := floors[_state.flame_floors[i]]
		var step := FloorFlames.get_step(_state, i)
		match FloorFlames.get_phase(_state, i):
			FloorFlames.Phase.WARNING:
				_draw_sparks(area, step)
			FloorFlames.Phase.BURNING:
				_draw_flames(area, step - FloorFlames.WARNING_STEPS - 1)


func _draw_flames(area: Rect2i, step: int) -> void:
	var frame := _get_flame_frame(step)
	var size := FLAME_SIZE * StageView.PIXEL_SIZE
	var x := 0.0
	while x < area.size.x:
		var width := minf(size.x, area.size.x - x)
		var source := Rect2(0, frame * FLAME_SIZE.y, width / StageView.PIXEL_SIZE, FLAME_SIZE.y)
		var at := Vector2(area.position.x + x, area.position.y - size.y + StageView.PIXEL_SIZE)
		draw_texture_rect_region(flames, Rect2(at, Vector2(width, size.y)), source)
		x += size.x


func _get_flame_frame(step: int) -> int:
	@warning_ignore("integer_division")
	var frame := step / FRAME_STEPS
	@warning_ignore("integer_division")
	var left := (FloorFlames.BURNING_STEPS - 1 - step) / FRAME_STEPS
	if frame < START_FRAMES:
		return frame
	if left < END_FRAMES:
		return START_FRAMES + BURN_FRAMES + END_FRAMES - 1 - left
	return START_FRAMES + (frame - START_FRAMES) % BURN_FRAMES


## They go up faster and faster, and there are more of them, until the floor burns.
func _draw_sparks(area: Rect2i, step: int) -> void:
	var pixel := StageView.PIXEL_SIZE
	var part := float(step) / FloorFlames.WARNING_STEPS
	draw_rect(
		Rect2(area.position.x, area.position.y - pixel, area.size.x, pixel * 2.0),
		Color(SPARK_COLORS[1], 0.35 + 0.55 * part * absf(sin(step * 0.55)))
	)
	for i in floori(area.size.x / pixel / SPARK_GAP):
		var luck := fposmod(i * 0.618, 1.0)
		if luck > 0.3 + part:
			continue
		var life := fposmod(luck * 7.3 + step / 16.0, 1.0)
		var at := Vector2((i + luck) * SPARK_GAP, -life * SPARK_HEIGHT * (0.5 + part)).round()
		var color := SPARK_COLORS[mini(floori(life * SPARK_COLORS.size()), 2)]
		draw_rect(
			Rect2(
				Vector2(area.position) + at * pixel, Vector2.ONE * pixel * (2 if life < 0.4 else 1)
			),
			color
		)
