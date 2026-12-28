extends GutTest

const PX := FightSimulation.UNITS_PER_PIXEL
const STAGE: StageData = preload("res://data/stages/cherry.tres")
const ATTACKS: Array[AttackData] = [
	preload("res://data/attacks/wolf_attack_1.tres"),
	preload("res://data/attacks/wolf_attack_2.tres"),
]
const FLOOR := 1245
const DUMMY := 952
const DECK := 806
const ROOF := 544
const BALCONY := 491
const BPM := 140.0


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


func before_each() -> void:
	_simulation = FightSimulation.new(BeatJudge.new(140, 0, 80), ATTACKS, MatchRules.new(0), STAGE)
	_state = FightSimulation.create_state(STAGE)
	_player = _state.fighters[0]
	_rival = _state.fighters[1]
	_beat = 1


func test_each_floor_can_be_reached_jumping_from_the_one_below() -> void:
	for jump: Vector3i in [
		Vector3i(780, FLOOR, DUMMY),
		Vector3i(780, DUMMY, DECK),
		Vector3i(1650, FLOOR, 949),
		Vector3i(1650, 949, DECK),
		Vector3i(520, DECK, ROOF),
		Vector3i(1900, DECK, ROOF),
		Vector3i(700, ROOF, BALCONY),
	]:
		_place(_player, jump.x, jump.y)
		_advance(1, 0, true)
		_advance(60)
		assert_eq(_player.y, jump.z * PX, "from %s" % jump)


func test_the_bamboo_reaches_the_deck_in_one_jump() -> void:
	for spring in STAGE.springs:
		_place(_player, spring.get_center().x, FLOOR)
		_advance(1, 0, true)
		assert_eq(_state.spring_steps.max(), FightSimulation.SPRING_STEPS)
		_advance(70)
		assert_eq(_player.y, DECK * PX)


func test_the_bamboo_only_works_from_the_floor() -> void:
	_place(_player, STAGE.springs[0].get_center().x, DECK)
	_advance(1, 0, true)
	assert_true(_state.spring_steps.is_empty())
	assert_eq(_player.velocity_y, -FightSimulation.JUMP_SPEED)


func test_nobody_starts_over_a_bamboo() -> void:
	for fighter in _state.fighters:
		assert_eq(STAGE.find_spring(fighter.x, fighter.y), -1)


func test_the_drum_pushes_the_rival_without_damage() -> void:
	for attack: int in [1, 2]:
		before_each()
		_place(_player, 1060, FLOOR)
		_place(_rival, 1600, FLOOR)
		var events := _hit_drum(attack, 0)
		assert_eq(_count(events), 1, "attack %d" % attack)
		assert_almost_eq(_rival.x, 1920 * PX, PX)
		assert_eq(_rival.health, FighterState.MAX_HEALTH)
		assert_eq(_player.x, 1060 * PX, "it does not push who hits it")
		assert_eq(_state.wave_steps, 0)


func test_the_drum_does_nothing_off_the_beat() -> void:
	_place(_player, 1060, FLOOR)
	_place(_rival, 1600, FLOOR)
	assert_eq(_count(_hit_drum(1, 200)), 0)
	assert_eq(_rival.x, 1600 * PX)
	assert_eq(_state.drum_beats, 0)


func test_the_drum_rests() -> void:
	_place(_player, 1060, FLOOR)
	_place(_rival, 1600, FLOOR)
	_hit_drum(1, 0)
	for i in Drum.REST_BEATS - 1:
		_beat += 1
		_advance(1)
	assert_eq(_count(_hit_drum(1, 0)), 0)
	_beat += 1
	_advance(1)
	assert_eq(_count(_hit_drum(1, 0)), 1)


func test_the_wave_does_not_reach_the_ends() -> void:
	_place(_player, 1060, FLOOR)
	_place(_rival, 2300, FLOOR)
	_hit_drum(1, 0)
	assert_eq(_rival.x, 2300 * PX)


func test_the_copy_keeps_the_objects() -> void:
	_state.spring_steps.assign([3, 0])
	_state.drum_beats = 4
	_state.wave_steps = 5
	_state.wave_owner = 1
	_state.wave_has_pushed = true
	assert_eq(_state.copy().to_array(), _state.to_array())


func test_the_cpu_uses_the_drum() -> void:
	var cpu := _create_cpu()
	var hits := 0
	for i in 60 * 60:
		_place(_player, 820, FLOOR)
		_rival.x = 1340 * PX
		hits += _count(_play_step(cpu))
	assert_gt(hits, 0)


func _create_cpu() -> CpuController:
	var conductor := FakeConductor.new()
	conductor.bpm = BPM
	var cpu := CpuController.new()
	cpu.conductor = conductor
	cpu.data = preload("res://data/cpu/normal.tres")
	cpu.attacks = ATTACKS
	cpu.stage = STAGE
	cpu.random.seed = 7
	add_child_autofree(conductor)
	add_child_autofree(cpu)
	return cpu


func _play_step(cpu: CpuController) -> Array[FightEvent]:
	(cpu.conductor as FakeConductor).steps += 1
	var commands: Array[FighterCommand] = [FighterCommand.new(), cpu.take_command(_state)]
	return _simulation.advance(_state, commands, floori(cpu.conductor.get_beat_position()))


func _place(fighter: FighterState, x: int, y: int) -> void:
	fighter.x = x * PX
	fighter.y = y * PX
	fighter.velocity_y = 0
	fighter.on_floor = true


func _hit_drum(attack: int, song_ms: int) -> Array[FightEvent]:
	var command := FighterCommand.new()
	command.attack = attack
	# On the beat of the stage, as only the first attack of each beat counts.
	command.attack_song_ms = song_ms + roundi(_beat * 60_000 / BPM)
	var events := _advance_command(1, command)
	events.append_array(_advance(60))
	return events


func _count(events: Array[FightEvent]) -> int:
	var is_drum := func(event: FightEvent) -> bool: return event.type == FightEvent.Type.DRUM
	return events.filter(is_drum).size()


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
