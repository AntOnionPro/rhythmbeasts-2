extends GutTest
## What every stage has to fulfill, and the rules of the farm, the sky and the beach.

const PX := FightSimulation.UNITS_PER_PIXEL
const LAVA: StageData = preload("res://data/stages/lava.tres")
const CHERRY: StageData = preload("res://data/stages/cherry.tres")
const FARM: StageData = preload("res://data/stages/farm.tres")
const SKY: StageData = preload("res://data/stages/sky.tres")
const BEACH: StageData = preload("res://data/stages/beach.tres")
const STAGES: Array[StageData] = [LAVA, CHERRY, FARM, SKY, BEACH]
const ATTACKS: Array[AttackData] = [
	preload("res://data/attacks/wolf_attack_1.tres"),
	preload("res://data/attacks/wolf_attack_2.tres"),
]
const FLOOR := 1245
const BPM := 140.0
const MAX_STEPS := 60 * 30


## Follows the steps of the simulation instead of a song.
class FakeConductor:
	extends Conductor
	var steps := 0

	func get_song_position() -> float:
		return steps / 60.0

	func get_beat_position() -> float:
		return steps / 60.0 * bpm / 60.0


var _simulation: FightSimulation
var _state: FightState
var _player: FighterState
var _rival: FighterState
var _beat := 1


func test_every_floor_can_be_reached() -> void:
	for stage in STAGES:
		var map := FloorMap.new(stage)
		for i in range(1, map.floors.size()):
			assert_not_null(map.find_link(0, i), "%s: floor %d" % [stage.title, i])


func test_the_cpu_goes_up_to_every_floor(stage: StageData = use_parameters(STAGES)) -> void:
	for platform: Rect2i in stage.platforms:
		_check_trip(stage, Vector2i(1200, stage.floor_y), _get_spot(platform))


func test_the_cpu_goes_down_from_every_floor(stage: StageData = use_parameters(STAGES)) -> void:
	for platform: Rect2i in stage.platforms:
		_check_trip(stage, _get_spot(platform), Vector2i(1200, stage.floor_y))


func test_nobody_starts_over_an_object() -> void:
	for stage in STAGES:
		for fighter in FightSimulation.create_state(stage).fighters:
			assert_eq(stage.find_spring(fighter.x, fighter.y), -1, stage.title)
			assert_eq(stage.find_hay(fighter.x, fighter.y), -1, stage.title)
			assert_false(stage.is_mud(fighter.x, fighter.y), stage.title)


func test_nobody_can_run_in_the_mud() -> void:
	_start(FARM)
	_place(_rival, 700, FLOOR)
	assert_eq(FARM.mud.size(), 2)
	for puddle in FARM.mud:
		var start := puddle.get_center().x
		_place(_player, start, FLOOR)
		_player.running = true
		_player.last_move = 1
		_advance(1, 1)
		assert_eq(_player.x, start * PX + FightSimulation.MUD_SPEED)
	_place(_player, 1200, FLOOR)
	_advance(1, 1)
	assert_eq(_player.x, 1200 * PX + FightSimulation.RUN_SPEED)


func test_the_hay_stops_only_one_hit() -> void:
	_start(FARM)
	_place(_rival, FARM.hay[0].get_center().x, FLOOR)
	_place(_player, FARM.hay[0].get_center().x + 130, FLOOR)
	_advance(1)
	assert_true(_rival.has_hay)
	var events := _attack()
	assert_eq(_count(events, FightEvent.Type.HAY), 1)
	assert_eq(_rival.health, FighterState.MAX_HEALTH)
	assert_false(_rival.has_hay, "the pile is not back")
	assert_eq(_count(_attack(), FightEvent.Type.HIT), 1)
	assert_lt(_rival.health, FighterState.MAX_HEALTH)


func test_the_hay_is_back_after_some_beats() -> void:
	_start(FARM)
	_place(_player, FARM.hay[1].get_center().x, FLOOR)
	_advance(1)
	_player.has_hay = false
	for i in FightSimulation.HAY_BEATS - 1:
		_beat += 1
		_advance(1)
	assert_false(_player.has_hay)
	_beat += 1
	_advance(1)
	assert_true(_player.has_hay)


func test_the_bridge_of_the_farm_is_climbed_walking() -> void:
	_start(FARM)
	_place(_player, 700, 446)
	_place(_rival, 2200, FLOOR)
	_advance(100, 1)
	assert_eq(_player.y, 412 * PX)
	_advance(50, 1)
	assert_eq(_player.y, 446 * PX)


func test_the_fire_lifts_to_the_clouds() -> void:
	_start(SKY)
	_place(_player, SKY.springs[0].get_center().x, FLOOR)
	_advance(1, 0, true)
	_advance(80)
	assert_eq(_player.y, 716 * PX)


func test_the_bell_pushes_the_rival() -> void:
	_start(SKY)
	_place(_player, 1340, 716)
	_place(_rival, 1700, 716)
	assert_eq(_count(_attack(), FightEvent.Type.DRUM), 1)
	assert_gt(_rival.x, 1950 * PX)
	assert_eq(_rival.health, FighterState.MAX_HEALTH)


func test_the_shore_goes_down_little_by_little() -> void:
	for x in range(1, BEACH.width):
		var change := absi(BEACH.get_bed_y(x * PX) - BEACH.get_bed_y((x - 1) * PX))
		assert_lt(change, PX, "at %d" % x)
	assert_eq(BEACH.get_bed_y(1200 * PX), BEACH.floor_y * PX)
	assert_eq(BEACH.get_bed_y(0), BEACH.get_bed_y(BEACH.width * PX))


func test_the_sea_is_crossed_walking_without_leaving_the_floor() -> void:
	_start(BEACH)
	for fighter in _state.fighters:
		assert_eq(fighter.y, BEACH.bed[0].y * PX, "they start over the sand")
	_place(_player, 300, BEACH.bed[0].y)
	_place(_rival, 60, BEACH.bed[0].y)
	var was_in_water := false
	for i in 600:
		_advance(1, 1)
		if not _player.on_floor or _player.y != BEACH.get_bed_y(_player.x):
			fail_test("it left the floor at %d" % (_player.x / PX))
			return
		was_in_water = was_in_water or _player.is_in_water
	assert_true(was_in_water)
	assert_false(_player.is_in_water)
	assert_gt(_player.x, 1840 * PX)


func test_nobody_goes_down_through_the_sand() -> void:
	_start(BEACH)
	for x: int in [200, 780, 1200]:
		_place(_player, x, BEACH.get_bed_y(x * PX) / PX)
		_player.y = BEACH.get_bed_y(x * PX)
		var command := FighterCommand.new()
		command.drop = true
		_advance_command(30, command)
		assert_eq(_player.y, BEACH.get_bed_y(x * PX))


## The CPU has to hit or arrive to the floor of a player who does not move.
func _check_trip(stage: StageData, from: Vector2i, to: Vector2i) -> void:
	_start(stage)
	_place(_player, to.x, to.y)
	_place(_rival, from.x, from.y)
	var map := FloorMap.new(stage)
	var conductor: FakeConductor = autofree(FakeConductor.new())
	conductor.bpm = BPM
	var cpu: CpuController = autofree(CpuController.new())
	cpu.conductor = conductor
	cpu.data = preload("res://data/cpu/normal.tres")
	cpu.attacks = ATTACKS
	cpu.stage = stage
	cpu.random.seed = 5
	for i in MAX_STEPS:
		conductor.steps += 1
		_rival.health = FighterState.MAX_HEALTH
		var commands: Array[FighterCommand] = [FighterCommand.new(), cpu.take_command(_state)]
		_simulation.advance(_state, commands, floori(conductor.get_beat_position()))
		if _player.y != to.y * PX:
			# It was thrown to another floor.
			_place(_player, to.x, to.y)
		# There is no room for both on the smallest ones, but it can hit there.
		var has_hit := _player.health < FighterState.MAX_HEALTH
		var is_there := map.find_floor(_rival) == map.find_floor(_player)
		if has_hit or _rival.on_floor and is_there:
			pass_test("arrived")
			return
	fail_test(
		(
			"%s: from %s to %s, it is in %s"
			% [stage.title, from, to, Vector2i(_rival.x, _rival.y) / PX]
		)
	)


func _get_spot(platform: Rect2i) -> Vector2i:
	return Vector2i(clampi(platform.get_center().x, 60, 2340), platform.position.y)


func _start(stage: StageData) -> void:
	_beat = 1
	_simulation = FightSimulation.new(BeatJudge.new(140, 0, 80), ATTACKS, MatchRules.new(0), stage)
	_state = FightSimulation.create_state(stage)
	_player = _state.fighters[0]
	_rival = _state.fighters[1]


func _place(fighter: FighterState, x: int, y: int) -> void:
	fighter.x = x * PX
	fighter.y = y * PX
	fighter.velocity_y = 0
	fighter.on_floor = true


func _attack() -> Array[FightEvent]:
	var command := FighterCommand.new()
	command.attack = 1
	var events := _advance_command(1, command)
	events.append_array(_advance(60))
	return events


func _count(events: Array[FightEvent], type: FightEvent.Type) -> int:
	return events.filter(func(event: FightEvent) -> bool: return event.type == type).size()


func _advance(steps: int, move := 0, jump := false) -> Array[FightEvent]:
	var command := FighterCommand.new()
	command.move = move
	command.jump = jump
	return _advance_command(steps, command)


func _advance_command(steps: int, command: FighterCommand) -> Array[FightEvent]:
	var events: Array[FightEvent] = []
	for i in steps:
		events.append_array(_simulation.advance(_state, [command, FighterCommand.new()], _beat))
	return events
