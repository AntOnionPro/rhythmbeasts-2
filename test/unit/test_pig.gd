extends GutTest

const PIG: CharacterData = preload("res://data/characters/pig.tres")
const WOLF: CharacterData = preload("res://data/characters/wolf.tres")
const FARM: StageData = preload("res://data/stages/farm.tres")
const LAVA: StageData = preload("res://data/stages/lava.tres")
const PX := FightSimulation.UNITS_PER_PIXEL
const BPM := 120
const STEPS_PER_BEAT := 30
const FLAME_DAMAGE := 25

var _simulation: FightSimulation
var _state: FightState
var _pig: FighterState
var _wolf: FighterState
var _events: Array[FightEvent] = []


func before_each() -> void:
	_open(FARM)


func test_each_fighter_has_the_moves_of_its_character() -> void:
	_wolf.x = _pig.x + FightSimulation.BODY_WIDTH + 20 * PX
	var command := FighterCommand.new()
	command.attack = 2
	_step(command)
	_wait(PIG.attacks[1].startup_steps + 1)
	assert_eq(_wolf.health, FighterState.MAX_HEALTH - PIG.attacks[1].damage)
	assert_ne(PIG.attacks[1].damage, WOLF.attacks[1].damage)


func test_the_longer_the_charge_the_more_it_spends_and_hurts() -> void:
	var spent: Array[int] = []
	var damage: Array[int] = []
	for steps: int in [1, 50, 200]:
		_open(FARM)
		_pig.meter = SpecialMove.FULL
		_charge(steps)
		_wait(80)
		spent.append(SpecialMove.FULL - _pig.meter)
		damage.append(FighterState.MAX_HEALTH - _wolf.health)
	assert_eq(spent[2], SpecialMove.FULL, "the whole bar")
	assert_true(spent[0] < spent[1] and spent[1] < spent[2], str(spent))
	assert_true(0 < damage[0] and damage[0] < damage[1] and damage[1] < damage[2], str(damage))


func test_the_fire_needs_both_keys_and_some_bar() -> void:
	_pig.meter = SpecialMove.FULL
	var command := FighterCommand.new()
	command.special = SpecialMove.Hand.FIRST
	_step(command)
	assert_eq(_pig.status, FighterState.Status.FREE)
	_pig.meter = 0
	_charge(10)
	assert_eq(_pig.status, FighterState.Status.FREE)
	assert_eq(_pig.ball_speed, 0)


func test_the_fire_can_be_jumped() -> void:
	_pig.meter = SpecialMove.FULL
	_charge(1)
	_wait(20)
	_wolf.y -= 400 * PX
	_wolf.on_floor = false
	_wolf.velocity_y = -FightSimulation.JUMP_SPEED
	_wait(80)
	assert_eq(_wolf.health, FighterState.MAX_HEALTH)
	assert_eq(_pig.ball_speed, 0, "it goes out of the stage")


func test_the_fire_can_be_blocked() -> void:
	_pig.meter = SpecialMove.FULL
	var guard := FighterCommand.new()
	guard.block = true
	for i in 140:
		_step(_hold(i < 80), guard)
	var lost: int = FighterState.MAX_HEALTH - _wolf.health
	assert_between(lost, 0, PIG.special.max_damage / 2)
	assert_true(_has_event(FightEvent.Type.BLOCK))


func test_a_hit_stops_the_charge() -> void:
	_pig.meter = SpecialMove.FULL
	_wolf.x = _pig.x + FightSimulation.BODY_WIDTH + 10 * PX
	var attack := FighterCommand.new()
	attack.attack = 1
	_step(_hold(true), attack)
	for i in WOLF.attacks[0].startup_steps + 2:
		_step(_hold(true))
	assert_eq(_pig.status, FighterState.Status.HIT)
	assert_eq(_pig.charge_steps, 0)
	assert_eq(_pig.ball_speed, 0)


func test_the_combo_is_only_of_the_pig_on_the_farm() -> void:
	assert_eq(FARM.get_patterns(PIG).size(), 1)
	assert_eq(FARM.get_patterns(PIG)[0].bonus_damage, FLAME_DAMAGE)
	assert_eq(FARM.get_patterns(WOLF).size(), 0)
	assert_eq(LAVA.get_patterns(PIG).size(), 0)


func test_the_rhythm_starts_the_flames() -> void:
	_play_combo()
	assert_true(_has_event(FightEvent.Type.SONG_COMBO))
	assert_eq(_pig.status, FighterState.Status.CASTING)
	assert_gt(_state.flame_steps, 0)
	assert_eq(_state.flame_owner, 0)
	_wait(FloorFlames.CAST_STEPS)
	assert_eq(_pig.status, FighterState.Status.FREE)


func test_three_different_floors_burn_and_the_first_is_of_the_rival() -> void:
	var platform := FARM.platforms[4]
	_wolf.x = platform.get_center().x * PX
	_wolf.y = platform.position.y * PX
	FloorFlames.start(_state, 0, FARM)
	_state.flame_damage = FLAME_DAMAGE
	var floors: Array[int] = []
	for i in FloorFlames.TOTAL_STEPS - 1:
		_step()
		floors = _state.flame_floors.duplicate()
		var burning := 0
		for k in floors.size():
			burning += int(FloorFlames.get_phase(_state, k) == FloorFlames.Phase.BURNING)
		assert_true(burning == int(_state.flame_steps > FloorFlames.WARNING_STEPS))
	assert_eq(floors.size(), FloorFlames.FLOORS)
	assert_eq(floors[0], 5)
	assert_true(floors[1] != floors[0] and floors[2] != floors[1] and floors[2] != floors[0])
	_step()
	assert_eq(_state.flame_steps, 0)


func test_each_floor_hurts_only_the_rival_and_once() -> void:
	FloorFlames.start(_state, 0, FARM)
	_state.flame_damage = FLAME_DAMAGE
	_wait(FloorFlames.WARNING_STEPS - 1)
	assert_eq(_wolf.health, FighterState.MAX_HEALTH, "the sparks do not hurt")
	var guard := FighterCommand.new()
	guard.block = true
	for i in FloorFlames.TOTAL_STEPS:
		_step(null, guard)
	assert_eq(_wolf.health, FighterState.MAX_HEALTH - FLAME_DAMAGE, "it cannot be blocked")
	assert_eq(_pig.health, FighterState.MAX_HEALTH)


func test_it_goes_from_a_puddle_to_the_other() -> void:
	_dive()
	assert_true(Burrow.is_hidden(_pig))
	assert_eq(_pig.x, FARM.mud[1].get_center().x * PX, "the arrow starts in the other one")
	_step(_move(-1))
	assert_eq(_pig.x, FARM.mud[0].get_center().x * PX)
	_step(_move(0))
	_step(_move(1))
	assert_eq(_pig.x, FARM.mud[1].get_center().x * PX)
	_wait((Burrow.MAX_BEATS + 1) * STEPS_PER_BEAT)
	assert_eq(_pig.status, FighterState.Status.FREE, "it comes out by itself")
	assert_eq(_pig.x, FARM.mud[1].get_center().x * PX)


func test_nobody_can_hit_it_under_the_ground() -> void:
	_dive()
	_wolf.ball_speed = 0
	_state.flame_owner = 1
	FloorFlames.start(_state, 1, FARM)
	_state.flame_damage = FLAME_DAMAGE
	_wait(FloorFlames.WARNING_STEPS + 5)
	assert_true(Burrow.is_hidden(_pig))
	assert_eq(_pig.health, FighterState.MAX_HEALTH)


func test_only_two_times_per_round() -> void:
	for i in Burrow.USES_PER_ROUND:
		_dive()
		assert_true(Burrow.is_hidden(_pig))
		_wait((Burrow.MAX_BEATS + 2) * STEPS_PER_BEAT)
	_dive()
	assert_eq(_pig.status, FighterState.Status.FREE)


func test_the_wolf_cannot_go_under_the_ground() -> void:
	_wolf.x = FARM.mud[1].get_center().x * PX
	var command := FighterCommand.new()
	command.drop = true
	_step(null, command)
	assert_eq(_wolf.status, FighterState.Status.FREE)


func test_it_is_slow_to_cover_itself() -> void:
	var guard := FighterCommand.new()
	guard.block = true
	_step(guard, guard)
	assert_eq(_wolf.status, FighterState.Status.BLOCKING)
	assert_eq(_pig.status, FighterState.Status.FREE)
	for i in PIG.block_delay_steps:
		_step(guard, guard)
	assert_eq(_pig.status, FighterState.Status.BLOCKING)


func test_a_copy_in_the_middle_gives_the_same_result() -> void:
	_pig.meter = SpecialMove.FULL
	FloorFlames.start(_state, 0, FARM)
	_charge(30)
	var saved := _state.copy()
	assert_eq(saved.to_array(), _state.to_array())
	_wait(150)
	var expected := _state.to_array()
	_use(saved)
	_wait(150)
	assert_eq(_state.to_array(), expected)


func test_every_state_has_its_frame() -> void:
	var skin: PigSkin = autofree(PIG.skin.instantiate())
	var sprite: Sprite2D = skin.get_node("%Sprite")
	var count := sprite.hframes * sprite.vframes
	for status: FighterState.Status in FighterState.Status.values():
		_pig.status = status
		for steps in 60:
			_pig.status_steps = steps
			_pig.charge_steps = steps * 2
			_pig.special_rest = steps if steps < PIG.special.recovery_steps else 0
			assert_between(PigFrames.get_frame(_pig), -1, count - 1)


func test_the_farm_has_its_song() -> void:
	assert_eq(FARM.song.resource_path, "res://data/songs/cerezos_y_bambu.tres")
	MatchSetup.clear()
	MatchSetup.stage = FARM
	MatchSetup.player = PIG
	MatchSetup.rival = WOLF
	var scene: Node = load("res://src/fight/fight_test.tscn").instantiate()
	add_child_autofree(scene)
	assert_eq(scene.song, FARM.song)
	assert_true(scene.get_node("%PlayerView").skin is PigSkin)
	assert_true(scene.get_node("%RivalView").skin is WolfSkin)
	MatchSetup.clear()


func test_the_cpu_throws_fire_and_leaves_the_floor_that_burns() -> void:
	var cpu := _create_cpu(PIG, 0)
	_pig.meter = SpecialMove.FULL
	var threw := false
	for i in 600:
		_step(cpu.take_command(_state))
		(cpu.conductor as FakeConductor).steps += 1
		threw = threw or _pig.ball_speed != 0
	assert_true(threw)
	_open(FARM)
	cpu = _create_cpu(WOLF, 1)
	FloorFlames.start(_state, 0, FARM)
	_state.flame_damage = FLAME_DAMAGE
	for i in FloorFlames.BURNING_STEPS:
		_step(null, cpu.take_command(_state))
		(cpu.conductor as FakeConductor).steps += 1
	assert_lt(_wolf.y, FARM.floor_y * PX)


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
	cpu.can_burrow = character.can_burrow
	cpu.stage = FARM
	cpu.fighter_index = index
	cpu.random.seed = 36
	return cpu


func _open(stage: StageData) -> void:
	_simulation = FightSimulation.new(
		BeatJudge.new(BPM, 0, 80), PIG.attacks, MatchRules.new(0), stage
	)
	_simulation.set_characters([PIG, WOLF])
	_events.clear()
	_use(FightSimulation.create_state(stage))
	_state.phase = FightState.Phase.FIGHT
	_state.phase_steps = 100_000
	_pig.x = 700 * PX
	_wolf.x = 1500 * PX


func _use(state: FightState) -> void:
	_state = state
	_pig = state.fighters[0]
	_wolf = state.fighters[1]


func _step(player: FighterCommand = null, rival: FighterCommand = null) -> void:
	var commands: Array[FighterCommand] = [
		player if player else FighterCommand.new(), rival if rival else FighterCommand.new()
	]
	_events.append_array(_simulation.advance(_state, commands, _state.step / STEPS_PER_BEAT))


func _wait(steps: int) -> void:
	for i in steps:
		_step()


func _hold(is_held: bool) -> FighterCommand:
	var command := FighterCommand.new()
	command.charge = is_held
	return command


func _move(side: int) -> FighterCommand:
	var command := FighterCommand.new()
	command.move = side
	return command


func _charge(steps: int) -> void:
	for i in steps:
		_step(_hold(true))


func _dive() -> void:
	_pig.x = FARM.mud[0].get_center().x * PX
	var command := FighterCommand.new()
	command.drop = true
	_step(command)
	_wait(Burrow.DIVE_STEPS)


func _play_combo() -> void:
	var pattern := FARM.get_patterns(PIG)[0]
	var half := STEPS_PER_BEAT / 2
	for i in pattern.notes.size():
		_wolf.x = _pig.x + FightSimulation.BODY_WIDTH + 20 * PX
		_wolf.push_steps = 0
		var command := FighterCommand.new()
		command.attack = 1
		command.attack_song_ms = pattern.notes[i] * 250
		_step(command)
		if i < pattern.notes.size() - 1:
			_wait((pattern.notes[i + 1] - pattern.notes[i]) * half - 1)
	for i in 20:
		if _state.flame_steps:
			return
		_step()


func _has_event(type: FightEvent.Type) -> bool:
	return _events.any(func(event: FightEvent) -> bool: return event.type == type)
