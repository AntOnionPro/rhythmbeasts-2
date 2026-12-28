class_name PandaEffects
extends FighterEffects
## Fans that the panda throws and the petals of its combo of the song.

const FLY_FRAMES := 8
const FLY_STEPS := 3
## The one on the floor shines from time to time, to be found.
const LANDED_FRAME := 8
const SHINE_STEPS := 16
const GUST_SIZE := Vector2(96, 56)
const GUST_COLUMNS := 4
const GUST_FRAMES := 8
const GUST_STEPS := 4
## From the edge of the frame to the front of the wind, in pixels of the art.
const GUST_FRONT := 90.0

@export var gust: Texture2D

var _state: FightState
var _index := 0
var _weight := 0.0

@onready var _fans: Array[Sprite2D] = [$NearFan, $FarFan]
@onready var _impacts: Array[Sprite2D] = [$NearImpact, $FarImpact]


func show_state(previous: FightState, current: FightState, index: int, weight: float) -> void:
	_state = current
	_index = index
	_weight = weight
	for i in _fans.size():
		_show_fan(i, previous.fighters[index].fans[i], current.fighters[index].fans[i])
	queue_redraw()


## Uses other colors, so that each one knows which fans are theirs.
func set_alternate(is_alternate: bool) -> void:
	for sprite: Sprite2D in _fans:
		(sprite.material as ShaderMaterial).set_shader_parameter("alternate", is_alternate)


func _show_fan(i: int, before: FanState, fan: FanState) -> void:
	var sprite := _fans[i]
	sprite.visible = fan.status != FanState.Status.HELD
	var at := Vector2(fan.x, fan.y)
	if before.status != FanState.Status.HELD:
		at = Vector2(before.x, before.y).lerp(at, _weight)
	sprite.position = at / FightSimulation.UNITS_PER_PIXEL
	if fan.status == FanState.Status.LANDED:
		# Its lowest pixels touch the floor.
		sprite.position.y -= sprite.texture.get_height() / 2.0 * StageView.PIXEL_SIZE
		@warning_ignore("integer_division")
		sprite.frame = LANDED_FRAME + fan.steps / SHINE_STEPS % 2
	else:
		@warning_ignore("integer_division")
		sprite.frame = fan.steps / FLY_STEPS % FLY_FRAMES
	var impact := _impacts[i]
	impact.visible = fan.burst_steps > 0
	if impact.visible:
		impact.position = Vector2(fan.burst_x, fan.burst_y) / FightSimulation.UNITS_PER_PIXEL
		var part := float(fan.burst_steps - 1) / FanMove.BURST_STEPS
		impact.frame = floori(part * impact.hframes)


func _draw() -> void:
	if not _state or _state.dance_owner != _index:
		return
	@warning_ignore("integer_division")
	var frame := _state.step / GUST_STEPS % GUST_FRAMES
	@warning_ignore("integer_division")
	var cell := Vector2(frame % GUST_COLUMNS, frame / GUST_COLUMNS)
	var source := Rect2(cell * GUST_SIZE, GUST_SIZE)
	for wind in _state.gusts:
		# It is drawn between the previous step and this one.
		var x := float(wind.x - roundi(wind.side * PetalDance.SPEED * (1.0 - _weight)))
		var front := Vector2(x, wind.y) / FightSimulation.UNITS_PER_PIXEL
		draw_set_transform(front, 0.0, Vector2(wind.side, 1) * StageView.PIXEL_SIZE)
		draw_texture_rect_region(gust, Rect2(Vector2(-GUST_FRONT, -GUST_SIZE.y), GUST_SIZE), source)
