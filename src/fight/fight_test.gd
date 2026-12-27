extends Node2D
## Test scene of the fight, against a CPU or in training.

const MENU_SCENE := "res://src/ui/main_menu.tscn"
const SELECT_SCENE := "res://src/ui/select/select_screen.tscn"
## Normal difficulty.
const WINDOW_MS := 80
const CALIBRATION_STEP_MS := 5
const INTRO_BEATS := 4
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
## Seconds and pixels that the stage shakes with a KO.
const SHAKE_TIME := 0.45
const SHAKE_DISTANCE := 26.0
const BLOCK_FLASH := Color("8fd8ff")
const GUARD_BREAK_FLASH := Color("ff5a5a")
## Part of the shake of a KO.
const DRUM_SHAKE := 0.5
const HAY_FLASH := Color("ffd866")
## A fighter over this height is behind the meter, that lets see through.
const METER_AREA := Rect2(640, 0, 1120, 440)
const METER_ALPHA := 0.3
const BURN_FLASH := Color("ff8a2a")

@export var song: SongData
## Used if nothing was chosen before opening the scene.
@export var stage: StageData
@export var character: CharacterData

## Both fighters have the same ones until there are more characters.
var attacks: Array[AttackData] = []

var _simulation: FightSimulation
var _rules: MatchRules
var _state: FightState
var _previous: FightState
var _stage_view: StageView
var _shake := 0.0
## Only when coming from the selection, until the first round starts.
var _entrance: MatchEntrance

@onready var _music: Conductor = %Music
@onready var _player: PlayerController = %Player
@onready var _cpu: CpuController = %Cpu
@onready var _trainer: TrainingController = %Trainer
@onready var _world: Node2D = %World
@onready var _views: Array[FighterView] = [%PlayerView, %RivalView]
@onready var _huds: Array[FighterHud] = [%PlayerHud, %RivalHud]
@onready var _bursts: Array[KnockoutBurst] = [%PlayerBurst, %RivalBurst]
@onready var _hud: Control = %Hud
@onready var _bars: CinemaBars = %Bars
@onready var _match_hud: MatchHud = %MatchHud
@onready var _meter: TimingMeter = %TimingMeter
@onready var _hit_label: Label = %HitLabel
@onready var _calibration_label: Label = %CalibrationLabel
@onready var _rival_label: Label = %RivalLabel


func _ready() -> void:
	_prepare_match()
	_music.set_song(song)
	var beat_length := BeatClock.seconds_per_beat(song.bpm)
	var judge := BeatJudge.new(roundi(song.bpm), roundi(song.first_beat * 1000.0), WINDOW_MS)
	_rules = MatchRules.new(
		roundi(INTRO_BEATS * beat_length * FightSimulation.STEPS_PER_SECOND), stage
	)
	_simulation = FightSimulation.new(judge, attacks, _rules, stage)
	_cpu.attacks = attacks
	_cpu.stage = stage
	_meter.window_ms = WINDOW_MS
	_meter.range_ms = beat_length * 1000.0 / 2.0
	_match_hud.rematch_requested.connect(_start_match)
	_match_hud.menu_requested.connect(_open_menu)
	_match_hud.selection_requested.connect(_open_selection)
	_update_calibration_label()
	if _entrance:
		_set_state(_rules.create_match())
	else:
		_start_match()
	_show_entrance()
	_shake_world(0.0)
	_show_state()


func _prepare_match() -> void:
	if MatchSetup.stage:
		stage = MatchSetup.stage
	var player := MatchSetup.player if MatchSetup.player else character
	var rival := MatchSetup.rival if MatchSetup.rival else character
	attacks = player.attacks
	_views[0].set_character(player, false)
	_views[1].set_character(rival, player == rival)
	_stage_view = MatchSetup.take_stage_view()
	if _stage_view:
		_entrance = MatchEntrance.new()
	else:
		_stage_view = stage.scene.instantiate()
	_world.add_child(_stage_view)


func _physics_process(_delta: float) -> void:
	if _entrance:
		return
	_previous = _state.copy()
	var rival := _trainer.take_command() if _is_training() else _cpu.take_command(_state)
	var commands: Array[FighterCommand] = [_player.take_command(), rival]
	var beat := floori(_music.get_beat_position())
	for event in _simulation.advance(_state, commands, beat):
		_show_event(event)


func _process(delta: float) -> void:
	if _entrance:
		_advance_entrance(delta)
	_shake_world(delta)
	_meter.beat = _entrance.get_beat(song.bpm) if _entrance else _music.get_beat_position()
	_show_state()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_open_menu()
	elif _entrance:
		return
	elif event.is_action_pressed(&"calibration_down", true):
		_calibrate(-CALIBRATION_STEP_MS)
	elif event.is_action_pressed(&"calibration_up", true):
		_calibrate(CALIBRATION_STEP_MS)
	elif event.is_action_pressed(&"training_rival"):
		_change_rival()
	elif event.is_action_pressed(&"training_reset"):
		_reset()
	elif event.is_action_pressed(&"training_boxes"):
		for view in _views:
			view.shows_boxes = not view.shows_boxes


func _show_state() -> void:
	_match_hud.show_state(_state)
	_stage_view.show_state(_state, _meter.beat)
	var is_covered := _state.fighters.any(
		func(fighter: FighterState) -> bool:
			var feet := Vector2(fighter.x, fighter.y) / FightSimulation.UNITS_PER_PIXEL
			return METER_AREA.has_point(feet)
	)
	_meter.modulate.a = METER_ALPHA if is_covered else 1.0
	var weight := Engine.get_physics_interpolation_fraction()
	for i in _views.size():
		var fighter := _state.fighters[i]
		var attack := attacks[fighter.attack - 1] if fighter.attack else null
		_views[i].beat = _meter.beat
		if _entrance:
			var before := _entrance.get_previous_fighter(fighter)
			_views[i].show_state(before, _entrance.get_fighter(fighter), 1.0, null)
		else:
			_views[i].show_state(_previous.fighters[i], fighter, weight, attack)
		_bursts[i].show_state(fighter, stage)
		_huds[i].show_state(fighter)


## Whole pixels of the art, so that they stay sharp.
func _shake_world(delta: float) -> void:
	_shake = maxf(_shake - delta / SHAKE_TIME, 0.0)
	var reach := _shake * _shake * SHAKE_DISTANCE
	var offset := Vector2(randf_range(-reach, reach), randf_range(-reach, reach))
	StageCamera.place(_world, _entrance.get_zoom() if _entrance else 1.0, offset.snappedf(3.0))


func _advance_entrance(delta: float) -> void:
	_entrance.advance(delta)
	if _entrance.is_finished():
		_entrance = null
		_start_match()
	_show_entrance()


func _show_entrance() -> void:
	var amount := _entrance.get_texts_amount() if _entrance else 1.0
	_hud.modulate.a = amount
	_bars.amount = 1.0 - amount


func _start_match() -> void:
	_set_state(_rules.create_match())
	_play_round_music(song.first_round_beat)


func _start_training(mode: TrainingController.Mode) -> void:
	_trainer.mode = mode
	_set_state(FightSimulation.create_state(stage))


func _set_state(state: FightState) -> void:
	_state = state
	_state.random_seed = randi()
	_previous = state
	for hud in _huds:
		hud.show_damage(0)
	_update_rival_label()


## The intro is played before the beat in which the fight starts.
func _play_round_music(fight_beat: int) -> void:
	_music.play_from_beat(fight_beat - INTRO_BEATS)


func _is_training() -> bool:
	return _state.phase == FightState.Phase.TRAINING


func _reset() -> void:
	if _is_training():
		_start_training(_trainer.mode)
	else:
		_start_match()


## Goes through every training mode and then back to the CPU.
func _change_rival() -> void:
	if not _is_training():
		_start_training(TrainingController.Mode.STILL)
	elif _trainer.mode == TrainingController.Mode.ATTACK:
		_start_match()
	else:
		_start_training((_trainer.mode + 1) as TrainingController.Mode)


func _open_menu() -> void:
	Transition.change_scene(MENU_SCENE, _music)


func _open_selection() -> void:
	Transition.change_scene(SELECT_SCENE, _music)


func _calibrate(change_ms: int) -> void:
	_player.calibration_ms += change_ms
	# The previous hits were measured with another calibration.
	_meter.clear()
	_update_calibration_label()


func _show_event(event: FightEvent) -> void:
	var victim := _views[1 - maxi(event.fighter, 0)]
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
		FightEvent.Type.HAY:
			victim.flash(HAY_FLASH)
		FightEvent.Type.GUARD_BREAK:
			victim.flash(GUARD_BREAK_FLASH)
		FightEvent.Type.BURN:
			_views[event.fighter].flash(BURN_FLASH)
		FightEvent.Type.DRUM:
			_shake = DRUM_SHAKE
		FightEvent.Type.KNOCKOUT:
			_shake = 1.0
			_views[event.fighter].flash(HIT_FLASH)
		FightEvent.Type.ROUND_START:
			_previous = _state
			_play_round_music(song.next_rounds_beat)


func _show_press(event: FightEvent) -> void:
	_meter.add_hit(event.offset_ms, event.timing)
	_hit_label.text = (
		"GOLPE %d   %+d ms   %s" % [event.attack, event.offset_ms, TIMING_TEXTS[event.timing]]
	)
	_hit_label.modulate = TimingMeter.COLORS[event.timing]
	# The art shows it with the trail of the attack.
	if not _views[event.fighter].skin:
		_views[event.fighter].flash(TimingMeter.COLORS[event.timing])
	_update_calibration_label()


func _update_rival_label() -> void:
	var rival := RIVAL_TEXTS[_trainer.mode] if _is_training() else "CPU"
	_rival_label.text = "Rival: %s (F3)     Reiniciar: F4     Cajas: F5" % rival


func _update_calibration_label() -> void:
	_calibration_label.text = (
		"Calibración: %+d ms (F1 / F2)     Promedio de los últimos %d golpes: %+d ms"
		% [_player.calibration_ms, _meter.get_hit_count(), _meter.get_average_ms()]
	)
