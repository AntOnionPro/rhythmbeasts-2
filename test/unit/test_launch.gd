extends GutTest
## Rules of the fights in which the rival has to be sent out of the stage.

const WOLF := preload("res://data/characters/wolf.tres")
const PANDA := preload("res://data/characters/panda.tres")
const SONG := preload("res://data/songs/rapid_response.tres")
const BEAT_MS := 500

var _simulation: LaunchSimulation
var _state: LaunchState
var _wolf: LaunchFighter
var _panda: LaunchFighter


func before_each() -> void:
	var judge := BeatJudge.new(120.0, 0, 60)
	_simulation = LaunchSimulation.new(120.0, 0, [judge, judge], [WOLF, PANDA])
	_state = _simulation.create_state()
	_wolf = _state.fighters[0]
	_panda = _state.fighters[1]
	_step()
	_wolf.x = LaunchStage.MIDDLE
	_panda.x = _wolf.x + 130 * LaunchStage.UNITS


func test_the_first_attack_holds_and_the_second_one_launches() -> void:
	_attack(1, 2 * BEAT_MS)
	_step(12)
	assert_eq(_panda.status, LaunchFighter.Status.HIT)
	assert_true(_panda.is_on_floor())
	assert_lt(_panda.x - _wolf.x, 260 * LaunchStage.UNITS, "close enough for the next one")
	assert_eq(_wolf.combo, 1)
	_step(18)
	_attack(2, 3 * BEAT_MS)
	_step(24)
	assert_eq(_panda.status, LaunchFighter.Status.LAUNCHED)
	assert_lt(_panda.y, LaunchStage.BASE_Y)
	assert_eq(_wolf.combo, 2)


func test_off_the_beat_it_hurts_half_and_stops_nobody() -> void:
	_attack(2, 2 * BEAT_MS + 200)
	_step(16)
	assert_eq(_panda.damage, WOLF.attacks[1].damage * LaunchSimulation.DAMAGE_PERCENT / 200)
	assert_eq(_panda.status, LaunchFighter.Status.FREE)
	assert_eq(_wolf.combo, 0)


func test_the_more_damage_the_farther_it_flies() -> void:
	var distances: Array[int] = []
	for damage: int in [0, 50, 100]:
		before_each()
		_panda.damage = damage
		_attack(2, 2 * BEAT_MS)
		_step(50)
		distances.append(_panda.x)
	assert_gt(distances[1], distances[0] + 100 * LaunchStage.UNITS)
	assert_gt(distances[2], distances[1] + 100 * LaunchStage.UNITS)


func test_who_leaves_loses_a_life_and_comes_back_without_damage() -> void:
	_panda.damage = 80
	_panda.x = LaunchStage.OUT_RIGHT + 1
	_panda.floor_id = LaunchFighter.NO_FLOOR
	var events := _step()
	assert_true(_has(events, LaunchEvent.Type.OUT))
	assert_eq(_panda.lives, LaunchFighter.LIVES - 1)
	_step(LaunchSimulation.OUT_STEPS)
	assert_eq(_panda.damage, 0)
	assert_gt(_panda.safe_steps, 0)
	_step(90)
	assert_true(_panda.is_on_floor(), "it lands on the base")


func test_the_last_life_ends_the_fight() -> void:
	_panda.lives = 1
	_panda.y = LaunchStage.OUT_BOTTOM + 1
	_panda.floor_id = LaunchFighter.NO_FLOOR
	_step()
	assert_eq(_state.phase, LaunchState.Phase.END)
	assert_eq(_state.winner, 0)


func test_there_are_two_jumps_and_nobody_goes_down_through_the_base() -> void:
	var jump := FighterCommand.new()
	jump.jump = true
	_step(1, jump)
	_step(20)
	_step(1, jump)
	assert_true(_wolf.has_air_jumped)
	assert_lt(_wolf.velocity_y, -2000)
	_step(5)
	var speed := _wolf.velocity_y
	_step(1, jump)
	assert_gt(_wolf.velocity_y, speed, "there is no third one")
	_step(120)
	assert_true(_wolf.is_on_floor())
	assert_false(_wolf.has_air_jumped)
	_wolf.floor_id = LaunchFighter.BASE_FLOOR
	_wolf.y = LaunchStage.BASE_Y
	var drop := FighterCommand.new()
	drop.drop = true
	_step(1, drop)
	assert_eq(_wolf.y, LaunchStage.BASE_Y)


func test_walking_past_the_edge_falls() -> void:
	_wolf.x = LaunchStage.BASE_LEFT + 1000
	var left := FighterCommand.new()
	left.move = -1
	_step(20, left)
	assert_false(_wolf.is_on_floor())
	assert_eq(_wolf.facing, -1, "it looks where it goes")


func test_whoever_comes_back_under_the_edge_climbs_to_it() -> void:
	_wolf.x = LaunchStage.BASE_LEFT - 5 * LaunchStage.ART
	_wolf.y = LaunchStage.BASE_Y + 5 * LaunchStage.ART
	_wolf.floor_id = LaunchFighter.NO_FLOOR
	_wolf.velocity_y = 100
	var right := FighterCommand.new()
	right.move = 1
	_step(3, right)
	assert_eq(_wolf.floor_id, LaunchFighter.BASE_FLOOR)


func test_the_floors_that_turn_take_whoever_is_on_them() -> void:
	var id := LaunchStage.get_floors(_state.clock)[1]
	assert_true(LaunchStage.is_solid(id, _state.clock))
	var place := LaunchStage.get_place(id, _state.clock)
	_wolf.x = place.x
	_wolf.y = place.y - 500
	_wolf.floor_id = LaunchFighter.NO_FLOOR
	_step(10)
	assert_eq(_wolf.floor_id, id)
	var x := _wolf.x
	_step(60)
	assert_gt(_wolf.x, x + 50 * LaunchStage.UNITS)
	assert_eq(_wolf.y, LaunchStage.get_place(id, _state.clock).y)
	var drop := FighterCommand.new()
	drop.drop = true
	_step(1, drop)
	_step(80)
	assert_eq(_wolf.floor_id, LaunchFighter.BASE_FLOOR)


func test_there_is_always_a_floor_that_turns_out_of_the_pull() -> void:
	for beat in LaunchStage.ERA / LaunchStage.BEAT * 3:
		var clock := beat * LaunchStage.BEAT
		if LaunchStage.get_pull(clock) or clock % LaunchStage.ERA < LaunchStage.MAKE_TIME:
			continue
		var solid := LaunchStage.get_floors(clock).filter(LaunchStage.is_solid.bind(clock))
		assert_between(solid.size(), 1, 4, "beat %d" % beat)


func test_the_hole_warns_and_then_pulls() -> void:
	assert_true(LaunchStage.is_warning(LaunchStage.WARNING))
	assert_eq(LaunchStage.get_pull(LaunchStage.PULL - 1), 0)
	assert_eq(LaunchStage.get_pull(LaunchStage.PULL + 4000), LaunchStage.FULL_PULL)
	assert_eq(LaunchStage.get_pull(LaunchStage.ERA), 0)
	while not LaunchStage.get_pull(_state.clock):
		_step()
	var x := _wolf.x
	_step(120)
	assert_gt((_wolf.x - x) * _state.pull_side, 100 * LaunchStage.UNITS)
	var against := FighterCommand.new()
	against.move = -_state.pull_side
	x = _wolf.x
	_step(40, against)
	assert_lt((_wolf.x - x) * _state.pull_side, 0, "walking is enough to resist")


func test_a_small_hole_comes_and_the_big_one_takes_it() -> void:
	var sides: Array[int] = []
	for random_seed in range(1, 12):
		_state = _simulation.create_state(random_seed)
		var types: Array[LaunchEvent.Type] = []
		while _state.clock < 2 * LaunchStage.ERA:
			for event in _step():
				types.append(event.type)
				if event.type == LaunchEvent.Type.VISIT:
					sides.append(_state.visit_side)
		var visits := types.count(LaunchEvent.Type.VISIT)
		assert_between(visits, 1, 2, "at least once every two times")
		assert_eq(types.count(LaunchEvent.Type.MERGE), visits)
	assert_has(sides, -1)
	assert_has(sides, 1)


func test_the_small_hole_pulls_who_is_close_but_walking_is_enough() -> void:
	for side: int in [-1, 1]:
		before_each()
		while not _state.visit_side or LaunchStage.get_visit_time(_state.clock) < 5000:
			_state.had_visit = false
			_step()
		_state.visit_side = side
		_panda.x = LaunchStage.MIDDLE - side * 100 * LaunchStage.ART
		_wolf.x = LaunchStage.MIDDLE + side * 150 * LaunchStage.ART
		var far := _panda.x
		var close := _wolf.x
		_step(20)
		assert_eq(_panda.x, far, "the other side does not feel it")
		assert_gt((_wolf.x - close) * side, 5 * LaunchStage.ART)
		var against := FighterCommand.new()
		against.move = -side
		close = _wolf.x
		_step(20, against)
		assert_lt((_wolf.x - close) * side, 0)


func test_the_stage_has_the_style_of_one_of_the_fighters() -> void:
	var eagle: CharacterData = load("res://data/characters/eagle.tres")
	var fighters: Array[CharacterData] = [eagle, PANDA]
	var found: Array[ArtStyle.Kind] = []
	for random_seed in 10:
		found.append(LaunchFight.pick_style(fighters, random_seed))
	assert_has(found, ArtStyle.Kind.WATERCOLOR)
	assert_has(found, ArtStyle.Kind.FLAT)
	assert_does_not_have(found, ArtStyle.Kind.PIXEL)


func test_the_guard_breaks() -> void:
	var guard := FighterCommand.new()
	guard.block = true
	_step(1, null, guard)
	for i in LaunchSimulation.GUARD_HITS:
		assert_eq(_panda.status, LaunchFighter.Status.BLOCKING)
		_panda.x = _wolf.x + 130 * LaunchStage.UNITS
		var hit := FighterCommand.new()
		hit.attack = 1
		hit.attack_song_ms = (4 + i) * BEAT_MS
		_step(1, hit, guard)
		_step(29, null, guard)
	assert_eq(_panda.status, LaunchFighter.Status.HIT)
	assert_gt(_panda.guard_lock_steps, 0)


func test_the_same_commands_give_the_same_fight() -> void:
	var results: Array[Array] = []
	for time in 2:
		results.append(_play(7, [0.9, 0.5]).to_array())
	assert_eq(results[0], results[1])


func test_a_copy_changes_nothing_in_the_original() -> void:
	var other := _state.copy()
	assert_eq(other.to_array(), _state.to_array())
	other.fighters[0].x += 1
	assert_ne(other.to_array(), _state.to_array())


func test_the_cpu_finishes_its_fights() -> void:
	var wins := 0
	for random_seed in range(1, 7):
		var state := _play(random_seed, [0.95, 0.35])
		assert_eq(state.phase, LaunchState.Phase.END, "seed %d" % random_seed)
		wins += int(state.winner == 0)
		var seconds := state.step / float(LaunchSimulation.STEPS_PER_SECOND)
		gut.p(
			(
				"seed %d: winner %d in %.0f s, lives %d and %d"
				% [
					random_seed,
					state.winner,
					seconds,
					state.fighters[0].lives,
					state.fighters[1].lives
				]
			)
		)
	assert_gt(wins, 3, "the one with more rhythm wins more")


func _play(random_seed: int, accuracies: Array[float]) -> LaunchState:
	var first_ms := roundi(SONG.first_beat * 1000.0)
	var judge := BeatJudge.new(SONG.bpm, first_ms, 90)
	var characters: Array[CharacterData] = [WOLF, PANDA]
	var simulation := LaunchSimulation.new(SONG.bpm, 4, [judge, judge], characters)
	var state := simulation.create_state(random_seed)
	var players: Array[LaunchCpu] = []
	for i in 2:
		var cpu := LaunchCpu.new(i, characters[i].attacks, judge, SONG)
		cpu.accuracy = accuracies[i]
		cpu.random.seed = random_seed * 10 + i
		players.append(cpu)
	while state.phase != LaunchState.Phase.END and state.step < 18_000:
		var song_ms := first_ms + state.step * 1000 / 60
		var commands: Array[FighterCommand] = []
		for player in players:
			commands.append(player.take_command(state, song_ms))
		simulation.advance(state, commands)
	return state


func _attack(attack: int, song_ms: int) -> void:
	var command := FighterCommand.new()
	command.attack = attack
	command.attack_song_ms = song_ms
	_step(1, command)


## The commands are only for the first step, unless they are to move or to block.
func _step(
	count := 1, wolf: FighterCommand = null, panda: FighterCommand = null
) -> Array[LaunchEvent]:
	var events: Array[LaunchEvent] = []
	for i in count:
		var commands: Array[FighterCommand] = []
		for one: FighterCommand in [wolf, panda]:
			commands.append(one if one else FighterCommand.new())
		events.append_array(_simulation.advance(_state, commands))
	return events


func _has(events: Array[LaunchEvent], type: LaunchEvent.Type) -> bool:
	return events.any(func(event: LaunchEvent) -> bool: return event.type == type)
