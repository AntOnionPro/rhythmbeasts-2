class_name LaunchFight
extends Node2D
## Screen of the launch fights, in the black hole. Without a selection before it, the wolf of the
## player fights against the panda of the CPU.

const MENU_SCENE := "res://src/ui/main_menu.tscn"
const INTRO_BEATS := 4
const PLAYER := 0
const RIVAL := 1
## Part of the hits of the CPU that are on the beat, of the ones that it covers itself from, and
## of the beats in which it attacks. One for each difficulty.
const CPU_LEVELS: Array[Vector3] = [
	Vector3(0.4, 0.08, 0.45), Vector3(0.62, 0.2, 0.65), Vector3(0.88, 0.35, 0.85)
]
const WEAK_FLASH := Color("8b8598")
const CHEST := Vector2(0, -30)
const LAUNCH_SHAKE := 0.7
const SHAKE_TIME := 0.4
const SHAKE_DISTANCE := 7.0
const PUFF_STEPS := 4
const FOCUS_TIME := 0.9
## Seconds from the last life to the result, to see how it is swallowed.
const RESULT_WAIT := 1.3
const POWER_BEATS := 2.0
const HIT_VIBRATION := Vector2(0.4, 0.12)
const OUT_VIBRATION := Vector2(0.9, 0.4)

@export var song: SongData
@export var characters: Array[CharacterData] = []

## Plays instead of the player, to record demos.
var autopilot: LaunchCpu

var _simulation: LaunchSimulation
var _state: LaunchState
var _previous: LaunchState
var _cpu: LaunchCpu
var _shake := 0.0
var _hit_shake := HitShake.new()
var _end_time := 0.0

@onready var _stage: BlackHoleView = %Stage
@onready var _figures: Array[LaunchFigure] = [%PlayerFigure, %RivalFigure]
@onready var _trails: LaunchTrails = %Trails
@onready var _effects: LaunchEffects = %Effects
@onready var _music: Conductor = %Music
@onready var _player: PlayerController = %Player
@onready var _sounds: LaunchSounds = %Sounds
@onready var _hud: LaunchHud = %Hud
@onready var _meter: TimingMeter = %TimingMeter
@onready var _pause: StoryPause = %Pause


func _ready() -> void:
	if MatchSetup.is_launch and MatchSetup.player and MatchSetup.rival:
		characters = [MatchSetup.player, MatchSetup.rival]
	_music.set_song(song)
	var difficulty := Settings.get_difficulty()
	var player_judge := create_judge(difficulty.window_ms)
	var rival_judge := create_judge(Settings.DIFFICULTIES[Settings.NORMAL].window_ms)
	var judges: Array[BeatJudge] = [player_judge, rival_judge]
	_simulation = LaunchSimulation.new(song.bpm, INTRO_BEATS, judges, characters)
	_cpu = LaunchCpu.new(RIVAL, characters[RIVAL].attacks, rival_judge, song)
	var level := CPU_LEVELS[Settings.difficulty]
	_cpu.accuracy = level.x
	_cpu.defense = level.y
	_cpu.eagerness = level.z
	_meter.window_ms = difficulty.window_ms
	_meter.range_ms = BeatClock.seconds_per_beat(song.bpm) * 1000.0 / 2.0
	for i in _figures.size():
		var is_repeated := i == RIVAL and characters[RIVAL] == characters[PLAYER]
		_figures[i].set_character(characters[i], is_repeated, LaunchHud.PLAYER_COLORS[i])
	_hud.set_characters(characters)
	_trails.canvas = _stage.canvas
	_trails.set_characters(characters)
	_pause.menu_requested.connect(_open_menu)
	start(randi())


func create_judge(window_ms: int) -> BeatJudge:
	return BeatJudge.new(song.bpm, roundi(song.first_beat * 1000.0), window_ms)


## The stage starts in the style of one of the fighters, that changes from one fight to another.
static func pick_style(from: Array[CharacterData], random_seed: int) -> ArtStyle.Kind:
	return from[posmod(random_seed, from.size())].art_style as ArtStyle.Kind


func start(random_seed: int) -> void:
	_state = _simulation.create_state(random_seed & 0x7fffffff)
	_previous = _state.copy()
	_stage.home = pick_style(characters, random_seed)
	_stage.canvas.clear()
	_end_time = 0.0
	_stage.focus_amount = 0.0
	_effects.clear()
	_hud.clear()
	_meter.clear()
	_meter.show()
	_cpu.random.seed = random_seed
	_music.play_from_beat(song.fight_beat - INTRO_BEATS)
	_hud.say("¿LISTOS?", LaunchHud.PAPER, 1.4)


func is_over() -> bool:
	return _hud.result_amount >= 1.0


func _physics_process(_delta: float) -> void:
	_previous = _state.copy()
	var song_ms := roundi(_music.get_song_position() * 1000.0)
	var player := _player.take_command()
	if autopilot:
		player = autopilot.take_command(_state, song_ms)
	var commands: Array[FighterCommand] = [player, _cpu.take_command(_state, song_ms)]
	var events := _simulation.advance(_state, commands)
	_sounds.play_step(_previous, _state, events, PLAYER)
	for event in events:
		_show_event(event)
	for i in _state.fighters.size():
		var fighter := _state.fighters[i]
		var has_landed := fighter.is_on_floor() and not _previous.fighters[i].is_on_floor()
		if has_landed and fighter.floor_id == LaunchFighter.BASE_FLOOR:
			_stage.kick(Vector2(fighter.x, fighter.y), 1.0)
		var is_flying := fighter.status == LaunchFighter.Status.LAUNCHED
		if is_flying and not fighter.freeze_steps and _state.step % PUFF_STEPS == 0:
			_effects.add_puff(_get_chest(fighter))


func _process(delta: float) -> void:
	var beat := _music.get_beat_position()
	var weight := Engine.get_physics_interpolation_fraction()
	_shake = maxf(_shake - delta / SHAKE_TIME, 0.0)
	var reach := _shake * _shake * SHAKE_DISTANCE * float(Settings.has_shake)
	_stage.shake = Vector2(randf_range(-reach, reach), randf_range(-reach, reach)).round()
	# There it is the camera that moves, not the stage.
	_stage.shake -= _hit_shake.advance(delta)
	_show_end(delta)
	var clock := roundi(lerpf(_previous.clock, _state.clock, weight))
	_stage.move_visitor(clock, _state.visit_side)
	_stage.show_state(clock, _state.pull_side, beat, _get_power(beat), delta)
	for i in _figures.size():
		var fighter := _state.fighters[i]
		var attack := characters[i].attacks[fighter.attack - 1] if fighter.attack else null
		_figures[i].beat = beat
		_figures[i].show_fighter(_previous.fighters[i], fighter, weight, attack, _stage, clock)
		_hud.places[i] = _stage.get_seen(Vector2(fighter.x, fighter.y) + CHEST * LaunchStage.ART)
	_trails.advance(delta, _state, _stage)
	_effects.advance(delta)
	_meter.beat = beat
	_hud.show_state(_state, delta)


func _unhandled_input(event: InputEvent) -> void:
	var is_back := event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")
	if is_over() and event.is_action_pressed(&"ui_accept"):
		get_viewport().set_input_as_handled()
		Transition.cover(func() -> void: start(randi()))
	elif is_over() and is_back:
		get_viewport().set_input_as_handled()
		_open_menu()
	elif event.is_action_pressed(&"pause") and not Transition.is_covering:
		get_viewport().set_input_as_handled()
		_pause.open()
	elif event.is_action_pressed(&"training_reset"):
		start(randi())


func _open_menu() -> void:
	get_tree().paused = false
	Transition.change_scene(MENU_SCENE, _music)


## From 0 to 1, with the parts of the song.
func _get_power(beat: float) -> float:
	var power := 0.0
	for part in song.intense_parts:
		var rise := smoothstep(part.x - POWER_BEATS, part.x, beat)
		power = maxf(power, rise * (1.0 - smoothstep(part.y - POWER_BEATS, part.y, beat)))
	return power


func _show_end(delta: float) -> void:
	if _state.phase != LaunchState.Phase.END:
		return
	_end_time += delta
	_meter.hide()
	var amount := clampf((_end_time - RESULT_WAIT) / FOCUS_TIME, 0.0, 1.0)
	_hud.result_amount = amount
	if _state.winner != LaunchState.NOBODY:
		var winner := _state.fighters[_state.winner]
		_stage.focus = Vector2(winner.x, winner.y) / LaunchStage.ART + CHEST
		_stage.focus_amount = amount


## In pixels of the art, as it is seen.
func _get_chest(fighter: LaunchFighter) -> Vector2:
	var place := Vector2(fighter.x, fighter.y) + CHEST * LaunchStage.ART
	return _stage.get_seen(place) / BlackHoleView.PIXEL


func _show_event(event: LaunchEvent) -> void:
	match event.type:
		LaunchEvent.Type.FIGHT_START:
			_hud.say("¡A PELEAR!", LaunchHud.GOLD.lightened(0.3))
		LaunchEvent.Type.PRESS:
			if event.fighter == PLAYER:
				_meter.add_hit(event.offset_ms, event.timing)
		LaunchEvent.Type.HIT, LaunchEvent.Type.LAUNCH, LaunchEvent.Type.BLOCK:
			_show_contact(event)
		LaunchEvent.Type.GUARD_BREAK:
			_hud.say("¡GUARDIA ROTA!", LaunchHud.WARNING_COLOR)
			_shake = LAUNCH_SHAKE
		LaunchEvent.Type.OUT:
			_show_out(event.fighter)
		LaunchEvent.Type.MERGE:
			_stage.send_wave()
			_stage.light_up()
			_shake = LAUNCH_SHAKE
		LaunchEvent.Type.CALM:
			_stage.send_wave()


func _show_contact(event: LaunchEvent) -> void:
	var victim := 1 - event.fighter
	var at := _get_chest(_state.fighters[victim])
	at.x -= _state.fighters[event.fighter].facing * 10.0
	if event.type == LaunchEvent.Type.BLOCK:
		_effects.add_block(at)
	elif event.type == LaunchEvent.Type.LAUNCH:
		_effects.add_launch(at)
		_stage.light_up()
		_shake = LAUNCH_SHAKE
	else:
		_effects.add_hit(at, event.is_weak)
		_hit_shake.start(_state.fighters[event.fighter].facing, event.is_weak)
	if event.type != LaunchEvent.Type.BLOCK:
		_trails.burst(event.fighter, at, event.type == LaunchEvent.Type.LAUNCH)
	_figures[victim].flash(WEAK_FLASH if event.is_weak else Color.WHITE)
	_hud.show_hit(victim, _state.fighters[event.fighter].combo)
	if victim == PLAYER:
		Controls.vibrate(HIT_VIBRATION.x, HIT_VIBRATION.y)


func _show_out(index: int) -> void:
	var fighter := _previous.fighters[index]
	var figure := _figures[index]
	_effects.swallow(figure.get_sprite(), _get_chest(fighter), figure.skin.scale.x < 0.0)
	_stage.send_wave()
	_stage.light_up()
	_shake = 1.0
	if index == PLAYER:
		Controls.vibrate(OUT_VIBRATION.x, OUT_VIBRATION.y)
	if _state.fighters[index].lives:
		_hud.say("¡FUERA!", LaunchHud.PLAYER_COLORS[index].lightened(0.2))
	else:
		_hud.say("¡TRAGADO!", LaunchHud.WARNING_COLOR)
