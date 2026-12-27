class_name LavaStage
extends StageView
## Stage of the volcanoes and the lava.

@onready var _spill: LavaSpill = %Spill
@onready var _falls: Array[LavaFall] = [%CaveFall, %HighFall]


func show_state(state: FightState, beat: float) -> void:
	super(state, beat)
	_spill.show_phase(LavaFalls.get_phase(state, 0))
	for i in _falls.size():
		var phase := LavaFalls.get_phase(state, i)
		var drop := 1.0
		if phase == LavaFalls.Phase.FALLING and not LavaFalls.is_burning(state, i):
			drop = float(state.beat_steps) / LavaFalls.DROP_STEPS
		_falls[i].show_phase(phase, drop, beat)
