extends GutTest

const ARENA_WIDTH := 1920 * FightSimulation.UNITS_PER_PIXEL
const FLOOR_Y := 860 * FightSimulation.UNITS_PER_PIXEL
const STEPS := 1200
const ATTACKS: Array[AttackData] = [
	preload("res://data/attacks/wolf_attack_1.tres"),
	preload("res://data/attacks/wolf_attack_2.tres"),
]

var _simulation: FightSimulation
var _state: FightState


func before_each() -> void:
	_simulation = FightSimulation.new(BeatJudge.new(140, 410, 80), ATTACKS, MatchRules.new(0))
	_state = FightSimulation.create_state()


func test_walks_and_runs_with_a_double_tap() -> void:
	var start := _state.fighters[0].x
	_advance(1, 1)
	assert_eq(_state.fighters[0].x - start, FightSimulation.WALK_SPEED)
	_advance(5, 0)
	start = _state.fighters[0].x
	_advance(1, 1)
	assert_eq(_state.fighters[0].x - start, FightSimulation.RUN_SPEED)


func test_slow_or_opposite_taps_do_not_run() -> void:
	_advance(1, 1)
	_advance(FightSimulation.DOUBLE_TAP_STEPS, 0)
	_advance(1, 1)
	assert_false(_state.fighters[0].running, "slow")
	_advance(1, 0)
	_advance(1, -1)
	assert_false(_state.fighters[0].running, "opposite")


func test_jumps_only_from_the_floor_and_lands() -> void:
	_advance(1, 0, 0, true)
	assert_false(_state.fighters[0].on_floor)
	var velocity := _state.fighters[0].velocity_y
	_advance(1, 0, 0, true)
	assert_eq(_state.fighters[0].velocity_y, velocity + FightSimulation.GRAVITY, "no air jump")
	_advance(60, 0)
	assert_true(_state.fighters[0].on_floor)
	assert_eq(_state.fighters[0].y, FLOOR_Y)


func test_stays_inside_the_arena() -> void:
	_advance(400, -1, 1)
	assert_eq(_state.fighters[0].x, FightSimulation.BODY_WIDTH / 2)
	assert_eq(_state.fighters[1].x, ARENA_WIDTH - FightSimulation.BODY_WIDTH / 2)


func test_does_not_push_a_still_rival() -> void:
	var rival := _state.fighters[1].x
	_advance(200, 1)
	assert_eq(_state.fighters[1].x, rival)
	assert_eq(_state.fighters[0].x, rival - FightSimulation.BODY_WIDTH)


func test_nobody_has_priority_when_they_meet() -> void:
	_advance(200, 1, -1)
	var middle := ARENA_WIDTH / 2
	assert_eq(middle - _state.fighters[0].x, _state.fighters[1].x - middle)


func test_can_jump_over_the_rival_and_they_turn() -> void:
	_advance(1, 1)
	_advance(1, 0)
	while _state.fighters[1].x - _state.fighters[0].x > 26_000:
		_advance(1, 1)
	_advance(1, 1, 0, true)
	_advance(45, 1)
	assert_gt(_state.fighters[0].x, _state.fighters[1].x)
	assert_eq(_state.fighters[0].facing, -1)
	assert_eq(_state.fighters[1].facing, 1)


func test_judges_attacks() -> void:
	var command := FighterCommand.new()
	command.attack = 2
	command.attack_song_ms = 440
	var events := _simulation.advance(_state, [command, FighterCommand.new()])
	assert_eq(events.size(), 1)
	assert_eq(events[0].fighter, 0)
	assert_eq(events[0].attack, 2)
	assert_eq(events[0].offset_ms, 30)
	assert_eq(events[0].timing, BeatJudge.Timing.ON_TIME)


func test_bodies_never_overlap() -> void:
	for commands in _random_commands(7):
		_simulation.advance(_state, commands)
		var a := _state.fighters[0]
		var b := _state.fighters[1]
		var apart_x := absi(a.x - b.x) >= FightSimulation.BODY_WIDTH
		if not (apart_x or absi(a.y - b.y) >= FightSimulation.BODY_HEIGHT):
			fail_test("overlap in step %d" % _state.step)
			return
		if maxi(a.y, b.y) > FLOOR_Y:
			fail_test("below the floor in step %d" % _state.step)
			return
	pass_test("no overlap")


func test_same_commands_give_the_same_result() -> void:
	var other := FightSimulation.create_state()
	for commands in _random_commands(11):
		_simulation.advance(_state, commands)
		_simulation.advance(other, commands)
	assert_eq(_state.to_array(), other.to_array())


func test_continues_the_same_from_a_restored_state() -> void:
	var all := _random_commands(23)
	var saved: FightState
	for i in all.size():
		if i == STEPS / 2:
			saved = _state.copy()
		_simulation.advance(_state, all[i])
	assert_ne(saved.to_array(), _state.to_array(), "the copy is independent")
	for i in range(STEPS / 2, all.size()):
		_simulation.advance(saved, all[i])
	assert_eq(saved.to_array(), _state.to_array())


func test_copies_every_value() -> void:
	for state: RefCounted in [FightState.new(), FighterState.new(), WindState.new()]:
		for property in state.get_property_list():
			# The ones that are other states are tested apart.
			if property.type in [TYPE_ARRAY, TYPE_OBJECT]:
				continue
			if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
				var value: Variant = state.get(property.name)
				state.set(property.name, not value if value is bool else value + 5)
				var copied: Variant = state.call("copy").get(property.name)
				assert_eq(copied, state.get(property.name), property.name)
				assert_has(state.call("to_array"), copied, property.name)


func _advance(steps: int, move: int, rival_move := 0, jump := false) -> void:
	var command := FighterCommand.new()
	command.move = move
	command.jump = jump
	var rival := FighterCommand.new()
	rival.move = rival_move
	for i in steps:
		_simulation.advance(_state, [command, rival])


## Returns commands that change every few steps, always the same for each seed.
func _random_commands(random_seed: int) -> Array[Array]:
	var random := RandomNumberGenerator.new()
	random.seed = random_seed
	var all: Array[Array] = []
	var moves := [0, 0]
	var blocks := [false, false]
	for step in STEPS:
		var commands: Array[FighterCommand] = []
		for i in 2:
			if random.randi_range(0, 7) == 0:
				moves[i] = random.randi_range(-1, 1)
				blocks[i] = random.randi_range(0, 3) == 0
			var command := FighterCommand.new()
			command.move = moves[i]
			command.jump = random.randi_range(0, 20) == 0
			command.block = blocks[i]
			if random.randi_range(0, 12) == 0:
				command.attack = random.randi_range(1, 3)
				command.attack_song_ms = step * 1000 / FightSimulation.STEPS_PER_SECOND
			commands.append(command)
		all.append(commands)
	return all
