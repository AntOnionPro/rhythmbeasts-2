extends GutTest

const PX := FightSimulation.UNITS_PER_PIXEL
const STAGE: StageData = preload("res://data/stages/lava.tres")
const ATTACKS: Array[AttackData] = [
	preload("res://data/attacks/wolf_attack_1.tres"),
	preload("res://data/attacks/wolf_attack_2.tres"),
]
const BPM := 140.0
const CAVE_FALL := 0
const HIGH_FALL := 1


## Follows the steps of the simulation instead of a song.
class FakeConductor:
	extends Conductor
	var steps := 0

	func get_song_position() -> float:
		return steps / 60.0

	func get_beat_position() -> float:
		return steps / 60.0 * bpm / 60.0


var _simulation: FightSimulation
var _state: FightState
var _player: FighterState
var _events: Array[FightEvent]


func before_each() -> void:
	_simulation = FightSimulation.new(BeatJudge.new(140, 0, 80), ATTACKS, MatchRules.new(0), STAGE)
	_state = FightSimulation.create_state(STAGE)
	_player = _state.fighters[0]
	_events = []


func test_each_floor_can_be_reached_jumping_from_the_one_below() -> void:
	# The left side, the floating rock, the middle floor and the top one.
	for jump: Vector3i in [
		Vector3i(80, 1245, 979),
		Vector3i(700, 1245, 979),
		Vector3i(1360, 1245, 994),
		Vector3i(2300, 770, 484),
	]:
		_place(_player, jump.x, jump.y)
		_advance(1, 0, true)
		_advance(60)
		assert_eq(_player.y, jump.z * PX, "from %s" % jump)
		assert_true(_player.on_floor)


func test_jumps_from_the_rock_to_the_middle_floor() -> void:
	_place(_player, 1440, 994)
	_advance(1, 1, true)
	_advance(24, 1)
	_advance(40)
	assert_eq(_player.y, 770 * PX)


func test_drops_one_floor_at_a_time() -> void:
	_place(_player, 2300, 484)
	_drop()
	assert_eq(_player.y, 770 * PX)
	_drop()
	assert_eq(_player.y, 1245 * PX)
	_drop()
	assert_eq(_player.y, 1245 * PX, "the last one cannot be crossed")


func test_falls_from_the_edge() -> void:
	_place(_player, 1230, 994)
	_advance(20, -1)
	assert_lt(_player.x, 1241 * PX)
	_advance(60)
	assert_eq(_player.y, 1245 * PX)


func test_lava_warns_before_falling_and_then_waits_again() -> void:
	var phases: Array[LavaFalls.Phase] = []
	for beat in 60:
		_simulation.advance(_state, _still(), beat)
		phases.append(LavaFalls.get_phase(_state, HIGH_FALL))
	var first := phases.find(LavaFalls.Phase.WARNING)
	assert_between(first, LavaFalls.MIN_WAIT, LavaFalls.MAX_WAIT)
	for i in LavaFalls.WARNING_BEATS + LavaFalls.FALLING_BEATS:
		var falls := i >= LavaFalls.WARNING_BEATS
		var expected := LavaFalls.Phase.FALLING if falls else LavaFalls.Phase.WARNING
		assert_eq(phases[first + i], expected, "beat %d" % i)
	assert_eq(phases[first + 6], LavaFalls.Phase.WAITING)


func test_each_seed_gives_different_falls() -> void:
	var results := {}
	for random_seed in 8:
		_state = FightSimulation.create_state(STAGE)
		_state.random_seed = random_seed
		_simulation.advance(_state, _still(), 0)
		results[str(_state.fall_beats)] = true
	assert_gt(results.size(), 4)


func test_lava_burns_pushes_and_breaks_the_combo_even_if_blocking() -> void:
	_place(_player, 1860, 484)
	_player.combo = 6
	var block := FighterCommand.new()
	block.block = true
	_advance_command(1, block)
	_start_fall(HIGH_FALL)
	_advance_command(LavaFalls.DROP_STEPS - 2, block)
	assert_eq(_player.health, 300, "it has not arrived")
	_advance_command(30, block)
	assert_eq(_player.health, 288)
	assert_eq(_player.combo, 0)
	assert_gt(_player.x, 1900 * PX + FightSimulation.BODY_WIDTH / 2)
	var burns := _events.filter(
		func(event: FightEvent) -> bool: return event.type == FightEvent.Type.BURN
	)
	assert_eq(burns.size(), 1)
	assert_eq(burns[0].damage, 12)


func test_lava_does_not_cross_the_floor() -> void:
	_place(_player, 1840, 770)
	_start_fall(HIGH_FALL)
	_advance(40)
	assert_eq(_player.health, 300)


func test_the_cpu_follows_the_rival_to_any_floor() -> void:
	for spot: Vector2i in [
		Vector2i(80, 979),
		Vector2i(900, 979),
		Vector2i(1360, 994),
		Vector2i(2300, 770),
		Vector2i(1400, 484),
		Vector2i(2300, 484),
	]:
		for start: Vector2i in [Vector2i(200, 1245), Vector2i(2000, 1245), Vector2i(2100, 484)]:
			if absi(spot.x - start.x) < 110 and spot.y == start.y:
				continue
			_state = FightSimulation.create_state(STAGE)
			_place(_state.fighters[0], spot.x, spot.y)
			_place(_state.fighters[1], start.x, start.y)
			var cpu := _create_cpu(1, 3)
			var steps := 0
			while _state.fighters[0].health == 300 and steps < 1800:
				_play_step([null, cpu])
				steps += 1
			assert_lt(steps, 1800, "from %s to %s" % [start, spot])


func test_a_fight_with_lava_can_be_repeated_and_nobody_overlaps() -> void:
	var cpus: Array = [_create_cpu(0, 1), _create_cpu(1, 2)]
	var other := _state.copy()
	var saved: Array[Array] = []
	for i in 6000:
		saved.append(_play_step(cpus))
		var a := _state.fighters[0]
		var b := _state.fighters[1]
		var is_apart := absi(a.x - b.x) >= FightSimulation.BODY_WIDTH
		if not is_apart and absi(a.y - b.y) < FightSimulation.BODY_HEIGHT:
			fail_test("overlap in step %d" % i)
			return
	for i in saved.size():
		_simulation.advance(other, saved[i], _get_beat(i))
	assert_eq(other.to_array(), _state.to_array())


func test_the_loser_always_flies_out_of_the_stage() -> void:
	for spot: Vector2i in [Vector2i(100, 1245), Vector2i(2300, 1245), Vector2i(1300, 484)]:
		for loser in 2:
			for side: int in [-1, 1]:
				var rules := MatchRules.new(0, STAGE)
				_simulation = FightSimulation.new(BeatJudge.new(140, 0, 80), ATTACKS, rules, STAGE)
				_state = rules.create_match()
				_advance(1)
				var fighter := _state.fighters[loser]
				_place(fighter, spot.x, spot.y)
				_place(_state.fighters[1 - loser], spot.x - side * 110, spot.y)
				fighter.health = 0
				fighter.push_speed = side
				fighter.push_steps = 5
				_advance(1)
				assert_eq(fighter.status, FighterState.Status.KO)
				_advance(MatchRules.ROUND_END_STEPS - 1)
				assert_eq(_state.phase, FightState.Phase.ROUND_END)
				assert_true(_simulation.is_out(fighter), "%s %d %d" % [spot, loser, side])
				assert_eq(signi(fighter.x - spot.x * PX), side, "away from the hit")
				_advance(1)
				assert_eq(_state.fighters[loser].status, FighterState.Status.FREE, "next round")


func _play_step(cpus: Array) -> Array[FighterCommand]:
	var commands: Array[FighterCommand] = []
	var beat := 0
	for cpu: CpuController in cpus:
		commands.append(cpu.take_command(_state) if cpu else FighterCommand.new())
		if cpu:
			var conductor: FakeConductor = cpu.conductor
			beat = _get_beat(conductor.steps)
			conductor.steps += 1
	_events.append_array(_simulation.advance(_state, commands, beat))
	return commands


func _get_beat(steps: int) -> int:
	return floori(steps / 60.0 * BPM / 60.0)


func _create_cpu(index: int, random_seed: int) -> CpuController:
	var cpu: CpuController = autofree(CpuController.new())
	cpu.conductor = autofree(FakeConductor.new())
	cpu.conductor.bpm = BPM
	cpu.data = preload("res://data/cpu/normal.tres")
	cpu.attacks = ATTACKS
	cpu.stage = STAGE
	cpu.fighter_index = index
	cpu.random.seed = random_seed
	return cpu


func _place(fighter: FighterState, x: int, y: int) -> void:
	fighter.x = x * PX
	fighter.y = y * PX
	fighter.velocity_y = 0


## The next step is the first one of the fall.
func _start_fall(index: int) -> void:
	_state.beat = 0
	_state.fall_beats.assign([50, 50])
	_state.fall_beats[index] = LavaFalls.FALLING_BEATS + 1


func _still() -> Array[FighterCommand]:
	return [FighterCommand.new(), FighterCommand.new()]


func _drop() -> void:
	var command := FighterCommand.new()
	command.drop = true
	_advance_command(1, command)
	_advance(60)


func _advance(steps: int, move := 0, jump := false) -> void:
	var command := FighterCommand.new()
	command.move = move
	command.jump = jump
	_advance_command(steps, command)


func _advance_command(steps: int, command: FighterCommand) -> void:
	for i in steps:
		_events.append_array(_simulation.advance(_state, [command, FighterCommand.new()], 1))
