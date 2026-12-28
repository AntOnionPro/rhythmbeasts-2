extends GutTest

const PIXEL := FightSimulation.UNITS_PER_PIXEL
const FIRST_BEAT_MS := 410
const DATA: SpecialData = preload("res://data/specials/wolf_special.tres")
const LAVA: StageData = preload("res://data/stages/lava.tres")
const ATTACKS: Array[AttackData] = [
	preload("res://data/attacks/wolf_attack_1.tres"),
	preload("res://data/attacks/wolf_attack_2.tres"),
]
## Steps between two keys of somebody fast.
const FAST := 5

var _simulation: FightSimulation
var _state: FightState
var _player: FighterState
var _rival: FighterState
var _events: Array[FightEvent]
var _pressed := 0
## Each hit is on another beat, as only the first one of each beat counts.
var _beat := 0


func before_each() -> void:
	_start(StageData.new())


func test_only_hits_on_the_beat_of_a_combo_fill_the_bar() -> void:
	for i in 10:
		_player.x = _rival.x - FightSimulation.BODY_WIDTH
		_hit(FIRST_BEAT_MS)
		var filled := clampi(i - 1, 0, DATA.hits_to_fill)
		@warning_ignore("integer_division")
		assert_eq(_player.meter, SpecialMove.FULL * filled / DATA.hits_to_fill, "hit %d" % (i + 1))
	assert_eq(_player.meter, SpecialMove.FULL)
	_player.meter = 500
	_hit(FIRST_BEAT_MS + 200)
	assert_eq(_player.meter, 500, "off the beat it stays the same")
	_player.combo = 5
	var block := FighterCommand.new()
	block.block = true
	_hit(FIRST_BEAT_MS, block)
	assert_eq(_player.meter, 500, "blocked")
	assert_eq(_rival.meter, 0)


func test_takes_the_rival_far_and_nobody_moves_it() -> void:
	_player.meter = SpecialMove.FULL
	var start := _rival.x
	var escape := FighterCommand.new()
	escape.move = 1
	escape.jump = true
	escape.block = true
	# Before the first swipe it can still defend itself.
	_spam(DATA.startup_steps + 2)
	_spam(30, escape)
	assert_eq(_rival.status, FighterState.Status.HIT)
	assert_true(_rival.on_floor)
	_spam(DATA.duration_steps - 30 - DATA.startup_steps, escape)
	assert_gt(_rival.x - start, 1000 * PIXEL)
	assert_eq(_player.meter, 0)
	assert_between(FighterState.MAX_HEALTH - _rival.health, 50, 65)
	_advance(DATA.recovery_steps + 1)
	assert_eq(_player.status, FighterState.Status.FREE)
	assert_eq(_player.combo, 0)


func test_ends_without_the_other_key_and_keeps_the_rest() -> void:
	for keys: Array in [[], [SpecialMove.Hand.FIRST]]:
		before_each()
		_player.meter = SpecialMove.FULL
		_press(SpecialMove.Hand.FIRST)
		for i in DATA.max_gap_steps:
			_press(keys[0] if keys else SpecialMove.Hand.NONE)
		assert_false(SpecialMove.is_active(_player))
		assert_eq(_player.special_swipes, 1)
		assert_gt(_player.meter, SpecialMove.FULL / 2)


func test_any_amount_can_be_used() -> void:
	_press(SpecialMove.Hand.FIRST)
	assert_eq(_player.status, FighterState.Status.FREE, "empty")
	@warning_ignore("integer_division")
	_player.meter = SpecialMove.FULL / DATA.hits_to_fill
	_spam(30)
	assert_lt(_rival.health, FighterState.MAX_HEALTH)
	assert_eq(_player.meter, 0)


func test_blocking_from_the_start_is_better() -> void:
	_player.meter = SpecialMove.FULL
	var start := _rival.x
	var block := FighterCommand.new()
	block.block = true
	_advance(1, null, block)
	_spam(DATA.duration_steps, block)
	assert_eq(_rival.status, FighterState.Status.BLOCKING)
	assert_eq(_rival.guard_hits, 0)
	assert_between(FighterState.MAX_HEALTH - _rival.health, 15, 22)
	assert_between(_rival.x - start, 200 * PIXEL, 600 * PIXEL)


func test_missing_leaves_the_wolf_exposed() -> void:
	_player.meter = SpecialMove.FULL
	_rival.y -= 2000 * PIXEL
	_rival.on_floor = false
	_spam(20)
	assert_gt(_player.x, _rival.x, "it goes on below")
	_advance(DATA.max_gap_steps + 10)
	assert_eq(_player.status, FighterState.Status.SPECIAL)
	assert_false(SpecialMove.is_active(_player))
	assert_eq(_rival.health, FighterState.MAX_HEALTH)
	_advance(DATA.miss_steps)
	assert_eq(_player.status, FighterState.Status.FREE)


func test_goes_on_scratching_at_the_side_of_the_stage() -> void:
	_player.meter = SpecialMove.FULL
	var end := _state.fighters[1].x + 5000 * PIXEL
	_rival.x = end
	_advance(1)
	_player.x = _rival.x - FightSimulation.BODY_WIDTH
	var wall := _rival.x
	_spam(60)
	assert_eq(_rival.x, wall)
	assert_eq(_player.x, wall - FightSimulation.BODY_WIDTH)
	assert_true(SpecialMove.is_active(_player))
	assert_gt(_player.special_swipes, 7)


func test_both_fall_from_the_edge_of_a_floor() -> void:
	_start(LAVA)
	var floors: Array[Rect2i] = LAVA.platforms
	var found := 0
	for area in floors:
		var right := area.end.x * PIXEL
		var top := area.position.y * PIXEL
		if area.end.x > LAVA.width - 300 or area.position.y >= LAVA.floor_y or area.size.x < 400:
			continue
		if LAVA.get_floor_y(right + 100 * PIXEL, top) - top <= FightSimulation.STEP_HEIGHT:
			continue
		found += 1
		_start(LAVA)
		_player.meter = SpecialMove.FULL
		_player.x = right - 260 * PIXEL
		_rival.x = _player.x + FightSimulation.BODY_WIDTH
		for fighter: FighterState in [_player, _rival]:
			fighter.y = top
		# With the keys still pressed, it would start again when it lands.
		_spam(3)
		for i in 60:
			if SpecialMove.is_active(_player):
				_spam(1)
		assert_false(SpecialMove.is_active(_player))
		_advance(20)
		assert_gt(_player.y, top)
		assert_gt(_rival.y, top)
		assert_gt(_player.meter, 0)
	assert_gt(found, 0)


func test_two_at_the_same_time_stop_each_other() -> void:
	_player.meter = SpecialMove.FULL
	_rival.meter = SpecialMove.FULL
	var command := FighterCommand.new()
	command.special = SpecialMove.Hand.FIRST
	_advance(DATA.startup_steps + 2, command, command)
	assert_eq(_player.health, _rival.health)
	assert_lt(_player.health, FighterState.MAX_HEALTH)
	assert_false(SpecialMove.is_active(_player))
	assert_false(SpecialMove.is_active(_rival))
	assert_eq(_player.drag_speed, 0)


func test_the_lava_hurts_but_fills_the_bar() -> void:
	_start(LAVA)
	var area := LavaFalls.get_area(LAVA, 0)
	_player.x = area.get_center().x
	_player.y = area.end.y
	_state.beat = 0
	_state.fall_beats = [LavaFalls.FALLING_BEATS - 1, 90]
	_advance(1)
	assert_eq(_player.health, FighterState.MAX_HEALTH - LavaFalls.DAMAGE)
	assert_eq(_player.meter * 100, SpecialMove.FULL * 40)
	assert_eq(_player.hot_meter, _player.meter)
	_player.meter = SpecialMove.FULL
	SpecialMove.add_burn(_player, DATA)
	assert_eq(_player.meter, SpecialMove.FULL)
	assert_lt(_player.hot_meter, _player.meter)


func test_the_bar_is_kept_between_rounds_but_not_between_matches() -> void:
	var rules := MatchRules.new(10)
	_simulation = FightSimulation.new(
		BeatJudge.new(140, FIRST_BEAT_MS, 80), ATTACKS, rules, StageData.new(), null, DATA
	)
	_state = rules.create_match()
	_advance(11)
	_state.fighters[0].meter = 700
	_state.fighters[0].hot_meter = 300
	_state.fighters[1].health = 0
	_advance(MatchRules.ROUND_END_STEPS + 2)
	assert_eq(_state.round_number, 2)
	assert_eq(_state.fighters[0].meter, 700)
	assert_eq(_state.fighters[0].hot_meter, 300)
	assert_eq(rules.create_match().fighters[0].meter, 0)


func test_the_knockout_ends_the_move() -> void:
	_state.phase = FightState.Phase.FIGHT
	_state.phase_steps = 1000
	_player.meter = SpecialMove.FULL
	_rival.health = 7
	_spam(40)
	assert_eq(_rival.status, FighterState.Status.KO)
	assert_false(SpecialMove.is_active(_player))
	assert_gt(_player.meter, SpecialMove.FULL / 2)


func test_it_can_be_repeated_and_continued_in_the_middle() -> void:
	_player.meter = SpecialMove.FULL
	_spam(37)
	var saved := _state.copy()
	var key := _pressed
	_spam(100)
	var expected := _state.to_array()
	_state = saved
	_pressed = key
	_spam(100)
	assert_eq(_state.to_array(), expected)


func test_the_cpu_uses_it_and_is_faster_if_it_is_harder() -> void:
	var damages: Array[int] = []
	for level: String in ["easy", "normal", "hard"]:
		before_each()
		_player.meter = SpecialMove.FULL
		var cpu := _create_cpu(load("res://data/cpu/%s.tres" % level))
		for i in 1200:
			if not _player.meter or _player.special_rest:
				break
			_advance(1, cpu.take_command(_state))
		var swipes := _events.filter(
			func(event: FightEvent) -> bool:
				return event.type == FightEvent.Type.HIT and event.attack == SpecialMove.ATTACK
		)
		damages.append(swipes.size() * DATA.damage)
	assert_gt(damages[0], 20)
	assert_gt(damages[1], damages[0])
	assert_gt(damages[2], damages[1])


func test_the_cpu_stops_if_it_is_blocked_and_saves_a_small_bar() -> void:
	var cpu := _create_cpu(preload("res://data/cpu/hard.tres"))
	_player.meter = SpecialMove.FULL
	var block := FighterCommand.new()
	block.block = true
	SpecialMove.start(_player, SpecialMove.Hand.FIRST, DATA)
	_advance(1, null, block)
	for i in 40:
		_advance(1, cpu.take_command(_state), block)
	assert_gt(_player.meter, SpecialMove.FULL / 2)
	before_each()
	_player.meter = CpuController.SPECIAL_METER - 1
	assert_false(cpu._wants_special(_player, _rival))


## Without attacks on the beat nor blocks, only the special move is left.
func _create_cpu(base: CpuData) -> CpuController:
	var cpu: CpuController = autofree(CpuController.new())
	cpu.data = base.duplicate()
	cpu.data.aggression = 0.0
	cpu.data.defense = 0.0
	cpu.data.special_chance = 1.0
	cpu.conductor = autofree(Conductor.new())
	cpu.conductor.bpm = 140.0
	cpu.attacks = ATTACKS
	cpu.special = DATA
	cpu.fighter_index = 0
	# The song does not advance here, so it has to choose at once.
	cpu._target_beat = -1
	return cpu


func _start(stage: StageData) -> void:
	_simulation = FightSimulation.new(
		BeatJudge.new(140, FIRST_BEAT_MS, 80), ATTACKS, MatchRules.new(0), stage, null, DATA
	)
	_state = FightSimulation.create_state(stage)
	# Only the training fills the bar by itself.
	_state.phase = FightState.Phase.FIGHT
	_state.phase_steps = 100_000
	_player = _state.fighters[0]
	_rival = _state.fighters[1]
	_player.x = 400 * PIXEL
	_rival.x = _player.x + FightSimulation.BODY_WIDTH
	_events = []
	_pressed = 0


## Presses both keys in turns.
func _spam(steps: int, rival: FighterCommand = null) -> void:
	for i in steps:
		var command := FighterCommand.new()
		if _pressed % FAST == 0:
			@warning_ignore("integer_division")
			command.special = SpecialMove.Hand.FIRST + _pressed / FAST % 2 as SpecialMove.Hand
		_pressed += 1
		_advance(1, command, rival)


func _press(key: SpecialMove.Hand) -> void:
	var command := FighterCommand.new()
	command.special = key
	_advance(1, command)


func _hit(song_ms: int, rival: FighterCommand = null) -> void:
	_player.x = _rival.x - FightSimulation.BODY_WIDTH
	_advance(1, null, rival)
	var command := FighterCommand.new()
	command.attack = 1
	_beat += 1
	@warning_ignore("integer_division")
	command.attack_song_ms = song_ms + _beat * 60_000 / 140
	_advance(1, command, rival)
	_advance(22, null, rival)


func _advance(steps: int, player: FighterCommand = null, rival: FighterCommand = null) -> void:
	for i in steps:
		var commands: Array[FighterCommand] = [
			player if player else FighterCommand.new(), rival if rival else FighterCommand.new()
		]
		_events.append_array(_simulation.advance(_state, commands, _state.beat))


func test_the_wolf_uses_an_arm_in_each_swipe() -> void:
	_player.meter = SpecialMove.FULL
	var frames: Array[int] = []
	for i in 40:
		_spam(1)
		var frame := WolfFrames.get_special_frame(_player) - WolfFrames.SPECIAL
		if not frames or frames.back() != frame:
			frames.append(frame)
	assert_eq(frames.slice(0, 9), [0, 1, 2, 3, 4, 1, 2, 3, 4] as Array[int])
	_advance(DATA.max_gap_steps)
	assert_eq(WolfFrames.get_special_frame(_player), WolfFrames.SPECIAL + 5)
