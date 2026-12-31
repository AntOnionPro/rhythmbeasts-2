extends GutTest

const PIXEL := FightSimulation.UNITS_PER_PIXEL
const LAVA: StageData = preload("res://data/stages/lava.tres")
const ERUPTION: SongPattern = preload("res://data/patterns/eruption.tres")
const WOLF: CharacterData = preload("res://data/characters/wolf.tres")
const PANDA: CharacterData = preload("res://data/characters/panda.tres")
const ATTACKS: Array[AttackData] = [
	preload("res://data/attacks/wolf_attack_1.tres"),
	preload("res://data/attacks/wolf_attack_2.tres"),
]
const BPM := 140
const HARD_MS := 50
const EASY_MS := 120
## Its normal damage, with the last one stronger, and the extra one.
const HITS_DAMAGE := 75

var _simulation: FightSimulation
var _state: FightState
var _player: FighterState
var _rival: FighterState
var _events: Array[FightEvent]
var _timings: Array[BeatJudge.Timing]
## Attack of the last note that is played.
var _last_attack := 2


func before_each() -> void:
	_last_attack = 2
	_start(LAVA, 80)


func test_the_whole_rhythm_gives_extra_damage_and_bursts() -> void:
	_play(ERUPTION.notes)
	assert_eq(_timings.count(BeatJudge.Timing.ON_TIME), 6)
	assert_eq(_count(FightEvent.Type.SONG_COMBO), 1)
	assert_eq(FighterState.MAX_HEALTH - _rival.health, HITS_DAMAGE + ERUPTION.bonus_damage)
	assert_eq(_player.combo, 6)
	assert_gt(_state.burst_steps, 0)
	assert_eq(_state.burst_y, LAVA.floor_y * PIXEL)
	assert_lt(_rival.y, _state.burst_y, "it flies")
	_advance(PatternTracker.BURST_STEPS + 1)
	assert_eq(_state.burst_steps, 0)
	assert_true(_rival.on_floor)
	assert_eq(_rival.status, FighterState.Status.FREE)


func test_it_works_from_any_beat_and_with_any_window() -> void:
	for window_ms: int in [HARD_MS, 80, EASY_MS]:
		for first: int in [0, 1, 3]:
			for error_ms: int in [-HARD_MS + 1, 0, HARD_MS - 1]:
				_start(LAVA, window_ms)
				_play(ERUPTION.notes, first, error_ms)
				var text := "window %d, beat %d, error %d" % [window_ms, first, error_ms]
				assert_eq(_count(FightEvent.Type.SONG_COMBO), 1, text)


func test_it_can_start_after_other_hits() -> void:
	_play([0, 2, 4, 6, 8, 10, 11, 12] as Array[int])
	assert_eq(_count(FightEvent.Type.SONG_COMBO), 1)


func test_between_two_beats_only_counts_where_it_is_expected() -> void:
	_play([0, 1] as Array[int])
	assert_ne(_timings[1], BeatJudge.Timing.ON_TIME)
	_start(LAVA, EASY_MS)
	_play([0, 1, 2, 3, 4, 5, 6, 7, 8] as Array[int])
	assert_eq(_count(FightEvent.Type.SONG_COMBO), 0, "pressing all the time")
	_start(StageData.new(), 80)
	_play(ERUPTION.notes)
	assert_eq(_count(FightEvent.Type.SONG_COMBO), 0, "other stage")
	assert_ne(_timings[4], BeatJudge.Timing.ON_TIME)


func test_it_is_only_of_the_wolf() -> void:
	_start(LAVA, 80, PANDA)
	_play(ERUPTION.notes)
	assert_eq(_count(FightEvent.Type.SONG_COMBO), 0)
	assert_ne(_timings[4], BeatJudge.Timing.ON_TIME)
	assert_eq(LAVA.get_patterns(WOLF), [ERUPTION] as Array[SongPattern])


func test_following_the_beat_is_not_enough() -> void:
	_play([0, 2, 4, 6, 8, 10, 12] as Array[int])
	assert_eq(_timings.count(BeatJudge.Timing.ON_TIME), 7)
	assert_eq(_count(FightEvent.Type.SONG_COMBO), 0)


func test_a_blocked_hit_stops_it() -> void:
	_play(ERUPTION.notes, 0, 0, 2)
	assert_eq(_count(FightEvent.Type.BLOCK), 1)
	assert_eq(_count(FightEvent.Type.SONG_COMBO), 0)


func test_losing_the_combo_forgets_the_hits() -> void:
	# With the other one it would be a combo of always the same keys.
	_last_attack = 1
	_play([0, 2, 4] as Array[int])
	assert_eq(PatternTracker.get_progress(_player, ERUPTION), 3)
	_advance(FightSimulation.COMBO_IDLE_STEPS + 30)
	assert_eq(PatternTracker.get_progress(_player, ERUPTION), 0)


func test_it_can_be_repeated_and_continued_in_the_middle() -> void:
	_last_attack = 1
	_play([0, 2, 4, 6] as Array[int])
	var saved := _state.copy()
	_player = _state.fighters[0]
	_play([7, 8] as Array[int])
	var expected := _state.to_array()
	_state = saved
	_player = _state.fighters[0]
	_rival = _state.fighters[1]
	_play([7, 8] as Array[int])
	assert_eq(_state.to_array(), expected)
	assert_eq(_count(FightEvent.Type.SONG_COMBO), 2)


func test_the_judge_knows_the_halves() -> void:
	var judge := BeatJudge.new(120, 100, 150)
	assert_eq(judge.get_half_beat(100), 0)
	assert_eq(judge.get_half_beat(360), 1)
	assert_eq(judge.get_half_beat(-160), -1)
	assert_eq(judge.get_beat(590), 1)
	assert_eq(judge.get_offset_ms(360, true), 10)
	assert_eq(judge.judge(225, true), BeatJudge.Timing.ON_TIME)
	assert_eq(judge.judge(224, true), BeatJudge.Timing.EARLY, "never more than a quarter")


func test_the_guide_appears_when_it_is_discovered() -> void:
	DirAccess.remove_absolute(Progress.path)
	Progress.restore()
	MatchSetup.clear()
	MatchSetup.stage = LAVA
	var scene: Node2D = add_child_autofree(
		(load("res://src/fight/fight_test.tscn") as PackedScene).instantiate()
	)
	scene.set_physics_process(false)
	var guide: PatternGuide = scene.get_node("%PatternGuide")
	scene._show_state()
	assert_false(guide.visible)
	var event := FightEvent.new(FightEvent.Type.SONG_COMBO, 0)
	event.pattern = ERUPTION
	scene._show_event(event)
	scene._show_state()
	assert_true(guide.visible)
	Progress.restore()
	assert_true(Progress.is_unlocked(ERUPTION.stamp))
	scene._state.fighters[0].pattern_hits = [10, 12, 14] as Array[int]
	scene._show_state()
	assert_eq(scene.get_node("%TimingMeter").half_beats, [8.5] as Array[float])
	DirAccess.remove_absolute(Progress.path)
	Progress.restore()
	MatchSetup.clear()


func _start(stage: StageData, window_ms: int, character := WOLF) -> void:
	_simulation = FightSimulation.new(
		BeatJudge.new(BPM, 0, window_ms), ATTACKS, MatchRules.new(0), stage
	)
	_simulation.set_characters([character, character] as Array[CharacterData])
	_state = FightSimulation.create_state(stage)
	_player = _state.fighters[0]
	_rival = _state.fighters[1]
	_player.x = 1000 * PIXEL
	_rival.x = _player.x + FightSimulation.BODY_WIDTH + 20 * PIXEL
	_events = []
	_timings = []


## Presses in some half beats of the song, going forward all the time. The last one is the
## slow attack. The rival blocks the hit [param blocked].
func _play(notes: Array[int], first_beat := 0, error_ms := 0, blocked := -1) -> void:
	for i in notes.size():
		@warning_ignore("integer_division")
		var song_ms := (notes[i] + first_beat * 2) * 30_000 / BPM + error_ms
		@warning_ignore("integer_division")
		var step := maxi(song_ms + 1000, 0) * 60 / 1000
		var rival := FighterCommand.new()
		rival.block = i == blocked
		while _state.step < step:
			_step(FighterCommand.new(), rival)
		var command := FighterCommand.new()
		command.attack = _last_attack if i == notes.size() - 1 else 1
		command.attack_song_ms = song_ms
		_step(command, rival)
	_advance(9)


func _advance(steps: int) -> void:
	for i in steps:
		_step(FighterCommand.new(), FighterCommand.new())


func _step(player: FighterCommand, rival: FighterCommand) -> void:
	player.move = 1
	for event in _simulation.advance(_state, [player, rival] as Array[FighterCommand]):
		_events.append(event)
		if event.type == FightEvent.Type.PRESS:
			_timings.append(event.timing)


func _count(type: FightEvent.Type) -> int:
	return _events.filter(func(event: FightEvent) -> bool: return event.type == type).size()
