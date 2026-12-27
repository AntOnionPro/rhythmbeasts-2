class_name StageView
extends Node2D
## Art of a stage. Its units are pixels of the art. Each one shows its own dangers.

## Size of a pixel of the art in the simulation.
const PIXEL_SIZE := 3.75

## Pixels of the art that repeat, as in a mirror, past each side and under the ground. They
## are seen in a window with another shape, when it shakes and when the camera moves away.
const LEFT_MARGIN := 50
const RIGHT_MARGIN := 280
const BOTTOM_MARGIN := 100

## How much the pixels that move, like the lava, light up with the beat.
@export var beat_glow := 0.16

@onready var _lights: BeatLights = %Lights
@onready var _base: Sprite2D = %Base


func _ready() -> void:
	var size := _base.texture.get_size()
	_base.region_enabled = true
	_base.region_rect = Rect2(
		-LEFT_MARGIN, 0, LEFT_MARGIN + size.x + RIGHT_MARGIN, size.y + BOTTOM_MARGIN
	)
	_base.offset.x = -LEFT_MARGIN


func show_state(_state: FightState, beat: float) -> void:
	_lights.show_beat(beat)
	var glow := beat_glow * (1.0 - fposmod(beat, 1.0))
	(_base.material as ShaderMaterial).set_shader_parameter("glow", glow)
