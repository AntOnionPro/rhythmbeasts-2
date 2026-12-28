extends GutTest
## Differences between a musical fight and a free one.

const FIGHT_SCENE := preload("res://src/fight/fight_test.tscn")
const PX := FightSimulation.UNITS_PER_PIXEL
const MUSICAL := FightSimulation.Mode.MUSICAL
const FREE := FightSimulation.Mode.FREE
const WOLF: CharacterData = preload("res://data/characters/wolf.tres")
const LAVA: StageData = preload("res://data/stages/lava.tres")
const ERUPTION: SongPattern = preload("res://data/patterns/eruption.tres")
const BPM := 140
const WINDOWS_MS: Array[int] = [120, 80, 50]
const NORMAL_MS := 80
const OFF_BEAT_MS := 200
## Between a hit and the next one of somebody that presses without stopping.
const MASH_STEPS := 8
const FIGHT_STEPS := 60 * FightSimulation.STEPS_PER_SECOND

var _simulation: FightSimulation
var _state: FightState
var _player: FighterState
var _rival: FighterState
var _events: Array[FightEvent]


func before_each() -> void:
	MatchSetup.clear()
	_start(MUSICAL)


func after_each() -> void:
	MatchSetup.clear()


func test_an_off_beat_hit_is_weak_in_a_musical_fight() -> void:
	var start := _rival.x
	_hit(OFF_BEAT_MS)
	assert_eq(FighterState.MAX_HEALTH - _rival.health, WOLF.attacks[0].damage / 2)
	assert_eq(_rival.status, FighterState.Status.FREE, "it does not stun")
	assert_eq(_rival.x, start, "it does not push")
	assert_true(_get_hits()[0].is_weak)


func test_an_off_beat_hit_does_not_stop_the_attack_of_the_rival() -> void:
	_step(_attack(OFF_BEAT_MS))
	_step(null, _attack(0))
	_wait(12)
	assert_lt(_rival.health, FighterState.MAX_HEALTH)
	assert_eq(_player.status, FighterState.Status.HIT)


func test_off_beat_hits_do_not_wear_the_guard() -> void:
	var block := FighterCommand.new()
	block.block = true
	_step(_attack(OFF_BEAT_MS), block)
	for i in 12:
		_step(null, block)
	assert_eq(_events.back().type, FightEvent.Type.BLOCK)
	assert_eq(_rival.guard_hits, 0)


func test_only_a_hit_on_the_beat_can_be_chained() -> void:
	for on_time: bool in [true, false]:
		_start(MUSICAL)
		_step(_attack(0 if on_time else OFF_BEAT_MS))
		_wait_contact()
		_step(_attack(_get_beat_ms(1), 2))
		assert_eq(_player.attack, 2 if on_time else 1)


func test_only_the_first_press_of_each_beat_counts() -> void:
	for first: int in [-110, -40, 0]:
		_start(MUSICAL)
		_step(_attack(first))
		_step(_attack(20))
		_step(_attack(_get_beat_ms(1)))
		var timings := _get_timings()
		assert_eq(timings[0] == BeatJudge.Timing.ON_TIME, first > -NORMAL_MS)
		assert_eq(timings[1], BeatJudge.Timing.LATE, "the beat was used")
		assert_eq(timings[2], BeatJudge.Timing.ON_TIME, "another beat")


func test_pressing_without_stopping_loses_to_the_rhythm() -> void:
	for window in WINDOWS_MS:
		for start in MASH_STEPS:
			_start(MUSICAL, window)
			_fight(start)
			assert_eq(_player.health, 0, "%d ms, from the step %d" % [window, start])
			assert_gt(_rival.health, 0)


func test_the_beat_changes_nothing_in_a_free_fight() -> void:
	var results: Array = []
	for song_ms: int in [0, OFF_BEAT_MS]:
		_start(FREE)
		for i in 4:
			_get_close()
			_hit(song_ms)
		results.append([_rival.health, _rival.x, _rival.status_steps, _player.combo, _player.meter])
		for hit in _get_hits():
			assert_eq(hit.damage, WOLF.attacks[0].damage, "it does not grow")
		assert_false(_get_hits()[0].is_weak)
	assert_eq(results[0], results[1])
	assert_eq(_player.combo, 4)


func test_no_hit_is_chained_in_a_free_fight() -> void:
	_start(FREE)
	_step(_attack(0))
	_wait_contact()
	_step(_attack(_get_beat_ms(1), 2))
	assert_eq(_player.attack, 1)


func test_the_rival_can_answer_between_the_hits_of_a_free_fight() -> void:
	_start(FREE)
	var free_steps := 0
	for i in 120:
		_get_close()
		_step(_attack(i * 1000 / 60) if i % MASH_STEPS == 0 else null)
		if _get_hits() and _rival.status == FighterState.Status.FREE:
			free_steps += 1
	assert_gt(_get_hits().size(), 3)
	assert_gt(free_steps, _get_hits().size() * 3)


func test_every_hit_fills_the_bar_of_a_free_fight() -> void:
	_start(FREE)
	var hits := 0
	while _player.meter < SpecialMove.FULL and hits < 100:
		_get_close()
		_hit(OFF_BEAT_MS)
		hits += 1
	assert_eq(hits, 12)
	assert_gt(hits, WOLF.special.hits_to_fill)


func test_there_are_no_song_combos_in_a_free_fight() -> void:
	for mode: FightSimulation.Mode in [MUSICAL, FREE]:
		_start(mode, NORMAL_MS, LAVA)
		_play_pattern()
		var combos := _events.filter(
			func(event: FightEvent) -> bool: return event.type == FightEvent.Type.SONG_COMBO
		)
		assert_eq(combos.size(), 1 if mode == MUSICAL else 0)


func test_the_same_commands_give_the_same_result_in_each_mode() -> void:
	var results: Array = []
	for mode: FightSimulation.Mode in [MUSICAL, FREE]:
		for i in 2:
			_start(mode)
			_fight(3, 300)
			results.append(_state.to_array())
	assert_eq(results[0], results[1])
	assert_eq(results[2], results[3])
	assert_ne(results[0], results[2])


func test_the_copy_remembers_the_beat_that_was_used() -> void:
	_step(_attack(0))
	assert_eq(_state.copy().to_array(), _state.to_array())
	_state = _state.copy()
	_step(_attack(10))
	assert_eq(_get_timings()[1], BeatJudge.Timing.LATE)


func test_a_free_fight_shows_nothing_about_the_rhythm() -> void:
	var scenes: Array[Node2D] = []
	for mode: FightSimulation.Mode in [MUSICAL, FREE]:
		MatchSetup.mode = mode
		var scene: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
		scene.set_physics_process(false)
		scene._start_match()
		scenes.append(scene)
		var is_musical := mode == MUSICAL
		assert_eq(scene.get_node("%TimingMeter").visible, is_musical)
		var press := FightEvent.new(FightEvent.Type.PRESS, 0)
		press.timing = BeatJudge.Timing.ON_TIME
		scene._show_event(press)
		assert_eq(scene.get_node("%TimingMeter").get_hit_count(), 1 if is_musical else 0)
		var fighter := FighterState.new()
		fighter.combo = 5
		scene.get_node("%PlayerHud").show_state(fighter)
		var combo: String = scene.get_node("%PlayerHud").get_node("%ComboLabel").text
		assert_eq("X" in combo, is_musical)
	var volumes := scenes.map(
		func(scene: Node2D) -> float: return scene.get_node("%Music").volume_db
	)
	assert_eq(volumes[0] - volumes[1], 10.0)
	assert_eq(scenes[1].get_node("%Music").bus, &"Music", "the settings also change it")


func test_the_practice_is_musical_and_the_fight_keeps_its_mode() -> void:
	MatchSetup.mode = FREE
	var scene: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
	assert_eq(scene._simulation.mode, FREE)
	scene._switch_practice()
	assert_eq(scene._simulation.mode, MUSICAL)
	assert_true(scene.get_node("%TimingMeter").visible)
	scene._switch_practice()
	assert_eq(scene._simulation.mode, FREE)
	scene._start_match()
	assert_eq(scene._simulation.mode, FREE, "rematch")


func test_the_results_of_a_free_fight_have_no_rhythm() -> void:
	for has_rhythm: bool in [true, false]:
		var scene: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
		var results: MatchResults = scene.get_node("%Results")
		scene._state.round_winner = 0
		results.open(scene._state, MatchStats.new(), has_rhythm)
		var titles := results._rows.map(func(row: Array) -> String: return row[0])
		assert_eq("A TIEMPO" in titles, has_rhythm)
		assert_has(titles, "DAÑO RECIBIDO")
		assert_true(results._rows.back().size() == 3)


func test_a_weak_hit_is_seen() -> void:
	var scene: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
	scene.set_physics_process(false)
	var spark: WeakSpark = scene.get_node("%WeakSpark")
	var hit := FightEvent.new(FightEvent.Type.HIT, 0)
	hit.attack = 1
	scene._show_event(hit)
	assert_false(spark.visible)
	hit.is_weak = true
	scene._show_event(hit)
	assert_true(spark.visible)
	await wait_seconds(WeakSpark.TIME + 0.1)
	assert_false(spark.visible)


func _start(mode: FightSimulation.Mode, window_ms := NORMAL_MS, stage := StageData.new()) -> void:
	# The rival is always judged with the normal window.
	_simulation = FightSimulation.new(
		BeatJudge.new(BPM, 0, window_ms),
		WOLF.attacks,
		MatchRules.new(0),
		stage,
		BeatJudge.new(BPM, 0, NORMAL_MS)
	)
	_simulation.set_characters([WOLF, WOLF] as Array[CharacterData])
	_simulation.mode = mode
	_state = FightSimulation.create_state(stage)
	# The practice fills the bar and the health.
	_state.phase = FightState.Phase.FIGHT
	_state.phase_steps = FIGHT_STEPS * 2
	_player = _state.fighters[0]
	_rival = _state.fighters[1]
	_events = []
	_get_close()


## The player presses without stopping and the rival once in each beat, up to 30 ms off it.
func _fight(first_step: int, steps := FIGHT_STEPS) -> void:
	var beat := 1
	for i in steps:
		if not _player.health or not _rival.health:
			return
		var player := FighterCommand.new()
		@warning_ignore("integer_division")
		var song_ms := i * 1000 / FightSimulation.STEPS_PER_SECOND
		if i % MASH_STEPS == first_step:
			player = _attack(song_ms)
		var rival := FighterCommand.new()
		if song_ms >= _get_beat_ms(beat) + (beat % 3 - 1) * 30:
			rival = _attack(song_ms)
			beat += 1
		player.move = signi(_rival.x - _player.x)
		rival.move = -player.move
		_step(player, rival)


func _play_pattern() -> void:
	var step := 0
	for i in ERUPTION.notes.size():
		@warning_ignore("integer_division")
		var song_ms := ERUPTION.notes[i] * 30_000 / BPM
		@warning_ignore("integer_division")
		while step < song_ms * FightSimulation.STEPS_PER_SECOND / 1000:
			_step()
			step += 1
		_get_close()
		_step(_attack(song_ms, 2 if i == ERUPTION.notes.size() - 1 else 1))
		step += 1
	_wait(12)


func _get_close() -> void:
	_player.x = _rival.x - FightSimulation.BODY_WIDTH - 5 * PX


func _get_beat_ms(beat: int) -> int:
	@warning_ignore("integer_division")
	return beat * 60_000 / BPM


func _attack(song_ms: int, number := 1) -> FighterCommand:
	var command := FighterCommand.new()
	command.attack = number
	command.attack_song_ms = song_ms
	return command


func _hit(song_ms: int) -> void:
	_step(_attack(song_ms))
	_wait(25)


func _wait_contact() -> void:
	for i in 20:
		if _player.attack_contact == FighterState.Contact.HIT:
			return
		_step()


func _wait(steps: int) -> void:
	for i in steps:
		_step()


func _step(player: FighterCommand = null, rival: FighterCommand = null) -> void:
	var commands: Array[FighterCommand] = [
		player if player else FighterCommand.new(), rival if rival else FighterCommand.new()
	]
	_events.append_array(_simulation.advance(_state, commands))


func _get_hits() -> Array[FightEvent]:
	return _events.filter(func(event: FightEvent) -> bool: return event.type == FightEvent.Type.HIT)


func _get_timings() -> Array:
	return (
		_events
		. filter(func(event: FightEvent) -> bool: return event.type == FightEvent.Type.PRESS)
		. map(func(event: FightEvent) -> BeatJudge.Timing: return event.timing)
	)
