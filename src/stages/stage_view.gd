class_name StageView
extends Node2D
## Art of a stage. Its units are pixels of the art. Each one shows its own dangers.

## Size of a pixel of the art in the simulation.
const PIXEL_SIZE := 3.75
## Pixels of the art from the top to where the ground repeats.
const HEIGHT := 360

## Pixels of the art that repeat, as in a mirror, past each side and under the ground. They
## are seen in a window with another shape, when it shakes and when the camera moves away.
const LEFT_MARGIN := 50
const RIGHT_MARGIN := 280
const BOTTOM_MARGIN := 100
## What has a greater z index is in front of the fighters.
const FIGHTERS_Z := -2
## The one of all the rest.
const STAGE_Z := -3
const STYLED_STAGE := preload("res://src/styles/styled_stage.gdshader")
const STYLED_OBJECT := preload("res://src/styles/styled_object.gdshader")
const FRONT_SHADE := Color(0.24, 0.24, 0.26)

## How it is drawn where nobody has painted it.
@export var art_style := ArtStyle.Kind.PIXEL
## How much the pixels that move, like the lava, light up with the beat.
@export var beat_glow := 0.16
## What is heard when jumping higher and when hitting the drum, if the stage has them.
@export var spring_sound: SoundData
@export var drum_sound: SoundData
## What is heard when a combo of the song makes it burst.
@export var burst_sound: SoundData

## Shows it in its style and in the ones of the fighters.
var canvas: StyleCanvas

@onready var _lights: BeatLights = %Lights
@onready var _base: Sprite2D = %Base
## What is in front of the fighters, with its own color.
@onready var _front := _find_front()


func _ready() -> void:
	var size := _base.texture.get_size()
	_base.region_enabled = true
	_base.region_rect = Rect2(
		-LEFT_MARGIN, 0, LEFT_MARGIN + size.x + RIGHT_MARGIN, size.y + BOTTOM_MARGIN
	)
	_base.offset.x = -LEFT_MARGIN
	canvas = StyleCanvas.new(size, art_style)
	canvas.add_item(_base, _base.texture, STYLED_STAGE)
	for sprite in _find_objects():
		canvas.add_item(sprite, sprite.texture, STYLED_OBJECT, {"origin": sprite.position})
	add_child(canvas)


func show_state(_state: FightState, beat: float) -> void:
	_lights.show_beat(beat)
	var glow := beat_glow * (1.0 - fposmod(beat, 1.0)) * Settings.get_flash_strength()
	(_base.material as ShaderMaterial).set_shader_parameter("glow", glow)


func get_art_size() -> Vector2:
	return _base.texture.get_size()


## Returns all that can be seen, with its repeated sides, in pixels of the simulation.
func get_drawn_area() -> Rect2:
	var area := _base.region_rect
	return Rect2(area.position * PIXEL_SIZE, area.size * PIXEL_SIZE)


## Darkens what is in front of the fighters. What is behind them has its own shade.
func shade_front(amount: float) -> void:
	for item in _front:
		item.modulate = _front[item].lerp(_front[item] * FRONT_SHADE, amount)


## Everything behind the fighters that is also drawn in other styles. The rest, like the lava
## that falls, is always the same: it can hurt, so it has to be known at first sight.
func _find_objects() -> Array[Sprite2D]:
	var found: Array[Sprite2D] = []
	for child in get_children():
		var sprite := child as Sprite2D
		if not sprite or sprite == _base or sprite.z_index > FIGHTERS_Z:
			continue
		if ArtStyle.has(sprite.texture, ArtStyle.Kind.WATERCOLOR):
			found.append(sprite)
	return found


func _find_front() -> Dictionary[CanvasItem, Color]:
	var found: Dictionary[CanvasItem, Color] = {}
	for child in get_children():
		var item := child as CanvasItem
		if item and item.z_index > FIGHTERS_Z:
			found[item] = item.modulate
	return found
