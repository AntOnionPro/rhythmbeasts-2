class_name LavaStage
extends StageView
## Stage of the volcanoes and the lava.

## How much more the lava lights up during the eruption.
const BURST_GLOW := 0.45

@onready var _burst: LavaBurst = %Burst
@onready var _spill: LavaSpill = %Spill
@onready var _falls: Array[LavaFall] = [%CaveFall, %HighFall]


func show_state(state: FightState, beat: float) -> void:
	super(state, beat)
	var strength := _burst.show_state(state)
	if strength > 0.0:
		var glow := beat_glow + BURST_GLOW * strength
		(_base.material as ShaderMaterial).set_shader_parameter("glow", glow)
	_spill.show_phase(LavaFalls.get_phase(state, 0))
	for i in _falls.size():
		var phase := LavaFalls.get_phase(state, i)
		var drop := 1.0
		if phase == LavaFalls.Phase.FALLING and not LavaFalls.is_burning(state, i):
			drop = float(state.beat_steps) / LavaFalls.DROP_STEPS
		_falls[i].show_phase(phase, drop, beat)
