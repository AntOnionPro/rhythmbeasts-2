extends GutTest

const FIGHT_SCENE := preload("res://src/fight/fight_test.tscn")
const WOLF := preload("res://data/characters/wolf.tres")
const BPM := 150.0
## At that speed.
const BEAT_STEPS := 24
const SONGS: Array[SongData] = [
	preload("res://data/songs/cerezos_y_bambu.tres"),
	preload("res://data/songs/rapid_response.tres"),
	preload("res://data/songs/steel_resolve.tres"),
]

var _simulation: FightSimulation
var _state: FightState
var _step := 0
var _events: Array[FightEvent] = []


func before_each() -> void:
	MatchSetup.clear()
	_create(FightSimulation.Mode.MUSICAL)


func after_each() -> void:
	MatchSetup.clear()


func test_two_trades_in_a_row_start_it() -> void:
	_trade()
	assert_false(_state.clash.is_active, "only one")
	_trade()
	assert_true(_state.clash.is_active)
	assert_eq(_count(FightEvent.Type.CLASH_START), 1)


func test_attacking_almost_at_once_is_enough() -> void:
	for i in Clash.TRADES:
		_go_to_beat()
		_place()
		_advance(1, 0)
		_wait(3)
		_advance(0, 1)
		_wait(6)
	assert_true(_state.clash.is_active)


func test_other_hits_do_not_start_it() -> void:
	for i in 4:
		_go_to_beat()
		_advance(1, 0)
		_wait(6)
	assert_false(_state.clash.is_active, "only one attacks")
	_create(FightSimulation.Mode.MUSICAL)
	_trade()
	_wait(Clash.TRADE_MEMORY)
	_trade()
	assert_false(_state.clash.is_active, "too much time between them")
	_create(FightSimulation.Mode.MUSICAL)
	for i in 3:
		_go_to_beat()
		_wait(12)
		_place()
		_advance(1, 1)
		_wait(8)
	assert_false(_state.clash.is_active, "off the beat")
	_create(FightSimulation.Mode.MUSICAL)
	for i in 2:
		_go_to_beat()
		_place()
		_state.fighters[1].x += 300 * FightSimulation.UNITS_PER_PIXEL
		_advance(1, 1)
		_wait(6)
	assert_false(_state.clash.is_active, "too far")


func test_there_is_none_in_the_practice() -> void:
	_state = FightSimulation.create_state()
	_place()
	for i in 4:
		_trade()
	assert_false(_state.clash.is_active)


func test_the_damage_waits_until_the_end_and_so_does_the_time() -> void:
	_start_clash()
	var health := _state.fighters[0].health
	var time := _state.phase_steps
	for i in 6:
		_trade()
	assert_gt(_state.clash.damage, 0)
	assert_eq(_state.fighters[0].health, health)
	assert_eq(_state.phase_steps, time)


func test_who_misses_a_beat_receives_everything() -> void:
	_start_clash()
	var health := _state.fighters[1].health
	for i in 6:
		_trade()
	var damage := _state.clash.damage
	for i in 2:
		_go_to_beat()
		_advance(1, 0)
	_wait(4)
	var end := _find_end()
	assert_eq(end.fighter, 0)
	assert_gte(end.damage, damage)
	assert_eq(_state.fighters[1].health, health - end.damage)
	assert_eq(_state.fighters[1].status, FighterState.Status.LAUNCHED)
	assert_gt(_state.fighters[1].push_speed, 0, "away from the winner")
	assert_ne(_state.fighters[0].status, FighterState.Status.LAUNCHED)


func test_who_hits_off_the_beat_or_blocks_also_loses() -> void:
	for blocks: bool in [false, true]:
		_create(FightSimulation.Mode.MUSICAL)
		_start_clash()
		for i in 5:
			_trade()
		_go_to_beat()
		_advance(1, 1)
		_wait(11)
		if blocks:
			_advance(0, 0, true)
		else:
			_advance(1, 0)
		assert_eq(_find_end().fighter, 1)


func test_nobody_can_fail_while_getting_ready() -> void:
	_start_clash()
	_go_to_beat()
	_wait(11)
	_advance(1, 0, true)
	_wait(5)
	assert_true(_state.clash.is_active)


func test_if_nobody_fails_each_one_takes_half() -> void:
	for mode: FightSimulation.Mode in FightSimulation.Mode.values():
		_create(mode)
		_start_clash()
		var health := _state.fighters[0].health
		var beats := 0
		while _state.clash.is_active and beats < 40:
			_trade()
			beats += 1
		var end := _find_end()
		assert_eq(end.fighter, FightState.NOBODY)
		assert_between(beats, Clash.BEATS, Clash.BEATS + 2)
		assert_between(end.damage, 1, Clash.MAX_DAMAGE / 2)
		for fighter in _state.fighters:
			assert_eq(fighter.health, health - end.damage)
		assert_lt(_state.fighters[0].push_speed, 0)
		assert_gt(_state.fighters[1].push_speed, 0)


func test_in_a_free_fight_loses_who_stops() -> void:
	_create(FightSimulation.Mode.FREE)
	_start_clash()
	# Off the beat, but without stopping.
	for i in 12:
		_advance(1, 1)
		_wait(16)
	assert_true(_state.clash.is_active)
	for i in 3:
		_advance(0, 1)
		_wait(16)
	assert_eq(_find_end().fighter, 1)


func test_the_damage_has_a_limit() -> void:
	_create(FightSimulation.Mode.FREE)
	_start_clash()
	for i in 100:
		_advance(2, 2)
		_wait(1)
	assert_eq(_state.clash.damage, Clash.MAX_DAMAGE)


func test_the_next_one_has_to_wait() -> void:
	_start_clash()
	while _state.clash.is_active:
		_trade()
	_wait(Clash.LAUNCH_STEPS + 20)
	_place()
	for i in 4:
		_trade()
	assert_false(_state.clash.is_active)
	_wait(Clash.REST_BEATS * BEAT_STEPS)
	_place()
	_trade()
	_trade()
	assert_true(_state.clash.is_active)


func test_it_can_end_the_round_and_a_draw_is_repeated() -> void:
	_start_clash()
	for fighter in _state.fighters:
		fighter.health = 1
	while _state.clash.is_active:
		_trade()
	assert_eq(_state.phase, FightState.Phase.ROUND_END)
	assert_eq(_state.round_winner, FightState.NOBODY)
	_wait(MatchRules.ROUND_END_STEPS + 2)
	assert_eq(_state.round_number, 1)
	assert_eq(_state.clash.rest_beats, 0)


func test_a_copy_goes_on_the_same_way() -> void:
	_start_clash()
	for i in 5:
		_trade()
	var other := _state.copy()
	assert_eq(other.to_array(), _state.to_array())
	var original := _state
	var step := _step
	for i in 6:
		_trade()
	_state = other
	_step = step
	assert_ne(other.to_array(), original.to_array())
	for i in 6:
		_trade()
	assert_eq(other.to_array(), original.to_array())


func test_the_cpu_fails_less_the_harder_it_is() -> void:
	for is_musical: bool in [true, false]:
		var fails: Array[int] = []
		for difficulty in Settings.DIFFICULTIES:
			fails.append(_count_cpu_fails(difficulty.cpu, is_musical))
		assert_gt(fails[0], fails[1], "musical: %s, %s" % [is_musical, fails])
		assert_gte(fails[1], fails[2], "musical: %s, %s" % [is_musical, fails])


func test_every_song_has_its_build_up() -> void:
	for song in SONGS:
		var length := Clash.BEATS * BeatClock.seconds_per_beat(song.bpm)
		assert_almost_eq(song.clash_stream.get_length(), length, 0.03, song.resource_path)
		assert_between(length, 6.0, 8.0)


func test_the_song_gives_way_and_comes_back() -> void:
	for mode: FightSimulation.Mode in FightSimulation.Mode.values():
		MatchSetup.mode = mode
		var fight: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
		fight.set_physics_process(false)
		var music: Conductor = fight.get_node("%Music")
		var build_up: AudioStreamPlayer = fight.get_node("%ClashMusic")
		var volume := music.volume_db
		fight._state.clash.is_active = true
		await wait_process_frames(3)
		assert_false(build_up.playing, "it waits for the beat")
		assert_eq(music.volume_db, volume)
		fight._state.clash.beats = 1
		await wait_seconds(0.6)
		assert_true(build_up.playing)
		assert_true(music.playing, "it goes on in silence")
		assert_lt(music.volume_db, volume - 40.0)
		assert_true(fight.get_node("%ClashPanel").visible)
		assert_true(fight.get_node("%Comic/%Clash").visible)
		fight._state.clash = ClashState.new()
		await wait_seconds(0.8)
		assert_false(build_up.playing)
		assert_almost_eq(music.volume_db, volume, 0.01)
		assert_false(fight.get_node("%ClashPanel").visible)
		assert_false(fight.get_node("%Comic/%Clash").visible)
		assert_false(fight.get_node("%Shade").visible)
		fight.queue_free()
		await wait_process_frames(2)


func _count_cpu_fails(data: CpuData, is_musical: bool) -> int:
	var clash := CpuClash.new()
	clash.data = data
	clash.random = RandomNumberGenerator.new()
	clash.random.seed = 5
	var judge := BeatJudge.new(BPM, 0, Settings.DIFFICULTIES[Settings.NORMAL].window_ms)
	var fails := 0
	var idle := 0
	for step in range(1, 12_000):
		var command := clash.take_command(is_musical, float(step) / BEAT_STEPS, 400.0)
		idle = 0 if command.attack else idle + 1
		if is_musical:
			var timing := judge.judge(roundi(step * 1000.0 / 60.0))
			fails += int(command.attack > 0 and timing != BeatJudge.Timing.ON_TIME)
		else:
			fails += int(idle == Clash.IDLE_STEPS + 1)
	return fails


func _create(mode: FightSimulation.Mode) -> void:
	var rules := MatchRules.new(1)
	_simulation = FightSimulation.new(BeatJudge.new(BPM, 0, 80), WOLF.attacks, rules)
	_simulation.mode = mode
	_state = rules.create_match()
	_step = 0
	_events.clear()
	_wait(3)
	_place()


## Close enough to hit each other.
func _place() -> void:
	var middle := StageData.new().width * FightSimulation.UNITS_PER_PIXEL / 2
	for i in 2:
		_state.fighters[i].x = middle + (i * 2 - 1) * 70 * FightSimulation.UNITS_PER_PIXEL


func _start_clash() -> void:
	_trade()
	_trade()
	assert_true(_state.clash.is_active)


## Both attack on the next beat. A hit separates them, so they get close again.
func _trade() -> void:
	_go_to_beat()
	if not _state.clash.is_active:
		_place()
	_advance(1, 1)
	_wait(6)


func _go_to_beat() -> void:
	while (_step + 1) % BEAT_STEPS:
		_advance(0, 0)


func _wait(steps: int) -> void:
	for i in steps:
		_advance(0, 0)


func _advance(first: int, second: int, blocks := false) -> void:
	_step += 1
	var commands: Array[FighterCommand] = []
	for attack: int in [first, second]:
		var command := FighterCommand.new()
		command.attack = attack
		command.attack_song_ms = roundi(_step * 1000.0 / FightSimulation.STEPS_PER_SECOND)
		commands.append(command)
	commands[0].block = blocks
	@warning_ignore("integer_division")
	_events.append_array(_simulation.advance(_state, commands, _step / BEAT_STEPS))


func _count(type: FightEvent.Type) -> int:
	return _events.filter(func(event: FightEvent) -> bool: return event.type == type).size()


func _find_end() -> FightEvent:
	for event in _events:
		if event.type == FightEvent.Type.CLASH_END:
			return event
	fail_test("The clash has not ended")
	return FightEvent.new(FightEvent.Type.CLASH_END, FightState.NOBODY)
