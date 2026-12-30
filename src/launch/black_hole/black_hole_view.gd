class_name BlackHoleView
extends Node2D
## The stage of the black hole. It is drawn in its own small screen and seen through a lens that
## bends it.

const STONES := preload("res://assets/stages/blackhole/stones.png")
const RINGS := preload("res://assets/stages/blackhole/rings.png")
## Pixels of the screen in one of the art.
const PIXEL := 3.0
const MIN_STONE := 4.0
const WAVE_START := 150.0
const WAVE_SPEED := 330.0
const WAVE_END := 700.0
const QUIET_RIPPLE := 0.25
## Seconds in which the letters go out again.
const LIGHT_FADE := 1.4
const HOLE_SIZE := 226.0
const VISITOR_SIZE := 27.0
const FOCUS_ZOOM := 1.55
## The view does not go out of the art when it gets closer.
const FOCUS_AREA := Rect2(215, 125, 210, 118)

var lens := BlackHoleLens.new()
## How close it looks at [member focus], from 0 to 1.
var focus_amount := 0.0
var focus := BlackHoleLens.ART / 2.0
## In pixels of the art.
var shake := Vector2.ZERO

## Shows the stage in its style and in the ones of the fighters.
var canvas: StyleCanvas
var home := ArtStyle.Kind.PIXEL

var _materials: Array[ShaderMaterial] = []
var _stones: Array[Sprite2D] = []
var _homes: Array[Vector2] = []
var _flash := 0.0
var _light := 0.0

@onready var _screen: Sprite2D = %Screen
@onready var _lens_sprite: Sprite2D = %Lens
@onready var _brushes: Sprite2D = %Brushes
@onready var _art: SubViewport = %Art
@onready var _floors: OrbitFloors = %Floors
@onready var _dust: VisitorDust = %Dust
@onready var _base: BaseLetters = %Base
@onready var _embers: Array[BlackHoleEmbers] = [%BackEmbers, %FrontEmbers]


func _ready() -> void:
	_lens_sprite.texture = _art.get_texture()
	var bent := (%Bent as SubViewport).get_texture()
	_brushes.texture = bent
	_screen.texture = bent
	var painted := _screen.material as ShaderMaterial
	painted.set_shader_parameter("strokes", (%Smooth as SubViewport).get_texture())
	canvas = StyleCanvas.new(Vector2i(BlackHoleLens.ART), home)
	add_child(canvas)
	_screen.scale = Vector2.ONE * PIXEL
	_materials.append(_lens_sprite.material)
	_materials[0].set_shader_parameter("front_art", (%Front as SubViewport).get_texture())
	_materials[0].set_shader_parameter("word_art", (%Word as SubViewport).get_texture())
	var layers := _art.get_children()
	layers.append(_base)
	for layer: CanvasItem in layers:
		if layer.material:
			_materials.append(layer.material)
			(layer.material as ShaderMaterial).set_shader_parameter("rings", RINGS)
	_cut_stones()


## A wave of gravity goes out of the hole.
func send_wave() -> void:
	lens.wave = WAVE_START
	_flash = 1.0


## [param side] is where it comes from, or 0 if there is none.
func move_visitor(clock: int, side: int) -> void:
	var strength := LaunchStage.get_visit_strength(clock, side) / float(LaunchStage.FULL_VISIT)
	if strength <= 0.0:
		lens.visitor_size = 0.0
		return
	var place := Vector2(LaunchStage.get_visit_place(clock, side)) / LaunchStage.ART
	place += Vector2(sin(lens.time * 2.3), cos(lens.time * 1.7)) * 2.0
	# It trembles while it comes out.
	var size := smoothstep(0.0, 1.0, strength)
	size *= 1.0 + 0.18 * sin(lens.time * 26.0) * (1.0 - size)
	lens.visitor = place
	var rim := place.distance_to(BlackHoleLens.HOLE) - HOLE_SIZE
	lens.visitor_bend = BlackHoleLens.VISITOR_BEND * smoothstep(-10.0, 70.0, rim)
	lens.visitor_size = VISITOR_SIZE * size


## The letters light up for a moment.
func light_up() -> void:
	_light = 1.0


func kick(place: Vector2, strength: float) -> void:
	_base.kick(place.x / LaunchStage.ART, strength)


## Returns how much lower than in the rules a floor is seen, in pixels of the art.
func get_drop(id: int, place: Vector2, clock: int) -> float:
	if id == LaunchFighter.NO_FLOOR:
		return 0.0
	var x := place.x / LaunchStage.ART
	if id == LaunchFighter.BASE_FLOOR:
		_base.press(x)
		return _base.get_drop(x)
	var middle := float(LaunchStage.get_place(id, clock).x) / LaunchStage.ART
	return tan(OrbitFloors.get_tilt(id, clock)) * (x - middle)


## Returns where a place of the simulation is seen, in pixels of the screen.
func get_seen(place: Vector2) -> Vector2:
	return lens.get_seen(place / LaunchStage.ART) * PIXEL


## [param beat] is the one of the song, and [param power] how intense it is.
func show_state(clock: int, side: int, beat: float, power: float, delta: float) -> void:
	var pulse := pow(1.0 - fposmod(beat, 1.0), 2.0)
	var warning := _get_warning(clock)
	lens.time += delta
	lens.power = power
	lens.side = side
	lens.pull = LaunchStage.get_pull(clock) / 1000.0 * (0.86 + 0.14 * pulse)
	lens.pull = maxf(lens.pull, warning * 0.1 * (0.5 + 0.5 * sin(lens.time * 22.0)))
	if lens.wave < WAVE_END:
		lens.wave += WAVE_SPEED * delta
	else:
		lens.wave = BlackHoleLens.FAR_WAVE
	_flash = maxf(_flash - delta * 1.6, 0.0)
	_place_camera(pulse)
	var flare := maxf(warning * (0.6 + 0.4 * pulse), _flash * 0.6)
	_show_materials(pulse, flare * Settings.get_flash_strength())
	_show_styles()
	_move_stones()
	_light = maxf(_light - delta * LIGHT_FADE, 0.0)
	# It fails before going out, like the title of the menu.
	var light := minf(_light * 1.3, 1.0) * (0.6 if fposmod(_light * 9.0, 1.0) < 0.3 else 1.0)
	light *= Settings.get_flash_strength()
	_base.show_state(lens, beat, light, delta)
	_floors.show_state(clock, side, beat, light)
	_dust.show_state(lens)
	for embers in _embers:
		embers.show_state(lens.time, lens.pull, side)


func _show_styles() -> void:
	var material := _screen.material as ShaderMaterial
	var has_trail := canvas.trail and not canvas.trail.is_empty()
	material.set_shader_parameter("home", ArtStyle.get_shown(home))
	material.set_shader_parameter("has_trail", has_trail)
	if canvas.trail:
		material.set_shader_parameter("trail", canvas.trail.get_texture())


## From 0 to 1 while the hole warns.
func _get_warning(clock: int) -> float:
	if not LaunchStage.is_warning(clock):
		return 0.0
	var time := float(clock % LaunchStage.ERA - LaunchStage.WARNING)
	return smoothstep(0.0, LaunchStage.PULL - LaunchStage.WARNING, time)


func _place_camera(pulse: float) -> void:
	var time := lens.time
	var calm := 1.0 if Settings.has_shake else QUIET_RIPPLE
	lens.ripple = calm
	lens.tilt = sin(time * 0.55) * lerpf(0.006, 0.014, lens.power) * calm
	lens.tilt -= lens.side * lens.pull * 0.03 * calm
	lens.zoom = 1.05 + (0.012 * sin(time * 0.8) + 0.012 * pulse * lens.power) * calm
	lens.shift = Vector2(sin(time * 0.43) * 4.0, sin(time * 0.61) * 2.5) * calm + shake
	if focus_amount > 0.0:
		var amount := smoothstep(0.0, 1.0, focus_amount)
		var middle := focus.clamp(FOCUS_AREA.position, FOCUS_AREA.end)
		lens.zoom = lerpf(lens.zoom, FOCUS_ZOOM, amount)
		lens.shift = lens.shift.lerp(middle - BlackHoleLens.ART / 2.0, amount)


func _show_materials(pulse: float, flare: float) -> void:
	var values: Dictionary[StringName, float] = {
		&"time": lens.time,
		&"wave": lens.wave,
		&"power": lens.power,
		&"pull": lens.pull,
		&"side": lens.side,
		&"beat": pulse,
		&"flare": flare,
		&"heat": lerpf(0.35 + 0.2 * sin(lens.time * 1.6), pulse, lens.power),
	}
	for one in _materials:
		for value in values:
			one.set_shader_parameter(value, values[value])
	lens.apply(_materials[0])


## Each stone of the drawing floats on its own.
func _cut_stones() -> void:
	var bits := BitMap.new()
	bits.create_from_image_alpha(STONES.get_image())
	for shape in bits.opaque_to_polygons(Rect2i(Vector2i.ZERO, bits.get_size()), 0.5):
		var box := Rect2(shape[0], Vector2.ZERO)
		for point in shape:
			box = box.expand(point)
		if box.size.x < MIN_STONE:
			continue
		var stone := Sprite2D.new()
		stone.texture = STONES
		stone.region_enabled = true
		stone.region_rect = box
		stone.centered = false
		%Stones.add_child(stone)
		_stones.append(stone)
		_homes.append(box.position)


func _move_stones() -> void:
	for i in _stones.size():
		var way := (BlackHoleLens.HOLE - _homes[i]).normalized()
		var tug := 3.0 + 3.0 * sin(lens.time * 0.7 + i * 2.1)
		var ring := (_homes[i].distance_to(BlackHoleLens.HOLE) - lens.wave) / 40.0
		tug -= 8.0 * exp(-ring * ring)
		var drag := lens.side * lens.pull * 46.0 * (0.5 + 0.5 * Threads.get_noise(i, 5))
		var float_x := sin(lens.time * 0.5 + i) * 3.0
		_stones[i].position = (_homes[i] + way * tug + Vector2(drag + float_x, 0)).round()
