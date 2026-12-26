extends Node2D
## Test scene of the fight: two boxes hit each other to the rhythm.

const MENU_SCENE := "res://src/ui/main_menu.tscn"
## Normal difficulty.
const WINDOW_MS := 80
const CALIBRATION_STEP_MS := 5
const TIMING_TEXTS: Dictionary[BeatJudge.Timing, String] = {
	BeatJudge.Timing.EARLY: "TEMPRANO",
	BeatJudge.Timing.ON_TIME: "A TIEMPO",
	BeatJudge.Timing.LATE: "TARDE",
}
const RIVAL_TEXTS: Dictionary[TrainingController.Mode, String] = {
	TrainingController.Mode.STILL: "quieto",
	TrainingController.Mode.BLOCK: "bloquea",
	TrainingController.Mode.ATTACK: "golpea a cada beat",
}
const HIT_FLASH := Color.WHITE
const BLOCK_FLASH := Color("8fd8ff")
const GUARD_BREAK_FLASH := Color("ff5a5a")

@export var attacks: Array[AttackData] = []

var _simulation: FightSimulation
var _state := FightSimulation.create_state()
var _previous := _state

@onready var _music: Conductor = %Music
@onready var _player: PlayerController = %Player
@onready var _rival: TrainingController = %Rival
@onready var _views: Array[FighterView] = [%PlayerView, %RivalView]
@onready var _huds: Array[FighterHud] = [%PlayerHud, %RivalHud]
@onready var _meter: TimingMeter = %TimingMeter
@onready var _hit_label: Label = %HitLabel
@onready var _calibration_label: Label = %CalibrationLabel
@onready var _rival_label: Label = %RivalLabel


func _ready() -> void:
	var first_beat_ms := roundi(_music.first_beat * 1000.0)
	var judge := BeatJudge.new(roundi(_music.bpm), first_beat_ms, WINDOW_MS)
	_simulation = FightSimulation.new(judge, attacks)
	_meter.window_ms = WINDOW_MS
	_meter.range_ms = BeatClock.seconds_per_beat(_music.bpm) * 1000.0 / 2.0
	_update_calibration_label()
	_update_rival_label()
	_show_fighters()


func _physics_process(_delta: float) -> void:
	_previous = _state.copy()
	var commands: Array[FighterCommand] = [_player.take_command(), _rival.take_command()]
	for event in _simulation.advance(_state, commands):
		_show_event(event)


func _process(_delta: float) -> void:
	_meter.beat = _music.get_beat_position()
	_show_fighters()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		get_tree().change_scene_to_file(MENU_SCENE)
	elif event.is_action_pressed(&"calibration_down", true):
		_calibrate(-CALIBRATION_STEP_MS)
	elif event.is_action_pressed(&"calibration_up", true):
		_calibrate(CALIBRATION_STEP_MS)
	elif event.is_action_pressed(&"training_rival"):
		_rival.change_mode()
		_update_rival_label()
	elif event.is_action_pressed(&"training_reset"):
		_reset()


func _show_fighters() -> void:
	var weight := Engine.get_physics_interpolation_fraction()
	for i in _views.size():
		var fighter := _state.fighters[i]
		var attack := attacks[fighter.attack - 1] if fighter.attack else null
		_views[i].show_state(_previous.fighters[i], fighter, weight, attack)
		_huds[i].show_state(fighter)


func _reset() -> void:
	_state = FightSimulation.create_state()
	_previous = _state
	for hud in _huds:
		hud.show_damage(0)


func _calibrate(change_ms: int) -> void:
	_player.calibration_ms += change_ms
	# The previous hits were measured with another calibration.
	_meter.clear()
	_update_calibration_label()


func _show_event(event: FightEvent) -> void:
	var victim := _views[1 - event.fighter]
	match event.type:
		FightEvent.Type.PRESS:
			if event.fighter == 0:
				_show_press(event)
		FightEvent.Type.HIT:
			_huds[event.fighter].show_damage(event.damage)
			victim.flash(HIT_FLASH)
		FightEvent.Type.BLOCK:
			_huds[event.fighter].show_damage(event.damage)
			victim.flash(BLOCK_FLASH)
		FightEvent.Type.GUARD_BREAK:
			victim.flash(GUARD_BREAK_FLASH)


func _show_press(event: FightEvent) -> void:
	_meter.add_hit(event.offset_ms, event.timing)
	_hit_label.text = (
		"GOLPE %d   %+d ms   %s" % [event.attack, event.offset_ms, TIMING_TEXTS[event.timing]]
	)
	_hit_label.modulate = TimingMeter.COLORS[event.timing]
	_views[event.fighter].flash(TimingMeter.COLORS[event.timing])
	_update_calibration_label()


func _update_rival_label() -> void:
	_rival_label.text = "Rival: %s (F3)     Reiniciar: F4" % RIVAL_TEXTS[_rival.mode]


func _update_calibration_label() -> void:
	_calibration_label.text = (
		"Calibración: %+d ms (F1 / F2)     Promedio de los últimos %d golpes: %+d ms"
		% [_player.calibration_ms, _meter.get_hit_count(), _meter.get_average_ms()]
	)
