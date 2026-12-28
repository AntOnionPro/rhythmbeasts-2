extends GutTest

const INTRO_STEPS := 100
const ATTACKS: Array[AttackData] = [
	preload("res://data/attacks/wolf_attack_1.tres"),
	preload("res://data/attacks/wolf_attack_2.tres"),
]


## Follows the steps of the simulation instead of a song.
class FakeConductor:
	extends Conductor
	var steps := 0

	func get_song_position() -> float:
		return first_beat + steps / 60.0

	func get_beat_position() -> float:
		return steps / 60.0 * bpm / 60.0


var _rules: MatchRules
var _simulation: FightSimulation
var _state: FightState
var _events: Array[FightEvent]


func before_each() -> void:
	_rules = MatchRules.new(INTRO_STEPS)
	_simulation = FightSimulation.new(BeatJudge.new(140, 410, 80), ATTACKS, _rules)
	_state = _rules.create_match()
	_events = []


func test_nobody_acts_during_the_intro() -> void:
	var start := _state.fighters[0].x
	_advance(INTRO_STEPS - 1, 1)
	assert_eq(_state.phase, FightState.Phase.INTRO)
	assert_eq(_state.fighters[0].x, start)
	_advance(2, 1)
	assert_eq(_state.phase, FightState.Phase.FIGHT)
	assert_gt(_state.fighters[0].x, start)


func test_ko_ends_the_round_and_starts_another() -> void:
	_start_fight()
	_state.fighters[1].health = 0
	_advance(1)
	assert_eq(_state.phase, FightState.Phase.ROUND_END)
	assert_eq(_state.round_winner, 0)
	assert_eq(_state.fighters[1].status, FighterState.Status.KO)
	_state.fighters[0].combo = 5
	_state.fighters[0].guard_hits = 3
	_advance(MatchRules.ROUND_END_STEPS)
	assert_eq(_state.phase, FightState.Phase.INTRO)
	assert_eq(_state.round_number, 2)
	assert_eq(_events.back().type, FightEvent.Type.ROUND_START)
	var expected := _rules.create_match().fighters
	expected[0].rounds_won = 1
	for i in 2:
		assert_eq(_state.fighters[i].to_array(), expected[i].to_array())


func test_time_gives_the_round_to_the_healthiest() -> void:
	_start_fight()
	_state.fighters[0].health = 100
	_advance(MatchRules.ROUND_STEPS - 1)
	assert_eq(_state.phase, FightState.Phase.FIGHT)
	_advance(1)
	assert_eq(_state.phase, FightState.Phase.ROUND_END)
	assert_eq(_state.round_winner, 1)
	assert_ne(_state.fighters[0].status, FighterState.Status.KO)


func test_a_draw_repeats_the_round() -> void:
	for health: int in [0, 100]:
		_start_fight()
		for fighter in _state.fighters:
			fighter.health = health
		if health:
			_state.phase_steps = 1
		_advance(1)
		assert_eq(_state.round_winner, FightState.NOBODY)
		_advance(MatchRules.ROUND_END_STEPS)
		assert_eq(_state.round_number, 1)
		assert_eq(_state.fighters[0].rounds_won + _state.fighters[1].rounds_won, 0)


func test_two_rounds_win_the_match() -> void:
	for loser: int in [0, 1, 1]:
		assert_ne(_state.phase, FightState.Phase.MATCH_END)
		_start_fight()
		_state.fighters[loser].health = 0
		_advance(1 + MatchRules.ROUND_END_STEPS)
	assert_eq(_state.phase, FightState.Phase.MATCH_END)
	assert_eq(_events.back().type, FightEvent.Type.MATCH_END)
	assert_eq(_events.back().fighter, 0)
	_advance(500)
	assert_eq(_state.phase, FightState.Phase.MATCH_END)


func test_training_never_ends() -> void:
	_state = FightSimulation.create_state()
	_state.fighters[1].health = 0
	_advance(1)
	assert_eq(_state.fighters[1].health, FighterState.MAX_HEALTH)
	assert_eq(_state.phase, FightState.Phase.TRAINING)


func test_the_cpu_beats_a_still_rival() -> void:
	_play([null, _create_cpu(1, 5)])
	assert_eq(_state.phase, FightState.Phase.MATCH_END)
	assert_eq(_events.back().fighter, 1)
	var on_time := 0
	var presses := _events.filter(
		func(event: FightEvent) -> bool: return event.type == FightEvent.Type.PRESS
	)
	for press: FightEvent in presses:
		on_time += int(press.timing == BeatJudge.Timing.ON_TIME)
	assert_between(float(on_time) / presses.size(), 0.7, 0.99, "it fails sometimes")


func test_the_cpus_finish_a_free_match() -> void:
	_simulation.mode = FightSimulation.Mode.FREE
	_play([_create_cpu(0, 1), _create_cpu(1, 2)])
	assert_eq(_state.phase, FightState.Phase.MATCH_END)
	var hits := _events.filter(
		func(event: FightEvent) -> bool: return event.type == FightEvent.Type.HIT
	)
	for i in 2:
		assert_true(hits.any(func(hit: FightEvent) -> bool: return hit.fighter == i))
	assert_false(hits.any(func(hit: FightEvent) -> bool: return hit.is_weak))


func test_a_whole_match_can_be_repeated_and_continued() -> void:
	var commands := _play([_create_cpu(0, 1), _create_cpu(1, 2)])
	assert_eq(_state.phase, FightState.Phase.MATCH_END)
	var types := {}
	for event in _events:
		types[event.type] = true
	assert_has(types, FightEvent.Type.HIT)
	assert_has(types, FightEvent.Type.BLOCK)

	var other := _rules.create_match()
	var saved: FightState
	for i in commands.size():
		if i == commands.size() / 2:
			saved = other.copy()
		_simulation.advance(other, commands[i])
	assert_eq(other.to_array(), _state.to_array(), "repeated")
	for i in range(commands.size() / 2, commands.size()):
		_simulation.advance(saved, commands[i])
	assert_eq(saved.to_array(), _state.to_array(), "continued")


## Plays until the match ends and returns the commands. Without a CPU, a fighter is still.
func _play(cpus: Array) -> Array[Array]:
	var all: Array[Array] = []
	while _state.phase != FightState.Phase.MATCH_END and all.size() < 60_000:
		var commands: Array[FighterCommand] = []
		for cpu: CpuController in cpus:
			commands.append(cpu.take_command(_state) if cpu else FighterCommand.new())
			if cpu:
				(cpu.conductor as FakeConductor).steps += 1
		all.append(commands)
		_events.append_array(_simulation.advance(_state, commands))
	return all


func _create_cpu(index: int, random_seed: int) -> CpuController:
	var cpu: CpuController = autofree(CpuController.new())
	cpu.conductor = autofree(FakeConductor.new())
	cpu.conductor.bpm = 140.0
	cpu.conductor.first_beat = 0.41
	cpu.data = preload("res://data/cpu/normal.tres")
	cpu.attacks = ATTACKS
	cpu.fighter_index = index
	cpu.random.seed = random_seed
	return cpu


func _start_fight() -> void:
	_advance(INTRO_STEPS)


func _advance(steps: int, move := 0) -> void:
	var command := FighterCommand.new()
	command.move = move
	for i in steps:
		_events.append_array(_simulation.advance(_state, [command, FighterCommand.new()]))
