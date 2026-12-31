extends Node2D
## Test scene of the fight, against a CPU or in training.

const MENU_SCENE := "res://src/ui/main_menu.tscn"
const SELECT_SCENE := "res://src/ui/select/select_screen.tscn"
const CALIBRATION_STEP_MS := 5
const INTRO_BEATS := 4
## The fire is charged by holding both keys, and the claws are pressed in turns.
const MOVES_TEXT := (
	"MOVERSE: {move_left} {move_right}    CORRER: DOBLE TOQUE    SALTAR: {jump}"
	+ "    BAJAR: {move_down}"
)
const ATTACKS_TEXT := "GOLPES: {attack_1} {attack_2}    ESPECIAL: %s    BLOQUEAR: {block}"
const HAND_KEYS := "{attack_3} {attack_3_other}"
## A pad does not have them.
const TOOLS_TEXT := "    REINICIAR: F4    CAJAS: F5"
## Strength and seconds of the vibration of a hit and of a KO.
const HIT_VIBRATION := Vector2(0.4, 0.12)
const KO_VIBRATION := Vector2(0.9, 0.4)
const RIVAL_TEXTS: Dictionary[TrainingController.Mode, String] = {
	TrainingController.Mode.STILL: "QUIETO",
	TrainingController.Mode.BLOCK: "BLOQUEA",
	TrainingController.Mode.ATTACK: "GOLPEA A CADA BEAT",
}
const HIT_FLASH := Color.WHITE
const WEAK_FLASH := Color("8b8598")
## Decibels that the music goes down during the last hit of a round.
const FINISH_MUSIC_DROP := 12.0
## The same in a free fight, where the music is only in the background.
const FREE_MUSIC_DROP := 10.0
## Seconds and pixels that the stage shakes with a KO.
const SHAKE_TIME := 0.45
const SHAKE_DISTANCE := 26.0
## Pixels of the screen in each one of the art.
const ART_PIXEL := StageView.PIXEL_SIZE * StageCamera.WORLD_SCALE
const BLOCK_FLASH := Color("8fd8ff")
const GUARD_BREAK_FLASH := Color("ff5a5a")
## Part of the shake of a KO.
const DRUM_SHAKE := 0.5
const HAY_FLASH := Color("ffd866")
## A fighter over this height is behind the meter, that lets see through.
const METER_AREA := Rect2(800, 0, 800, 450)
const METER_ALPHA := 0.3
const CLASH_SHAKE := 0.35
## For who needs to see the rhythm better, and what it takes from the texts under it.
const BIG_METER := 1.25
const BIG_METER_ROOM := 36.0
## Place of the combo of the song, on the ground. In the practice the keys are there.
const GUIDE_BOTTOM := 14.0
const GUIDE_BOTTOM_PRACTICE := 96.0
const BURST_SHAKE := 0.8
const COMBO_SHAKE := 0.45
const BURN_FLASH := Color("ff8a2a")
const ACID_FLASH := Color("c8f03a")
const PETALS_FLASH := Color("ff9ac8")

@export var song: SongData
## Used if nothing was chosen before opening the scene.
@export var stage: StageData
@export var character: CharacterData

var _characters: Array[CharacterData] = []

var _simulation: FightSimulation
var _rules: MatchRules
var _state: FightState
var _previous: FightState
var _stage_view: StageView
## What the moves of each fighter leave on the stage, or null.
var _effects: Array[FighterEffects] = []
## What they paint on it with their styles.
var _trails: FighterTrails
var _shake := 0.0
var _shake_offset := Vector2.ZERO
var _hit_shake := HitShake.new()
## Only when coming from the selection, until the first round starts.
var _entrance: MatchEntrance
## Only after the last hit of a round.
var _clash: ClashView
var _finish: RoundFinish
var _stats := MatchStats.new()
## Only while learning how to play.
var _tutorial: Tutorial

@onready var _music: Conductor = %Music
@onready var _sounds: FightSounds = %Sounds
@onready var _player: PlayerController = %Player
@onready var _cpu: CpuController = %Cpu
@onready var _trainer: TrainingController = %Trainer
@onready var _world: Node2D = %World
@onready var _shade: ColorRect = %Shade
@onready var _full_volume: float = %Music.volume_db
@onready var _music_volume := _full_volume
@onready var _views: Array[FighterView] = [%PlayerView, %RivalView]
@onready var _huds: Array[FighterHud] = [%PlayerHud, %RivalHud]
@onready var _bursts: Array[KnockoutBurst] = [%PlayerBurst, %RivalBurst]
@onready var _spark: WeakSpark = %WeakSpark
@onready var _rings: ImpactRings = %ImpactRings
@onready var _hud: Control = %Hud
@onready var _bars: CinemaBars = %Bars
@onready var _match_hud: MatchHud = %MatchHud
@onready var _results: MatchResults = %Results
@onready var _comic: ComicEffects = %Comic
@onready var _meter: TimingMeter = %TimingMeter
@onready var _pulse: BeatPulse = %BeatPulse
@onready var _clash_music: AudioStreamPlayer = %ClashMusic
@onready var _clash_panel: ClashPanel = %ClashPanel
@onready var _guide: PatternGuide = %PatternGuide
@onready var _tutorial_panel: TutorialPanel = %TutorialPanel
@onready var _pause: PauseMenu = %PauseMenu
@onready var _practice: Control = %Practice
@onready var _hit_label: Label = %HitLabel
@onready var _calibration_label: Label = %CalibrationLabel
@onready var _rival_label: Label = %RivalLabel
## Height of each text under the meter.
@onready var _measures: Dictionary[Label, float] = {
	_hit_label: _hit_label.position.y,
	_calibration_label: _calibration_label.position.y,
	_rival_label: _rival_label.position.y,
}


func _ready() -> void:
	_prepare_match()
	_music.set_song(song)
	_clash_music.stream = song.clash_stream
	_clash = ClashView.new(_clash_music)
	var beat_length := BeatClock.seconds_per_beat(song.bpm)
	var difficulty := Settings.get_difficulty()
	_rules = MatchRules.new(
		roundi(INTRO_BEATS * beat_length * FightSimulation.STEPS_PER_SECOND), stage
	)
	_simulation = FightSimulation.new(
		_create_judge(difficulty),
		_characters[0].attacks,
		_rules,
		stage,
		_create_judge(Settings.DIFFICULTIES[Settings.NORMAL])
	)
	_simulation.set_characters(_characters)
	_cpu.data = difficulty.cpu
	_cpu.attacks = _characters[1].attacks
	_cpu.combos = _characters[1].combos
	_cpu.special = _characters[1].special
	_cpu.can_swim = _characters[1].can_swim
	_cpu.can_burrow = _characters[1].can_burrow
	_cpu.can_fly = _characters[1].can_fly
	_cpu.stage = stage
	_meter.window_ms = difficulty.window_ms
	_meter.range_ms = beat_length * 1000.0 / 2.0
	_results.rematch_requested.connect(Transition.cover.bind(_start_match))
	_results.menu_requested.connect(_open_menu)
	_results.selection_requested.connect(_open_selection)
	Controls.changed.connect(_update_keys)
	Input.joy_connection_changed.connect(_change_pad)
	_tutorial_panel.fight_requested.connect(_leave_tutorial.bind(false))
	_tutorial_panel.practice_requested.connect(_leave_tutorial.bind(true))
	_tutorial_panel.menu_requested.connect(_open_menu)
	_comic.taunts_finished.connect(_end_entrance)
	_pause.restart_requested.connect(_reset)
	_pause.practice_requested.connect(_switch_practice)
	_pause.menu_requested.connect(_open_menu)
	_pause.selection_requested.connect(_open_selection)
	_pause.zoom_changed.connect(_place_world)
	var patterns := stage.get_patterns(_characters[0])
	_guide.pattern = patterns[0] if patterns else null
	_update_calibration_label()
	if not _entrance:
		_start()
	elif MatchSetup.is_practice:
		_set_state(FightSimulation.create_state(stage))
	else:
		_set_state(_rules.create_match())
	_show_entrance()
	_shake_world(0.0)
	_show_state()


func _create_judge(difficulty: DifficultyData) -> BeatJudge:
	var first_beat_ms := roundi(song.first_beat * 1000.0)
	return BeatJudge.new(song.bpm, first_beat_ms, difficulty.window_ms)


func _prepare_match() -> void:
	var is_chosen := not MatchSetup.is_tutorial
	if MatchSetup.stage and is_chosen:
		stage = MatchSetup.stage
	if stage.song:
		song = stage.song
	var player := MatchSetup.player if MatchSetup.player and is_chosen else character
	var rival := MatchSetup.rival if MatchSetup.rival and is_chosen else character
	_characters = [player, rival]
	_sounds.combos = [player.combos, rival.combos]
	for i in _views.size():
		_views[i].special = _characters[i].special
	_comic.set_characters(_characters)
	_views[0].set_character(player, false, _huds[0].color)
	_views[1].set_character(rival, player == rival, _huds[1].color)
	_huds[0].set_character(player, false)
	_huds[1].set_character(rival, player == rival)
	_stage_view = MatchSetup.take_stage_view()
	if _stage_view:
		_entrance = MatchEntrance.new()
	else:
		_stage_view = stage.scene.instantiate()
	_world.add_child(_stage_view)
	for i in _characters.size():
		var effects: FighterEffects
		if _characters[i].effects:
			effects = _characters[i].effects.instantiate()
			effects.stage = stage
			_world.add_child(effects)
			effects.set_look(_characters[i], i == 1 and player == rival)
		_effects.append(effects)
	_trails = FighterTrails.new(_stage_view, _characters)
	_world.add_child(_trails)
	_world.move_child(_trails, _stage_view.get_index() + 1)


func _physics_process(_delta: float) -> void:
	if _entrance or _comic.is_finish_open() or (_finish and not _finish.take_step()):
		return
	_previous = _state.copy()
	var rival := _trainer.take_command() if _is_training() else _cpu.take_command(_state)
	var player := _player.take_command()
	if _is_tutorial_finished():
		# The keys are for the options.
		player = FighterCommand.new()
	var commands: Array[FighterCommand] = [player, rival]
	var beat := floori(_music.get_beat_position())
	var events := _simulation.advance(_state, commands, beat)
	_stats.add_step(_previous, _state, events)
	_sounds.play_step(_previous, _state, events, _stage_view)
	for event in events:
		_show_event(event)
	if _tutorial:
		_tutorial.advance(_previous, _state, events)


func _process(delta: float) -> void:
	if _entrance:
		_advance_entrance(delta)
	if _finish and not _comic.is_finish_open():
		_advance_finish(delta)
	if _state.phase == FightState.Phase.MATCH_END:
		_show_results()
	_show_clash(delta)
	var is_slow := _finish and _finish.is_slow()
	_match_hud.set_announcements_visible(not is_slow and not _comic.is_taunting())
	_shake_world(delta)
	_meter.beat = _entrance.get_beat(song.bpm) if _entrance else _music.get_beat_position()
	_show_big_rhythm()
	_show_state()
	_trails.advance(delta, _state, _get_feet())


func _unhandled_input(event: InputEvent) -> void:
	var is_over := _state.phase == FightState.Phase.MATCH_END or _is_tutorial_finished()
	if is_over and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")):
		get_viewport().set_input_as_handled()
		_open_menu()
	elif event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		_open_pause()
	elif _entrance:
		if _comic.is_taunting() and event.is_pressed() and not event.is_echo():
			_comic.skip_taunts()
	elif event.is_action_pressed(&"calibration_down", true):
		_calibrate(-CALIBRATION_STEP_MS)
	elif event.is_action_pressed(&"calibration_up", true):
		_calibrate(CALIBRATION_STEP_MS)
	elif _tutorial and event.is_action_pressed(&"tutorial_skip"):
		_tutorial.skip()
	elif event.is_action_pressed(&"training_rival") and not _tutorial:
		_change_rival()
	elif event.is_action_pressed(&"training_reset"):
		_reset()
	elif event.is_action_pressed(&"training_boxes"):
		for view in _views:
			view.shows_boxes = not view.shows_boxes


func _get_feet() -> Array[Vector2]:
	return [_views[0].position, _views[1].position]


func _show_big_rhythm() -> void:
	var is_big := Settings.has_big_rhythm
	_meter.scale = Vector2.ONE * (BIG_METER if is_big else 1.0)
	_pulse.beat = _meter.beat
	var is_playing := _entrance == null and _results.amount == 0.0
	_pulse.visible = is_big and _meter.visible and is_playing
	for label in _measures:
		label.position.y = _measures[label] + (BIG_METER_ROOM if is_big else 0.0)


func _show_state() -> void:
	_match_hud.show_state(_state)
	_comic.show_state(_state)
	_stage_view.show_state(_state, _meter.beat)
	var is_covered := _state.fighters.any(
		func(fighter: FighterState) -> bool:
			var feet := Vector2(fighter.x, fighter.y) / FightSimulation.UNITS_PER_PIXEL
			return METER_AREA.has_point(feet)
	)
	_meter.modulate.a = (METER_ALPHA if is_covered else 1.0) * (1.0 - _results.amount)
	_show_guide()
	var weight := Engine.get_physics_interpolation_fraction()
	if _finish and _finish.is_slow():
		weight = _finish.get_step_part()
	for i in _views.size():
		var fighter := _state.fighters[i]
		var attack := _simulation.get_attack(fighter)
		if _effects[i]:
			_effects[i].show_state(_previous, _state, i, weight)
			_effects[i].modulate.a = 1.0 - _results.amount
		_views[i].beat = _meter.beat
		if _entrance:
			var before := _entrance.get_previous_fighter(fighter)
			_views[i].show_state(before, _entrance.get_fighter(fighter), 1.0, null)
		else:
			var shown := fighter
			if i == _results.winner:
				# It looks at the results.
				shown = fighter.copy()
				shown.facing = 1
			_views[i].show_state(_previous.fighters[i], shown, weight, attack)
		_views[i].modulate.a = 1.0 if i == _results.winner else 1.0 - _results.amount
		_huds[i].modulate.a = 1.0 - _results.amount
		_bursts[i].show_state(fighter, stage)
		_huds[i].show_state(fighter)


## In the fight, only the combo that has been discovered.
func _show_guide() -> void:
	var pattern := _guide.pattern
	var is_known := pattern and Progress.is_unlocked(pattern.stamp)
	var is_wanted := (is_known or _is_training()) and not _tutorial
	_guide.visible = pattern != null and _is_musical() and is_wanted
	_meter.half_beats.clear()
	if not _guide.visible:
		return
	var bottom := GUIDE_BOTTOM_PRACTICE if _is_training() else GUIDE_BOTTOM
	_guide.position.y = get_viewport_rect().size.y - bottom - PatternGuide.HEIGHT
	_guide.modulate.a = 1.0 - _results.amount
	_guide.show_progress(_state.fighters[0])
	_meter.half_beats = _guide.get_next_half_beats(_state.fighters[0])


## Whole pixels of the art, so that they stay sharp.
func _shake_world(delta: float) -> void:
	_shake = maxf(_shake - delta / SHAKE_TIME, 0.0)
	var reach := _shake * _shake * SHAKE_DISTANCE * float(Settings.has_shake)
	var offset := Vector2(randf_range(-reach, reach), randf_range(-reach, reach))
	_shake_offset = offset.snappedf(ART_PIXEL) + _hit_shake.advance(delta) * ART_PIXEL
	_place_world()


func _place_world() -> void:
	StageCamera.place(_world, _entrance.get_zoom() if _entrance else 1.0, _shake_offset)
	var size := Vector2(stage.width, StageView.HEIGHT * StageView.PIXEL_SIZE)
	var area := Rect2(Vector2.ZERO, size)
	var middle := get_viewport_rect().size / 2.0
	if _clash.amount:
		var amount := _clash.get_smooth_amount()
		StageCamera.move_closer(_world, _clash.focus, middle, ClashView.ZOOM, amount, area)
	if _finish:
		var amount := _finish.get_amount()
		StageCamera.move_closer(_world, _finish.focus, middle, _finish.zoom, amount, area)
	if _results.is_open():
		var at := get_viewport_rect().size * MatchResults.WINNER_PLACE
		var feet := _views[_results.winner].position
		var drawn := _stage_view.get_drawn_area()
		StageCamera.move_closer(_world, feet, at, MatchResults.ZOOM, _results.amount, drawn)
	StageCamera.move_away(_world, _pause.zoom)


## Slow motion, camera, gray and a lower music.
func _advance_finish(delta: float) -> void:
	_finish.advance(delta)
	if _finish.is_finished():
		_finish = null
	_show_finish()


func _show_finish() -> void:
	var amount := _finish.get_amount() if _finish else 0.0
	_show_gray(amount)
	_hud.modulate.a = 1.0 - amount
	_update_music_volume()


func _show_clash(delta: float) -> void:
	var was_seen := _clash.amount > 0.0
	_clash.advance(delta, _state, _music)
	_clash_panel.show_state(_state.clash, _clash.amount)
	_comic.show_clash(_clash.get_smooth_amount())
	_update_music_volume()
	if was_seen or _clash.amount > 0.0:
		_show_gray(maxf(_finish.get_amount() if _finish else 0.0, _results.amount))


func _update_music_volume() -> void:
	var finish := _finish.get_amount() if _finish else 0.0
	_music.volume_db = _music_volume - FINISH_MUSIC_DROP * finish + _clash.get_song_drop()


func _show_results() -> void:
	if not _results.is_open():
		_results.open(_state, _stats, _is_musical(), _unlock_stamps())
		_comic.open_winner(_state.round_winner)
	_show_gray(_results.amount)


## The player gets the stage and the song by finishing the match, and both fighters by winning
## it. Returns how many stamps are new.
func _unlock_stamps() -> int:
	var stamps: Array[StringName] = [stage.stamp, song.stamp]
	if _state.round_winner == 0:
		for one in _characters:
			stamps.append(one.stamp)
	return stamps.filter(Progress.unlock).size()


## Only the fighters keep their color. A clash also darkens it.
func _show_gray(amount: float) -> void:
	amount = maxf(amount, _clash.get_smooth_amount() * ClashView.DARKNESS)
	_shade.visible = amount > 0.0
	_shade.size = get_viewport_rect().size
	(_shade.material as ShaderMaterial).set_shader_parameter("amount", amount)
	_stage_view.shade_front(amount)


func _advance_entrance(delta: float) -> void:
	_entrance.advance(delta)
	if _entrance.is_finished() and not _comic.is_taunting():
		if MatchSetup.is_practice:
			_end_entrance()
		else:
			_open_taunts()
	_show_entrance()


func _open_taunts() -> void:
	var feet: Array[Vector2] = []
	for view in _views:
		feet.append(_world.transform * view.position)
	_comic.open_taunts(feet)


func _end_entrance() -> void:
	_entrance = null
	_show_entrance()
	_start()


func _show_entrance() -> void:
	var amount := _entrance.get_texts_amount() if _entrance else 1.0
	_hud.modulate.a = amount
	_bars.amount = 1.0 - amount


func _start() -> void:
	if MatchSetup.is_tutorial:
		_start_tutorial()
	elif MatchSetup.is_practice:
		_start_training(TrainingController.Mode.STILL)
	else:
		_start_match()


func _start_match() -> void:
	_set_state(_rules.create_match())
	_play_round_music()


func _start_tutorial() -> void:
	_tutorial = Tutorial.new()
	_tutorial.step_started.connect(_start_tutorial_step)
	_tutorial.step_completed.connect(_complete_tutorial_step)
	_tutorial.finished.connect(_finish_tutorial)
	_start_training(TrainingController.Mode.STILL)
	_tutorial_panel.open(_tutorial)
	_tutorial.start()


func _start_tutorial_step() -> void:
	var is_block := _tutorial.step == Tutorial.Step.BLOCK
	_trainer.mode = TrainingController.Mode.ATTACK if is_block else TrainingController.Mode.STILL
	if _tutorial.step == Tutorial.Step.SPECIAL:
		_state.fighters[Tutorial.PLAYER].meter = SpecialMove.FULL
	_meter.visible = _tutorial.shows_rhythm()
	_tutorial_panel.pop()


func _complete_tutorial_step() -> void:
	_trainer.mode = TrainingController.Mode.STILL
	UiSounds.play(UiSounds.stage)
	_tutorial_panel.pop()


func _finish_tutorial() -> void:
	_trainer.mode = TrainingController.Mode.STILL
	_meter.hide()
	UiSounds.play(UiSounds.versus)
	_tutorial_panel.finish()


## The next fight or practice is chosen like from the menu.
func _leave_tutorial(is_practice: bool) -> void:
	MatchSetup.is_tutorial = false
	MatchSetup.is_practice = is_practice
	Transition.change_scene(SELECT_SCENE, _music)


## It goes on as a normal practice or fight.
func _close_tutorial() -> void:
	MatchSetup.is_tutorial = false
	_tutorial = null
	_tutorial_panel.close()


func _is_tutorial_finished() -> bool:
	return _tutorial != null and _tutorial.is_finished


func _start_training(mode: TrainingController.Mode) -> void:
	_trainer.mode = mode
	_set_state(FightSimulation.create_state(stage))
	# There is no rhythm to practice without a song.
	if not _music.playing:
		_play_round_music()


func _set_state(state: FightState) -> void:
	_comic.clear()
	if _finish:
		_finish = null
		_show_finish()
	if _results.is_open():
		_results.close()
		_show_gray(0.0)
	_stats = MatchStats.new()
	_state = state
	_state.random_seed = randi()
	_previous = state
	_apply_mode()
	for hud in _huds:
		hud.show_damage(0)
	_update_rival_label()
	_practice.visible = _is_training() and not _tutorial
	_update_keys()
	_meter.shows_history = _practice.visible
	for hud in _huds:
		hud.show_details(_practice.visible)


func _update_keys() -> void:
	var holds := _characters[0].special is FireballData
	var attacks := ATTACKS_TEXT % (("MANTÉN " if holds else "") + HAND_KEYS)
	%ControlsLabel.text = Controls.fill(MOVES_TEXT)
	%AttacksLabel.text = Controls.fill(attacks) + ("" if Controls.is_pad else TOOLS_TEXT)
	_update_rival_label()


## The practice teaches the rhythm, also if it is opened from a free fight.
func _apply_mode() -> void:
	var musical := FightSimulation.Mode.MUSICAL
	_simulation.mode = musical if _is_training() else MatchSetup.mode
	_meter.visible = _is_musical()
	_sounds.listener = 0 if _is_musical() else FightState.NOBODY
	_music_volume = _full_volume - (0.0 if _is_musical() else FREE_MUSIC_DROP)
	_update_music_volume()
	_cpu.is_musical = _is_musical()
	_clash_panel.is_musical = _is_musical()
	for hud in _huds:
		hud.shows_multiplier = _is_musical()


func _is_musical() -> bool:
	return _simulation.mode == FightSimulation.Mode.MUSICAL


## The intro is played before the beat in which the fight starts.
func _play_round_music() -> void:
	_music.play_from_beat(song.fight_beat - INTRO_BEATS)


func _is_training() -> bool:
	return _state.phase == FightState.Phase.TRAINING


func _reset() -> void:
	_entrance = null
	_show_entrance()
	if _tutorial:
		_start_tutorial()
	elif _is_training():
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


## Leaving the window also stops the fight.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and _can_pause():
		_open_pause()


## Without the pad, nobody can defend.
func _change_pad(_device: int, is_connected_now: bool) -> void:
	if not is_connected_now and _can_pause():
		_open_pause()


func _can_pause() -> bool:
	var is_over := _state.phase == FightState.Phase.MATCH_END or _is_tutorial_finished()
	return not is_over and not Transition.is_covering


func _open_pause() -> void:
	_pause.set_characters(_characters)
	_match_hud.set_announcements_visible(false)
	_pause.open(_meter.beat, BeatClock.seconds_per_beat(song.bpm), _is_training())


func _switch_practice() -> void:
	_entrance = null
	_show_entrance()
	_close_tutorial()
	if _is_training():
		_start_match()
	else:
		_start_training(TrainingController.Mode.STILL)


func _open_menu() -> void:
	Transition.change_scene(MENU_SCENE, _music)


func _open_selection() -> void:
	MatchSetup.is_tutorial = false
	MatchSetup.is_practice = _is_training()
	Transition.change_scene(SELECT_SCENE, _music)


func _calibrate(change_ms: int) -> void:
	Settings.set_calibration(Settings.calibration_ms + change_ms)
	# The previous hits were measured with another calibration.
	_meter.clear()
	_update_calibration_label()


func _show_event(event: FightEvent) -> void:
	var victim := _views[1 - maxi(event.fighter, 0)]
	var is_special := event.attack == SpecialMove.ATTACK
	var time := FighterView.SHORT_FLASH_TIME if is_special else FighterView.FLASH_TIME
	match event.type:
		FightEvent.Type.PRESS:
			if event.fighter == 0 and _is_musical():
				_show_press(event)
		FightEvent.Type.HIT:
			_huds[event.fighter].show_damage(event.damage)
			victim.flash(WEAK_FLASH if event.is_weak else HIT_FLASH, time)
			if event.is_weak:
				_show_spark(event.fighter)
			_shake_hit(event)
			_vibrate(1 - event.fighter, HIT_VIBRATION)
		FightEvent.Type.PETALS:
			_huds[event.fighter].show_damage(event.damage)
			victim.flash(PETALS_FLASH)
		FightEvent.Type.ACID:
			_huds[event.fighter].show_damage(event.damage)
			victim.flash(ACID_FLASH)
		FightEvent.Type.HUNT:
			_huds[event.fighter].show_damage(event.damage)
			victim.flash(HIT_FLASH)
			_shake = DRUM_SHAKE
		FightEvent.Type.SONG_COMBO:
			_huds[event.fighter].add_damage(event.damage)
			if event.damage:
				victim.flash(BURN_FLASH)
			_shake = BURST_SHAKE
			if event.fighter == 0:
				_guide.complete()
				Progress.unlock(event.pattern.stamp)
		FightEvent.Type.FIXED_COMBO:
			_huds[event.fighter].add_damage(event.damage)
			_huds[event.fighter].show_combo_name(event.combo.title)
			_rings.open_for(event, _state, _characters[event.fighter])
			_shake = maxf(_shake, COMBO_SHAKE)
		FightEvent.Type.BLOCK:
			_huds[event.fighter].show_damage(event.damage)
			victim.flash(BLOCK_FLASH, time)
		FightEvent.Type.HAY:
			victim.flash(HAY_FLASH)
		FightEvent.Type.GUARD_BREAK:
			victim.flash(GUARD_BREAK_FLASH)
		FightEvent.Type.BURN:
			_views[event.fighter].flash(BURN_FLASH)
		FightEvent.Type.SCORCH:
			_huds[event.fighter].add_damage(event.damage)
			victim.flash(BURN_FLASH, FighterView.SHORT_FLASH_TIME)
		FightEvent.Type.CLASH_HIT:
			_shake = maxf(_shake, CLASH_SHAKE)
			victim.flash(HIT_FLASH, FighterView.SHORT_FLASH_TIME)
			_vibrate(1 - event.fighter, HIT_VIBRATION)
		FightEvent.Type.CLASH_END:
			_shake = 1.0
			_vibrate(0, KO_VIBRATION)
		FightEvent.Type.DRUM:
			_shake = DRUM_SHAKE
		FightEvent.Type.KNOCKOUT:
			_shake = 1.0
			_vibrate(event.fighter, KO_VIBRATION)
			_views[event.fighter].flash(HIT_FLASH)
			if not _finish:
				_finish = RoundFinish.new(_state, get_viewport_rect().size.x)
				_open_comic_finish(event)
		FightEvent.Type.ROUND_START:
			_previous = _state
			_play_round_music()


## Only for the hit that wins the match. Someone burned or without time was not hit.
func _open_comic_finish(event: FightEvent) -> void:
	var winner := 1 - event.fighter
	var fighter := _state.fighters[winner]
	var is_hit := fighter.attack or SpecialMove.is_active(fighter) or fighter.ball_burst_steps == 1
	is_hit = is_hit or fighter.fans.any(func(fan: FanState) -> bool: return fan.burst_steps == 1)
	is_hit = is_hit or fighter.water.burst_steps == 1 or fighter.water.wave_has_hit
	if _finish.is_final and is_hit:
		_comic.open_finish(winner)


## The swipes of a special move come so fast that a whole shake for each one would be too much.
func _shake_hit(event: FightEvent) -> void:
	var special := _characters[event.fighter].special
	var is_swipe := event.attack == SpecialMove.ATTACK and special and special.has_swipes()
	var attacker := _state.fighters[event.fighter]
	var side := signi(_state.fighters[1 - event.fighter].x - attacker.x)
	_hit_shake.start(side if side else attacker.facing, event.is_weak or is_swipe)


## Only what the player feels.
func _vibrate(fighter: int, vibration: Vector2) -> void:
	if fighter == 0:
		Controls.vibrate(vibration.x, vibration.y)


func _show_spark(attacker: int) -> void:
	var victim := _state.fighters[1 - attacker]
	var side := signi(_state.fighters[attacker].x - victim.x)
	_spark.open(Vector2(victim.x, victim.y) / FightSimulation.UNITS_PER_PIXEL, side)


func _show_press(event: FightEvent) -> void:
	_meter.add_hit(event.offset_ms, event.timing)
	_hit_label.text = ("GOLPE %d:  %+d MS" % [event.attack, event.offset_ms])
	_hit_label.modulate = TimingMeter.get_color(event.timing)
	# The art shows it with the trail of the attack.
	if not _views[event.fighter].skin:
		_views[event.fighter].flash(TimingMeter.get_color(event.timing))
	_update_calibration_label()


func _update_rival_label() -> void:
	var rival := RIVAL_TEXTS[_trainer.mode] if _is_training() else "CPU"
	_rival_label.text = Controls.fill("RIVAL: %s ({rival})" % rival)


func _update_calibration_label() -> void:
	_calibration_label.text = (
		"CALIBRACIÓN: %+d MS (F1 / F2)    PROMEDIO: %+d MS"
		% [Settings.calibration_ms, _meter.get_average_ms()]
	)
