class_name BeachStage
extends StageView
## Stage of the beach, with water between the sands where the fighters can fall. It gets dark in
## the storm of the turtle.

## Not loaded before, because the data already has this scene.
const DATA_PATH := "res://data/stages/beach.tres"
const SPLASH_TIME := 0.36
const DARK_TIME := 0.7
const DARKNESS := 0.62
## Part of the light that comes back in each rain, and the steps that it lasts.
const LIGHTNING := 0.75
const LIGHTNING_STEPS := 8.0

var _was_in_water: Array[bool] = [false, false]
var _splash_times: Array[float] = [SPLASH_TIME, SPLASH_TIME]
var _darkness := 0.0

@onready var _splashes: Array[Sprite2D] = [%Splash1, %Splash2]
@onready var _water: ColorRect = %Water
@onready var _dark: ColorRect = %Dark


func _ready() -> void:
	super()
	_place_water()
	Settings.graphics_changed.connect(_show_style)
	_show_style()


func show_state(state: FightState, beat: float) -> void:
	super(state, beat)
	var delta := get_process_delta_time()
	for i in _splashes.size():
		_show_splash(i, state.fighters[i], delta)
	var target := DARKNESS if state.storm_beats else 0.0
	_darkness = move_toward(_darkness, target, delta * DARKNESS / DARK_TIME)
	var light := 0.0
	if state.rain_steps:
		light = maxf(1.0 - state.rain_steps / LIGHTNING_STEPS, 0.0) * LIGHTNING
	_dark.visible = _darkness > 0.0
	_dark.color.a = _darkness * (1.0 - light * Settings.get_flash_strength())


## It is only seen when somebody goes in or out through the surface.
func _show_splash(i: int, fighter: FighterState, delta: float) -> void:
	if fighter.is_in_water != _was_in_water[i]:
		_was_in_water[i] = fighter.is_in_water
		_splash_times[i] = 0.0
		var x := float(fighter.x) / FightSimulation.UNITS_PER_PIXEL / PIXEL_SIZE
		_splashes[i].position.x = x
	_splashes[i].visible = _splash_times[i] < SPLASH_TIME
	if _splashes[i].visible:
		_splashes[i].frame = floori(_splash_times[i] / SPLASH_TIME * _splashes[i].hframes)
	_splash_times[i] += delta


## The water ends where the floor of the fight comes out of it.
func _place_water() -> void:
	var stage: StageData = load(DATA_PATH)
	var points: PackedVector2Array = []
	for point in stage.bed:
		points.append(Vector2(point) / PIXEL_SIZE - _water.position)
	var material := _water.material as ShaderMaterial
	material.set_shader_parameter("bed", points)
	material.set_shader_parameter("size", _water.size)


func _show_style() -> void:
	var kind := ArtStyle.get_shown(art_style)
	for splash in _splashes:
		ArtStyle.dress(splash, kind)
	var is_pixel_art := 1.0 if kind == ArtStyle.Kind.PIXEL else 0.0
	(_water.material as ShaderMaterial).set_shader_parameter("is_pixel_art", is_pixel_art)
