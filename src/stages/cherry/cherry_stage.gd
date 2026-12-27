class_name CherryStage
extends StageView
## Stage of the cherry trees and the bamboo.

enum Spring { STILL, PRESSED, STRETCHED }
enum Membrane { STILL, HIT, BOUNCING }

## Steps in which the bamboo is pressed before it stretches, and then it is still again.
const PRESSED_STEPS := 5
const STRETCHED_STEPS := 16
const HIT_STEPS := 6
## Part of the beat in which the drum bounces if it can be played.
const BOUNCE := 0.2
const RESTING_TINT := Color(0.55, 0.55, 0.66)

@onready var _springs: Array[Sprite2D] = [%LeftSpring, %RightSpring]
@onready var _drum: Sprite2D = %Drum
@onready var _wave: DrumWave = %Wave
@onready var _drum_hint: DrumHint = %DrumHint
@onready var _arrows: HintArrows = %Arrows


func show_state(state: FightState, beat: float) -> void:
	super(state, beat)
	for i in _springs.size():
		var left := state.spring_steps[i] if i < state.spring_steps.size() else 0
		_springs[i].frame = _get_spring_frame(left)

	var is_ready := not state.drum_beats
	_drum.self_modulate = Color.WHITE if is_ready or state.wave_steps else RESTING_TINT
	_drum.frame = Membrane.STILL
	if state.wave_steps:
		_drum.frame = Membrane.HIT if state.wave_steps <= HIT_STEPS else Membrane.BOUNCING
	elif is_ready and fposmod(beat, 1.0) < BOUNCE:
		_drum.frame = Membrane.BOUNCING
	_wave.show_state(state)
	_arrows.show_beat(beat)
	_drum_hint.show_state(is_ready and not state.wave_steps, beat)


func _get_spring_frame(steps_left: int) -> Spring:
	if not steps_left:
		return Spring.STILL
	var step := FightSimulation.SPRING_STEPS - steps_left
	if step < PRESSED_STEPS:
		return Spring.PRESSED
	return Spring.STRETCHED if step < STRETCHED_STEPS else Spring.STILL
