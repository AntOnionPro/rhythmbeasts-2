extends GutTest

const PANDA: CharacterData = preload("res://data/characters/panda.tres")
const WOLF: CharacterData = preload("res://data/characters/wolf.tres")
const CHERRY: StageData = preload("res://data/stages/cherry.tres")
const LAVA: StageData = preload("res://data/stages/lava.tres")
const PETALS: SongPattern = preload("res://data/patterns/petals.tres")
const PX := FightSimulation.UNITS_PER_PIXEL
const BPM := 150
const STEPS_PER_BEAT := 24
## Half of the bar.
const FAN_COST := 600

var _simulation: FightSimulation
var _state: FightState
var _panda: FighterState
var _wolf: FighterState
var _events: Array[FightEvent] = []


func before_each() -> void:
	_open(LAVA)


func test_it_walks_and_runs_slower() -> void:
	_simulation.set_characters([WOLF, PANDA] as Array[CharacterData])
	var start_x := _panda.x
	_step(_move(1), _move(-1))
	var usual := _panda.x - start_x
	assert_eq(usual, FightSimulation.WALK_SPEED)
	_open(LAVA)
	start_x = _panda.x
	_step(_move(1))
	assert_eq(_panda.x - start_x, usual * 85 / 100)
	_panda.running = true
	_panda.last_move = 1
	start_x = _panda.x
	_step(_move(1))
	assert_eq(_panda.x - start_x, FightSimulation.RUN_SPEED * 85 / 100)


func test_the_thrust_reaches_farther_and_the_smash_hurts_more_than_the_others() -> void:
	assert_gt(PANDA.attacks[0].reach, WOLF.attacks[0].reach)
	assert_gt(PANDA.attacks[0].startup_steps, WOLF.attacks[0].startup_steps)
	assert_gt(PANDA.attacks[1].damage, WOLF.attacks[1].damage)
	assert_gt(PANDA.attacks[1].knockback, WOLF.attacks[1].knockback)


func test_each_key_throws_its_fan_for_half_a_bar() -> void:
	_panda.meter = SpecialMove.FULL
	_press(SpecialMove.Hand.SECOND)
	_wait(PANDA.special.startup_steps + 1)
	assert_eq(_panda.fans[1].status, FanState.Status.FLYING)
	assert_eq(_panda.fans[0].status, FanState.Status.HELD)
	assert_eq(_panda.meter, SpecialMove.FULL - FAN_COST)
	_wait(PANDA.special.recovery_steps)
	_press(SpecialMove.Hand.FIRST)
	_wait(PANDA.special.startup_steps + 1)
	assert_eq(_panda.fans[0].status, FanState.Status.FLYING)
	assert_eq(_panda.meter, 0)
	_wait(100)
	assert_eq(_wolf.health, FighterState.MAX_HEALTH - 60)


func test_it_needs_the_bar_and_the_fan() -> void:
	_panda.meter = FAN_COST - 1
	_press(SpecialMove.Hand.FIRST)
	assert_eq(_panda.status, FighterState.Status.FREE)
	_panda.meter = SpecialMove.FULL
	_panda.fans[0].status = FanState.Status.LANDED
	_panda.fans[0].x = _wolf.x
	_panda.fans[0].y = _wolf.y
	_press(SpecialMove.Hand.FIRST)
	assert_eq(_panda.status, FighterState.Status.FREE)
	assert_eq(_panda.meter, SpecialMove.FULL)


func test_the_bar_is_not_spent_if_it_is_hit_before_throwing() -> void:
	_panda.meter = SpecialMove.FULL
	_press(SpecialMove.Hand.FIRST)
	_simulation._interrupt(_panda, 10)
	_wait(40)
	assert_eq(_panda.meter, SpecialMove.FULL)
	assert_eq(_panda.fans[0].status, FanState.Status.HELD)


func test_the_fan_can_be_blocked_or_jumped() -> void:
	_throw()
	var guard := FighterCommand.new()
	guard.block = true
	for i in 60:
		_step(null, guard)
	assert_between(_wolf.health, FighterState.MAX_HEALTH - 29, FighterState.MAX_HEALTH)
	_open(LAVA)
	_throw()
	_wolf.y -= 400 * PX
	_wolf.on_floor = false
	_wolf.velocity_y = -FightSimulation.JUMP_SPEED
	_wait(60)
	assert_eq(_wolf.health, FighterState.MAX_HEALTH)


func test_the_fan_falls_and_waits_to_be_picked_up() -> void:
	_wolf.x = 100 * PX
	_panda.x = 400 * PX
	_panda.facing = 1
	_panda.fans[0].status = FanState.Status.FLYING
	_panda.fans[0].x = _panda.x
	_panda.fans[0].y = _panda.y - 100 * PX
	_panda.fans[0].speed = 2200
	_wait(300)
	var fan := _panda.fans[0]
	assert_eq(fan.status, FanState.Status.LANDED)
	assert_eq(fan.y, _panda.y)
	assert_between(fan.x - _panda.x, 1280 * PX, 1500 * PX)
	assert_eq(_wolf.health, FighterState.MAX_HEALTH)
	_wolf.x = fan.x + 10 * PX
	_step()
	assert_eq(fan.status, FanState.Status.LANDED, "the rival does not take it")
	_wolf.x = 100 * PX
	_panda.x = fan.x - 40 * PX
	_step()
	assert_eq(_panda.fans[0].status, FanState.Status.HELD)


func test_the_fans_go_back_alone_only_in_the_cherry_stage() -> void:
	for stage: StageData in [LAVA, CHERRY]:
		_open(stage)
		var fan := _panda.fans[1]
		fan.status = FanState.Status.LANDED
		fan.x = _panda.x + 900 * PX
		fan.y = _panda.y
		_wait(170)
		assert_eq(fan.status, FanState.Status.LANDED)
		_wait(10 + FanMove.RETURN_STEPS)
		var expected := FanState.Status.HELD if stage == CHERRY else FanState.Status.LANDED
		assert_eq(fan.status, expected, stage.title)


func test_a_flying_fan_does_not_hurt_when_the_round_ends() -> void:
	_throw()
	_state.phase = FightState.Phase.ROUND_END
	_state.phase_steps = 1000
	_wait(120)
	assert_eq(_wolf.health, FighterState.MAX_HEALTH)
	assert_eq(_panda.fans[0].status, FanState.Status.LANDED)


func test_its_combo_makes_the_drum_sound_three_times_and_blows_petals() -> void:
	_dance()
	assert_eq(_panda.status, FighterState.Status.DANCING)
	var health := _wolf.health
	_events.clear()
	_wait(STEPS_PER_BEAT * 9)
	assert_eq(_count(FightEvent.Type.DRUM), 3)
	assert_eq(_count(FightEvent.Type.PETALS), 3)
	assert_eq(health - _wolf.health, 75)
	assert_eq(_panda.status, FighterState.Status.FREE)
	assert_eq(_state.gusts.size(), 0)


func test_the_petals_cannot_be_blocked_but_they_can_be_jumped() -> void:
	_dance()
	var health := _wolf.health
	var guard := FighterCommand.new()
	guard.block = true
	for i in STEPS_PER_BEAT * 9:
		_step(null, guard)
	assert_eq(health - _wolf.health, 75)
	_open(CHERRY)
	_dance()
	health = _wolf.health
	for i in STEPS_PER_BEAT * 9:
		var command := FighterCommand.new()
		command.jump = _state.gusts.any(
			func(gust: PetalGust) -> bool: return absi(_wolf.x - gust.x) < 500 * PX
		)
		_step(null, command)
	assert_eq(_wolf.health, health)


func test_the_combo_is_only_of_the_panda_in_the_cherry_stage() -> void:
	assert_eq(CHERRY.get_patterns(PANDA), [PETALS] as Array[SongPattern])
	assert_eq(CHERRY.get_patterns(WOLF).size(), 0)
	assert_eq(LAVA.get_patterns(PANDA).size(), 0)


func test_the_petals_protect_it_while_it_dances() -> void:
	_dance()
	_wolf.status = FighterState.Status.FREE
	_wolf.x = _panda.x + FightSimulation.BODY_WIDTH + 10 * PX
	var command := FighterCommand.new()
	command.attack = 1
	_step(null, command)
	_wait(12)
	assert_eq(_panda.health, FighterState.MAX_HEALTH)
	assert_eq(_panda.status, FighterState.Status.DANCING)


func test_the_state_keeps_the_fans_and_the_dance() -> void:
	_dance()
	_wait(STEPS_PER_BEAT * 2 + 5)
	_panda.fans[0].x = 1234
	assert_gt(_state.gusts.size(), 0)
	var other := _state.copy()
	assert_eq(other.to_array(), _state.to_array())
	other.gusts[0].x += 1
	other.fighters[0].fans[0].x += 1
	assert_ne(other.gusts[0].x, _state.gusts[0].x)
	assert_eq(_panda.fans[0].x, 1234)


func test_it_sits_when_it_is_still() -> void:
	assert_eq(PandaFrames.get_seated_frame(2, 0.5), 2)
	assert_eq(PandaFrames.get_seated_frame(2, 1.05), PandaFrames.SIT)
	assert_eq(PandaFrames.get_seated_frame(2, 3.0), PandaFrames.SEATED + 2)
	assert_eq(PandaFrames.get_seated_frame(FighterFrames.BLINK, 3.0), PandaFrames.SEATED_BLINK)
	assert_eq(PandaFrames.get_seated_frame(6, 5.0), 6, "eating")


func test_the_cpu_throws_its_fans_picks_them_up_and_jumps_the_petals() -> void:
	var cpu := _create_cpu(PANDA, 0)
	_panda.meter = SpecialMove.FULL
	var has_thrown := false
	var has_picked := false
	for i in 1800:
		var was_out := _panda.fans[0].status == FanState.Status.LANDED
		_step(cpu.take_command(_state))
		(cpu.conductor as FakeConductor).steps += 1
		has_thrown = has_thrown or _panda.fans[0].status == FanState.Status.FLYING
		has_picked = has_picked or (was_out and _panda.fans[0].status == FanState.Status.HELD)
	assert_true(has_thrown and has_picked, "%s %s" % [has_thrown, has_picked])
	_open(CHERRY)
	_dance()
	var health := _wolf.health
	cpu = _create_cpu(WOLF, 1)
	for i in STEPS_PER_BEAT * 9:
		_step(null, cpu.take_command(_state))
		(cpu.conductor as FakeConductor).steps += 1
	assert_gt(_wolf.health, health - 75)


class FakeConductor:
	extends Conductor
	var steps := 0

	func get_song_position() -> float:
		return first_beat + float(steps) / FightSimulation.STEPS_PER_SECOND

	func get_beat_position() -> float:
		return float(steps) / STEPS_PER_BEAT


func _create_cpu(character: CharacterData, index: int) -> CpuController:
	var cpu: CpuController = autofree(CpuController.new())
	cpu.conductor = autofree(FakeConductor.new())
	cpu.conductor.bpm = BPM
	cpu.data = CpuData.new()
	cpu.data.defense = 1.0
	cpu.data.special_chance = 1.0
	cpu.attacks = character.attacks
	cpu.special = character.special
	cpu.stage = LAVA if index == 0 else CHERRY
	cpu.fighter_index = index
	cpu.random.seed = 36
	return cpu


func _open(stage: StageData) -> void:
	_simulation = FightSimulation.new(
		BeatJudge.new(BPM, 0, 80), PANDA.attacks, MatchRules.new(0), stage
	)
	_simulation.set_characters([PANDA, WOLF] as Array[CharacterData])
	_events.clear()
	_state = FightSimulation.create_state(stage)
	_panda = _state.fighters[0]
	_wolf = _state.fighters[1]
	_state.phase = FightState.Phase.FIGHT
	_state.phase_steps = 100_000
	@warning_ignore("integer_division")
	var middle := stage.width / 2 * PX
	_panda.x = middle - 300 * PX
	_wolf.x = middle + 300 * PX


## Hits on each note of its combo, with the rival always close.
func _dance() -> void:
	_open(CHERRY)
	for note in PETALS.notes:
		@warning_ignore("integer_division")
		var at := STEPS_PER_BEAT + note * STEPS_PER_BEAT / 2
		while _state.step < at:
			_step()
		_wolf.x = _panda.x + FightSimulation.BODY_WIDTH + 20 * PX
		var command := FighterCommand.new()
		command.attack = 1
		@warning_ignore("integer_division")
		command.attack_song_ms = at * 1000 / FightSimulation.STEPS_PER_SECOND
		_step(command)
	while _panda.status != FighterState.Status.DANCING and _state.step < 400:
		_step()
	_wolf.x = _panda.x + 500 * PX


func _step(player: FighterCommand = null, rival: FighterCommand = null) -> void:
	var commands: Array[FighterCommand] = [
		player if player else FighterCommand.new(), rival if rival else FighterCommand.new()
	]
	@warning_ignore("integer_division")
	var beat := _state.step / STEPS_PER_BEAT
	_events.append_array(_simulation.advance(_state, commands, beat))


func _wait(steps: int) -> void:
	for i in steps:
		_step()


func _press(key: SpecialMove.Hand) -> void:
	var command := FighterCommand.new()
	command.special = key
	_step(command)


func _throw() -> void:
	_panda.meter = SpecialMove.FULL
	_press(SpecialMove.Hand.FIRST)
	_wait(PANDA.special.startup_steps + 1)


func _move(side: int) -> FighterCommand:
	var command := FighterCommand.new()
	command.move = side
	return command


func _count(type: FightEvent.Type) -> int:
	return _events.filter(func(event: FightEvent) -> bool: return event.type == type).size()
