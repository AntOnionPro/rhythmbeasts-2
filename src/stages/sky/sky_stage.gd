class_name SkyStage
extends StageView
## Stage of the sky and the mountains, with a fire that lifts and a bell that pushes.

const FLAMES := 4
## Frames of the art per beat.
const FLAME_SPEED := 6.0
const RESTING_TINT := Color(0.62, 0.62, 0.72)

@onready var _flame: Sprite2D = %Flame
@onready var _bell: Sprite2D = %Bell
@onready var _wave: DrumWave = %Wave
@onready var _bell_hint: DrumHint = %BellHint
@onready var _arrows: HintArrows = %Arrows


func show_state(state: FightState, beat: float) -> void:
	super(state, beat)
	var left := state.spring_steps[0] if state.spring_steps else 0
	_flame.frame = posmod(floori(beat * FLAME_SPEED), FLAMES)
	if left:
		var step := FightSimulation.SPRING_STEPS - left
		_flame.frame = FLAMES + step * FLAMES / FightSimulation.SPRING_STEPS

	var is_ready := not state.drum_beats
	_bell.self_modulate = Color.WHITE if is_ready or state.wave_steps else RESTING_TINT
	_bell.frame = 0
	if state.wave_steps:
		_bell.frame = 1 + state.wave_steps / 5 % 2
	elif is_ready and fposmod(beat, 1.0) < 0.2:
		_bell.frame = 1 + posmod(floori(beat), 2)
	_wave.show_state(state)
	_bell_hint.show_state(is_ready and not state.wave_steps, beat)
	_arrows.show_beat(beat)
