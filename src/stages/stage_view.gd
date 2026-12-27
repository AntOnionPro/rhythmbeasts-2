class_name StageView
extends Node2D
## Art of a stage. Its units are pixels of the art. Each one shows its own dangers.

## Size of a pixel of the art in the simulation.
const PIXEL_SIZE := 3.75

const BEAT_GLOW := 0.16

@onready var _lights: BeatLights = %Lights
@onready var _base: Sprite2D = %Base


func show_state(_state: FightState, beat: float) -> void:
	_lights.show_beat(beat)
	var glow := BEAT_GLOW * (1.0 - fposmod(beat, 1.0))
	(_base.material as ShaderMaterial).set_shader_parameter("glow", glow)
