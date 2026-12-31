extends GutTest

const EAGLE: CharacterData = preload("res://data/characters/eagle.tres")
const WOLF: CharacterData = preload("res://data/characters/wolf.tres")
const SKY: StageData = preload("res://data/stages/sky.tres")
const LAVA: StageData = preload("res://data/stages/lava.tres")
const HUNT: SongPattern = preload("res://data/patterns/hunt.tres")
const PX := FightSimulation.UNITS_PER_PIXEL
const BPM := 150
const STEPS_PER_BEAT := 24
## Half of the bar.
const WIND_COST := 600

var _simulation: FightSimulation
var _state: FightState
var _eagle: FighterState
var _wolf: FighterState
var _events: Array[FightEvent] = []


func before_each() -> void:
	_open(LAVA)


func test_it_jumps_twice_and_only_twice() -> void:
	var once := _get_top(1)
	var twice := _get_top(2)
	assert_gt(twice, once + 100 * PX)
	assert_eq(_get_top(3), twice)
	_open(StageData.new())
	_simulation.set_characters([WOLF, EAGLE] as Array[CharacterData])
	assert_eq(_jump(2), once, "the wolf cannot")


func test_it_glides_while_the_key_is_held() -> void:
	var usual := _get_fall_steps(false)
	var gliding := _get_fall_steps(true)
	assert_gt(gliding, usual * 3 / 2)
	assert_lt(gliding, usual * 3)
	_step()
	assert_false(_eagle.is_gliding, "on the floor")


func test_it_goes_higher_and_falls_slower_in_its_stage() -> void:
	var usual := _get_top(2)
	var steps := _get_fall_steps(true)
	assert_true(SKY.has_high_winds)
	assert_gt(_get_top(2, true), usual)
	assert_gt(_get_fall_steps(true, true), steps)


func test_it_attacks_while_it_goes_up_but_not_while_it_falls() -> void:
	_step(_order(0, true))
	_wait(5)
	_step(_attack(1))
	assert_eq(_eagle.attack, 1)
	_open(LAVA)
	_step(_order(0, true))
	while _eagle.velocity_y <= 0:
		_step()
	_step(_attack(1))
	assert_eq(_eagle.attack, 0)
	_open(LAVA)
	_simulation.set_characters([WOLF, EAGLE] as Array[CharacterData])
	_step(_order(0, true))
	while _eagle.velocity_y <= 0:
		_step()
	_step(_attack(1))
	assert_eq(_eagle.attack, 1, "the wolf can")


func test_the_gust_stuns_for_a_second_and_a_half_even_if_it_is_hit() -> void:
	_eagle.meter = SpecialMove.FULL
	_press(WindMove.STUN_KEY)
	_wait_for(FighterState.Status.STUNNED)
	assert_eq(_eagle.meter, SpecialMove.FULL - WIND_COST)
	assert_eq(_wolf.health, FighterState.MAX_HEALTH - 5)
	_wait(20)
	_eagle.x = _wolf.x - FightSimulation.BODY_WIDTH - 20 * PX
	_step(_attack(1), _order(1, true))
	_wait(10)
	assert_eq(_wolf.health, FighterState.MAX_HEALTH - 15)
	assert_eq(_wolf.status, FighterState.Status.STUNNED)
	assert_true(_wolf.on_floor)
	_wait(90 - 31)
	assert_eq(_wolf.status, FighterState.Status.STUNNED)
	_wait(2)
	assert_eq(_wolf.status, FighterState.Status.FREE)


func test_the_whirl_lifts_the_rival_who_can_be_hit_and_is_hurt_when_it_falls() -> void:
	_eagle.meter = WIND_COST
	_press(WindMove.LIFT_KEY)
	_wait_for(FighterState.Status.LIFTED)
	assert_eq(_eagle.meter, 0)
	assert_eq(_wolf.health, FighterState.MAX_HEALTH)
	_wait(20)
	assert_lt(_wolf.y, _eagle.y - 80 * PX)
	_eagle.x = _wolf.x - FightSimulation.BODY_WIDTH - 20 * PX
	_step(_attack(1))
	_wait(10)
	assert_eq(_wolf.health, FighterState.MAX_HEALTH - 10)
	assert_eq(_wolf.status, FighterState.Status.LIFTED)
	_wait(50)
	assert_eq(_wolf.health, FighterState.MAX_HEALTH - 30)
	assert_eq(_wolf.y, _eagle.y)
	_wait(20)
	assert_eq(_wolf.status, FighterState.Status.FREE)


func test_the_wind_can_be_blocked_and_dodged() -> void:
	for key: SpecialMove.Hand in [WindMove.LIFT_KEY, WindMove.STUN_KEY]:
		_open(LAVA)
		_eagle.meter = WIND_COST
		_press(key)
		var block := FighterCommand.new()
		block.block = true
		for i in 70:
			_step(null, block)
		assert_eq(_wolf.status, FighterState.Status.BLOCKING)
		assert_gt(_wolf.health, FighterState.MAX_HEALTH - 5)
	_open(LAVA)
	_eagle.meter = WIND_COST
	_press(WindMove.LIFT_KEY)
	for i in 70:
		_step(null, _order(1))
	assert_eq(_wolf.health, FighterState.MAX_HEALTH, "walking out of the whirl")
	_open(LAVA)
	_eagle.meter = WIND_COST
	_press(WindMove.STUN_KEY)
	while absi(_wolf.x - _eagle.wind.gust_x) > 300 * PX or not _eagle.wind.gust_speed:
		_step()
	_step(null, _order(0, true))
	_wait(40)
	assert_eq(_wolf.health, FighterState.MAX_HEALTH, "jumping the gust")


func test_the_wind_needs_half_a_bar_and_the_whirl_does_not_reach_too_far() -> void:
	_eagle.meter = WIND_COST - 1
	_press(WindMove.LIFT_KEY)
	assert_eq(_eagle.status, FighterState.Status.FREE)
	_open(SKY)
	_eagle.x = 200 * PX
	_wolf.x = 2000 * PX
	_eagle.meter = WIND_COST
	_press(WindMove.LIFT_KEY)
	_wait(20)
	assert_eq(_eagle.wind.whirl_x, (200 + 960) * PX)


func test_the_end_of_the_round_stops_the_wind_and_the_hunt() -> void:
	_eagle.meter = WIND_COST
	_press(WindMove.STUN_KEY)
	_wait(20)
	assert_ne(_eagle.wind.gust_speed, 0)
	_state.phase = FightState.Phase.ROUND_END
	_step()
	assert_eq(_eagle.wind.gust_speed, 0)
	_hunt()
	_wait(30)
	_state.phase = FightState.Phase.ROUND_END
	_step()
	assert_eq(_eagle.status, FighterState.Status.FREE)
	assert_eq(_eagle.altitude, 0)
	assert_eq(_state.hunt_owner, FightState.NOBODY)


func test_the_hunt_falls_three_times_over_who_stays_still() -> void:
	_hunt()
	var health := _wolf.health
	var falls := 0
	for i in STEPS_PER_BEAT * 9:
		_step()
		falls += 1 if _state.hunt_steps == 2 else 0
	assert_eq(falls, SkyHunt.DIVES)
	assert_eq(_wolf.health, health - 75)
	assert_eq(_eagle.status, FighterState.Status.FREE)
	assert_eq(_eagle.altitude, 0)
	assert_gte(absi(_eagle.x - _wolf.x), FightSimulation.BODY_WIDTH, "beside the rival")


func test_the_hunt_is_dodged_by_leaving_its_shadow_but_not_by_blocking() -> void:
	_hunt()
	var health := _wolf.health
	var side := 1
	for i in STEPS_PER_BEAT * 9:
		if not SkyHunt.is_locked(_state):
			side = 1 if _wolf.x < SKY.width * PX / 2 else -1
			_step()
		else:
			_step(null, _order(side))
	assert_eq(_wolf.health, health, "walking")
	_hunt()
	health = _wolf.health
	var block := FighterCommand.new()
	block.block = true
	for i in STEPS_PER_BEAT * 9:
		_step(null, block)
	assert_eq(_wolf.health, health - 75, "blocking")


func test_nothing_hits_it_while_it_hunts() -> void:
	_hunt()
	_wait(20)
	for i in STEPS_PER_BEAT * 3:
		_eagle.x = _wolf.x + 60 * PX
		_step(null, _attack(1) if i % 20 == 0 else null)
	assert_eq(_eagle.health, FighterState.MAX_HEALTH)


func test_the_combo_is_only_of_the_eagle_in_the_sky() -> void:
	assert_eq(SKY.get_patterns(EAGLE), [HUNT] as Array[SongPattern])
	assert_eq(SKY.get_patterns(WOLF).size(), 0)
	assert_eq(LAVA.get_patterns(EAGLE).size(), 0)


func test_the_state_keeps_the_wind_and_the_hunt() -> void:
	_hunt()
	_wait(STEPS_PER_BEAT * 2)
	_eagle.wind.whirl_x = 1234
	var other := _state.copy()
	assert_eq(other.to_array(), _state.to_array())
	other.fighters[0].wind.whirl_x += 1
	assert_eq(_eagle.wind.whirl_x, 1234)
	for i in STEPS_PER_BEAT * 7:
		var commands: Array[FighterCommand] = [FighterCommand.new(), FighterCommand.new()]
		@warning_ignore("integer_division")
		var beat := _state.step / STEPS_PER_BEAT
		_simulation.advance(_state, commands, beat)
		other.fighters[0].wind.whirl_x = _eagle.wind.whirl_x
		_simulation.advance(other, commands, beat)
	assert_eq(other.to_array(), _state.to_array())


func test_it_meditates_when_it_is_still() -> void:
	assert_eq(EagleFrames.get_meditating_frame(2, 1.0), 2)
	assert_eq(EagleFrames.get_meditating_frame(2, 4.0), EagleFrames.MEDITATE + 2)
	var peek := EagleFrames.get_meditating_frame(FighterFrames.BLINK, 4.0)
	assert_eq(peek, EagleFrames.MEDITATE_PEEK)
	assert_eq(EagleFrames.get_meditating_frame(6, 9.0), 6, "preening")


func test_the_cpu_uses_both_winds_and_escapes_from_the_hunt() -> void:
	var cpu := _create_cpu(EAGLE, 0)
	var has_lifted := false
	var has_stunned := false
	for i in 3000:
		_eagle.meter = SpecialMove.FULL
		_wolf.health = FighterState.MAX_HEALTH
		_step(cpu.take_command(_state))
		(cpu.conductor as FakeConductor).steps += 1
		has_lifted = has_lifted or _eagle.wind.whirl_steps > 0
		has_stunned = has_stunned or _eagle.wind.gust_speed != 0
	assert_true(has_lifted and has_stunned, "%s %s" % [has_lifted, has_stunned])
	_hunt()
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
	cpu.can_fly = character.can_fly
	cpu.stage = LAVA if index == 0 else SKY
	cpu.fighter_index = index
	cpu.random.seed = 38
	return cpu


func _open(stage: StageData) -> void:
	_simulation = FightSimulation.new(
		BeatJudge.new(BPM, 0, 80), EAGLE.attacks, MatchRules.new(0), stage
	)
	_simulation.set_characters([EAGLE, WOLF] as Array[CharacterData])
	_events.clear()
	_state = FightSimulation.create_state(stage)
	_eagle = _state.fighters[0]
	_wolf = _state.fighters[1]
	_state.phase = FightState.Phase.FIGHT
	_state.phase_steps = 100_000
	@warning_ignore("integer_division")
	var middle := stage.width / 2 * PX
	_eagle.x = middle - 300 * PX
	_wolf.x = middle + 300 * PX


## Hits on each note of its combo, with the rival always close.
func _hunt() -> void:
	_open(SKY)
	for note in HUNT.notes:
		@warning_ignore("integer_division")
		var at := STEPS_PER_BEAT + note * STEPS_PER_BEAT / 2
		while _state.step < at:
			_step()
		_wolf.x = _eagle.x + FightSimulation.BODY_WIDTH + 20 * PX
		var command := _attack(1)
		@warning_ignore("integer_division")
		command.attack_song_ms = at * 1000 / FightSimulation.STEPS_PER_SECOND
		_step(command)
	while _eagle.status != FighterState.Status.HUNTING and _state.step < 400:
		_step()
	assert_eq(_eagle.status, FighterState.Status.HUNTING, "the combo")


func _create_flat_stage(high_winds: bool) -> StageData:
	var stage := StageData.new()
	stage.has_high_winds = high_winds
	return stage


func _get_top(jumps: int, high_winds := false) -> int:
	_open(_create_flat_stage(high_winds))
	return _jump(jumps)


## Returns how high it goes pressing the key again each time that it starts to fall.
func _jump(times: int) -> int:
	var start := _eagle.y
	var top := start
	for i in times:
		_step(_order(0, true))
		while _eagle.velocity_y < 0:
			_step()
			top = mini(top, _eagle.y)
	return start - top


func _get_fall_steps(glides: bool, high_winds := false) -> int:
	_open(_create_flat_stage(high_winds))
	return _fall(glides)


## Returns the steps that it takes to be on the floor from the top of a jump.
func _fall(glides: bool) -> int:
	_step(_order(0, true))
	while _eagle.velocity_y < 0:
		_step()
	var steps := 0
	while not _eagle.on_floor:
		var command := FighterCommand.new()
		command.glide = glides
		_step(command)
		steps += 1
	return steps


func _order(move: int, jump := false) -> FighterCommand:
	var command := FighterCommand.new()
	command.move = move
	command.jump = jump
	return command


func _attack(number: int) -> FighterCommand:
	var command := FighterCommand.new()
	command.attack = number
	return command


func _press(key: SpecialMove.Hand) -> void:
	var command := FighterCommand.new()
	command.special = key
	_step(command)


func _wait(steps: int) -> void:
	for i in steps:
		_step()


func _wait_for(status: FighterState.Status) -> void:
	for i in 120:
		if _wolf.status == status:
			return
		_step()
	fail_test("the wind did not reach the rival")


func _step(command: FighterCommand = null, rival: FighterCommand = null) -> void:
	var commands: Array[FighterCommand] = [
		command if command else FighterCommand.new(), rival if rival else FighterCommand.new()
	]
	@warning_ignore("integer_division")
	_events.append_array(_simulation.advance(_state, commands, _state.step / STEPS_PER_BEAT))
