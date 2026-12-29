extends GutTest

const TURTLE: CharacterData = preload("res://data/characters/turtle.tres")
const WOLF: CharacterData = preload("res://data/characters/wolf.tres")
const WATER: WaterData = preload("res://data/specials/turtle_special.tres")
const BEACH: StageData = preload("res://data/stages/beach.tres")
const LAVA: StageData = preload("res://data/stages/lava.tres")
const STORM: SongPattern = preload("res://data/patterns/acid_storm.tres")
const PX := FightSimulation.UNITS_PER_PIXEL
const STEPS_PER_BEAT := 24
const SAND := 1065

var _simulation: FightSimulation
var _state: FightState
var _turtle: FighterState
var _wolf: FighterState
var _events: Array[FightEvent] = []
var _steps := 0


func before_each() -> void:
	_open(LAVA)


func test_it_is_the_slowest_on_land_and_the_fastest_in_the_water() -> void:
	_open(BEACH)
	_place(_turtle, 100, SAND)
	_place(_wolf, 400, SAND)
	_walk(20)
	assert_lt(_turtle.x - 100 * PX, _wolf.x - 400 * PX)
	_place(_turtle, 1250, BEACH.floor_y)
	_place(_wolf, 900, BEACH.floor_y)
	_walk(15)
	assert_gt(_turtle.x - 1250 * PX, (_wolf.x - 900 * PX) * 3)


func test_it_leaves_the_water_with_one_jump_and_the_others_with_some() -> void:
	for fighter_is_turtle: bool in [true, false]:
		_open(BEACH)
		var fighter := _turtle if fighter_is_turtle else _wolf
		_place(_turtle, 1000, BEACH.floor_y)
		_place(_wolf, 1400, BEACH.floor_y)
		_step(_order(0, true), _order(0, true))
		var top := fighter.y
		for i in 60:
			_step()
			top = mini(top, fighter.y)
		var is_out := top < BEACH.water.position.y * PX
		assert_eq(is_out, fighter_is_turtle)


func test_the_bubble_lifts_the_rival() -> void:
	_place(_turtle, 700, LAVA.floor_y)
	_place(_wolf, 1100, LAVA.floor_y)
	_use(WaterMove.BUBBLE_KEY)
	_wait(20)
	assert_ne(_turtle.water.bubble_speed, 0)
	var top := _wolf.y
	for i in 60:
		_step()
		top = mini(top, _wolf.y)
	assert_eq(_count(FightEvent.Type.HIT), 1)
	assert_eq(_wolf.health, FighterState.MAX_HEALTH - WATER.damage)
	assert_lt(top, (LAVA.floor_y - 60) * PX)
	assert_eq(_turtle.water.bubble_speed, 0, "it bursts")


func test_the_wave_carries_the_rival_away_only_once() -> void:
	_place(_turtle, 700, LAVA.floor_y)
	_place(_wolf, 1000, LAVA.floor_y)
	_use(WaterMove.WAVE_KEY)
	_wait(90)
	assert_eq(_count(FightEvent.Type.HIT), 1)
	assert_eq(_wolf.health, FighterState.MAX_HEALTH - WATER.wave_damage)
	assert_gt(_wolf.x, 1250 * PX)


func test_the_wave_can_be_jumped() -> void:
	_place(_turtle, 700, LAVA.floor_y)
	_place(_wolf, 1100, LAVA.floor_y)
	_use(WaterMove.WAVE_KEY)
	while _turtle.water.wave_x < 800 * PX:
		_step()
	_step(null, _order(0, true))
	_wait(60)
	assert_eq(_count(FightEvent.Type.HIT), 0)


func test_both_can_be_blocked() -> void:
	for key: SpecialMove.Hand in [WaterMove.BUBBLE_KEY, WaterMove.WAVE_KEY]:
		_open(LAVA)
		_place(_turtle, 700, LAVA.floor_y)
		_place(_wolf, 1000, LAVA.floor_y)
		_use(key)
		var guard := FighterCommand.new()
		guard.block = true
		for i in 90:
			_step(null, guard)
		assert_eq(_count(FightEvent.Type.HIT), 0)
		assert_eq(_count(FightEvent.Type.BLOCK), 1)


func test_each_one_spends_its_part_of_the_bar() -> void:
	_turtle.meter = WATER.get_cost() - 1
	_step(_special(WaterMove.BUBBLE_KEY))
	assert_ne(_turtle.status, FighterState.Status.SPECIAL)
	_use(WaterMove.BUBBLE_KEY)
	_wait(WATER.startup_steps + 2)
	assert_eq(_turtle.meter, SpecialMove.FULL - WATER.get_cost())


func test_the_wave_crosses_the_sea_and_ends_in_the_sand() -> void:
	_open(BEACH)
	_place(_turtle, 640, SAND)
	_place(_wolf, 2300, SAND)
	_use(WaterMove.WAVE_KEY)
	var farthest := 0
	for i in 90:
		_step()
		if _turtle.water.wave_speed:
			farthest = _turtle.water.wave_x
	assert_gt(farthest, 1400 * PX)
	assert_eq(_turtle.water.wave_speed, 0)


func test_the_storm_is_only_of_the_turtle_in_its_beach() -> void:
	assert_eq(BEACH.get_patterns(TURTLE), [STORM] as Array[SongPattern])
	assert_true(BEACH.get_patterns(WOLF).is_empty())
	assert_eq(STORM.effect, SongPattern.Effect.STORM)


func test_the_storm_rains_over_who_stays() -> void:
	_open(StageData.new())
	AcidStorm.start(_state, 0, STORM.bonus_damage)
	_wait(STEPS_PER_BEAT * (AcidStorm.BEATS + 3))
	assert_eq(_count(FightEvent.Type.ACID), AcidStorm.RAINS)
	assert_eq(_wolf.health, FighterState.MAX_HEALTH - AcidStorm.RAINS * STORM.bonus_damage)
	assert_eq(_state.storm_owner, FightState.NOBODY)


func test_a_roof_protects_from_the_storm() -> void:
	_open(BEACH)
	_place(_wolf, 2166, SAND)
	AcidStorm.start(_state, 0, STORM.bonus_damage)
	_wait(STEPS_PER_BEAT * (AcidStorm.BEATS + 3))
	assert_eq(_count(FightEvent.Type.ACID), 0)


func test_who_leaves_when_the_cloud_stops_is_not_hurt() -> void:
	_open(StageData.new())
	AcidStorm.start(_state, 0, STORM.bonus_damage)
	while not AcidStorm.is_locked(_state):
		_step()
	while _state.rain_steps == 0:
		_step(null, _order(-1))
	for i in AcidStorm.RAIN_STEPS:
		_step(null, _order(-1))
	assert_eq(_count(FightEvent.Type.ACID), 0)


func test_the_cpu_that_cannot_swim_leaves_the_water() -> void:
	for swims: bool in [true, false]:
		_open(BEACH)
		_place(_turtle, 1000, BEACH.floor_y)
		_place(_wolf, 1300, BEACH.floor_y)
		var conductor: Conductor = autofree(Conductor.new())
		conductor.bpm = 150
		var cpu: CpuController = autofree(CpuController.new())
		cpu.conductor = conductor
		cpu.data = preload("res://data/cpu/normal.tres")
		cpu.attacks = WOLF.attacks
		cpu.stage = BEACH
		cpu.can_swim = swims
		cpu.random.seed = 3
		var has_left := false
		for i in 400:
			_step(null, cpu.take_command(_state))
			has_left = has_left or _wolf.y < BEACH.water.position.y * PX and _wolf.on_floor
		assert_eq(has_left, not swims)


func test_the_copy_has_the_water_and_the_storm() -> void:
	_use(WaterMove.BUBBLE_KEY)
	_wait(20)
	AcidStorm.start(_state, 0, 20)
	var other := _state.copy()
	assert_eq(other.to_array(), _state.to_array())
	_step()
	assert_ne(other.to_array(), _state.to_array())


func test_every_frame_exists() -> void:
	var skin: FighterSkin = add_child_autofree(TURTLE.skin.instantiate())
	var sprite: Sprite2D = skin.get_node("%Sprite")
	assert_lt(TurtleFrames.SHELL + TurtleFrames.SHELL_COUNT, sprite.hframes * sprite.vframes)
	_turtle.is_in_water = true
	_turtle.velocity_y = 0
	for beat in 8:
		var frame := TurtleFrames.get_frame(_turtle, beat / 2.0, 0.0)
		assert_between(frame, TurtleFrames.SWIM, TurtleFrames.CAST - 1)


func _open(stage: StageData) -> void:
	_steps = 0
	_events = []
	_simulation = FightSimulation.new(
		BeatJudge.new(150, 0, 80), TURTLE.attacks, MatchRules.new(0), stage
	)
	_simulation.set_characters([TURTLE, WOLF] as Array[CharacterData])
	_state = FightSimulation.create_state(stage)
	_turtle = _state.fighters[0]
	_wolf = _state.fighters[1]


func _place(fighter: FighterState, x: int, y: int) -> void:
	fighter.x = x * PX
	fighter.y = y * PX
	fighter.velocity_y = 0
	fighter.on_floor = true


func _order(move: int, jump := false) -> FighterCommand:
	var command := FighterCommand.new()
	command.move = move
	command.jump = jump
	return command


func _special(key: SpecialMove.Hand) -> FighterCommand:
	var command := FighterCommand.new()
	command.special = key
	return command


func _use(key: SpecialMove.Hand) -> void:
	_turtle.meter = SpecialMove.FULL
	_step(_special(key))
	assert_eq(_turtle.status, FighterState.Status.SPECIAL)


func _walk(steps: int) -> void:
	for i in steps:
		_step(_order(1), _order(1))


func _wait(steps: int) -> void:
	for i in steps:
		_step()


func _step(command: FighterCommand = null, other: FighterCommand = null) -> void:
	_steps += 1
	var commands: Array[FighterCommand] = [
		command if command else FighterCommand.new(), other if other else FighterCommand.new()
	]
	@warning_ignore("integer_division")
	_events.append_array(_simulation.advance(_state, commands, 1 + _steps / STEPS_PER_BEAT))


func _count(type: FightEvent.Type) -> int:
	return _events.filter(func(event: FightEvent) -> bool: return event.type == type).size()
