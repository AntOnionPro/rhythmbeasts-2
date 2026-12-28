extends GutTest

const ARENA_WIDTH := 1920 * FightSimulation.UNITS_PER_PIXEL
const FIRST_BEAT_MS := 410
const OFF_BEAT_MS := FIRST_BEAT_MS + 200
## Enough for any attack to end and for the next one to be on another beat.
const PAUSE_STEPS := 30

var _simulation: FightSimulation
var _state: FightState
var _player: FighterState
var _rival: FighterState
var _events: Array[FightEvent]
## Each hit is on another beat, as only the first one of each beat counts.
var _beat := 0


func before_each() -> void:
	var attacks: Array[AttackData] = [_create_attack(12), _create_attack(30)]
	_simulation = FightSimulation.new(
		BeatJudge.new(140, FIRST_BEAT_MS, 80), attacks, MatchRules.new(0)
	)
	_state = FightSimulation.create_state()
	_player = _state.fighters[0]
	_rival = _state.fighters[1]
	_events = []
	_beat = 0
	_get_close()


func test_connects_once_after_the_startup() -> void:
	_advance(_attack(1))
	_advance(null, null, 3)
	assert_eq(_rival.health, 300, "startup")
	_advance()
	assert_eq(_rival.health, 288, "active")
	_advance(null, null, PAUSE_STEPS)
	assert_eq(_rival.health, 288, "only once")
	assert_eq(_player.status, FighterState.Status.FREE)


func test_does_not_reach_a_far_rival() -> void:
	_rival.x = _player.x + FightSimulation.BODY_WIDTH + 100 * FightSimulation.UNITS_PER_PIXEL
	_hit()
	assert_eq(_rival.health, 300)


func test_pushes_and_stuns_the_rival() -> void:
	var start := _rival.x
	_advance(_attack(1))
	_advance(null, null, 4)
	assert_eq(_rival.status, FighterState.Status.HIT)
	var run := FighterCommand.new()
	run.move = -1
	_advance(null, run, 12)
	assert_eq(_rival.x - start, 40 * FightSimulation.UNITS_PER_PIXEL, "cannot move")
	_advance(null, null, 1)
	assert_eq(_rival.status, FighterState.Status.FREE)


func test_a_hit_can_be_chained_but_not_a_miss() -> void:
	_advance(_attack(1))
	_advance(null, null, 5)
	_advance(_attack(2))
	assert_eq(_player.attack, 2, "chained")

	before_each()
	_rival.x = ARENA_WIDTH
	_advance(_attack(1))
	_advance(null, null, 5)
	_advance(_attack(2))
	assert_eq(_player.attack, 1, "missed")


func test_an_attack_pressed_a_bit_soon_waits() -> void:
	_rival.x = ARENA_WIDTH
	_advance(_attack(1))
	_advance(null, null, 14)
	_advance(_attack(2))
	assert_eq(_player.attack, 1)
	_advance(null, null, 5)
	assert_eq(_player.attack, 2)


func test_both_can_hit_each_other() -> void:
	_player.combo = 4
	_advance(_attack(1), _attack(1))
	_advance(null, null, 4)
	assert_eq(_rival.health, 300 - 12 * 130 / 100, "with the combo of the player")
	assert_eq(_player.health, 288)
	assert_eq([_player.combo, _rival.combo], [0, 0], "receiving a hit breaks the combo")


func test_combo_and_damage_grow_on_the_beat() -> void:
	var damages: Array[int] = []
	for i in 14:
		_get_close()
		_rival.health = 300
		_hit()
		damages.append(300 - _rival.health)
	assert_eq(_player.combo, 14)
	assert_eq(damages.slice(0, 5), [12, 12, 13, 14, 15])
	assert_eq(damages.slice(10), [22, 24, 24, 24], "double from the 12th hit")


func test_off_beat_hits_break_the_combo() -> void:
	_player.combo = 5
	_hit(OFF_BEAT_MS)
	assert_eq(_player.combo, 0)
	assert_eq(_rival.health, 294, "and do half of the damage")


func test_the_combo_is_lost_half_a_second_after_the_attack_ends() -> void:
	_advance(_attack(1))
	while _player.attack:
		_advance()
	_advance(null, null, 29)
	assert_eq(_player.combo, 1)
	_advance()
	assert_eq(_player.combo, 0)


func test_the_combo_survives_an_early_hit_followed_by_a_late_one() -> void:
	# At 140 BPM they are 589 ms apart: 36 steps.
	_advance(_attack(1, FIRST_BEAT_MS - 80))
	_advance(null, null, 35)
	_get_close()
	_advance(_attack(1, FIRST_BEAT_MS + 428 + 80))
	_advance(null, null, 4)
	assert_eq(_player.combo, 2)


func test_missing_breaks_the_combo() -> void:
	_player.combo = 5
	_rival.x = ARENA_WIDTH
	_hit()
	assert_eq(_player.combo, 0)


func test_receiving_a_hit_breaks_the_combo_but_blocking_does_not() -> void:
	_rival.combo = 5
	_advance(_attack(1), _block())
	_advance(null, _block(), 4)
	assert_eq(_events.back().type, FightEvent.Type.BLOCK)
	assert_eq(_rival.combo, 5)
	_advance(null, null, PAUSE_STEPS)
	_rival.combo = 5
	_get_close()
	_hit()
	assert_eq(_rival.combo, 0)


func test_blocking_reduces_the_damage_and_keeps_the_combo() -> void:
	_player.combo = 4
	_hit(FIRST_BEAT_MS, _block())
	assert_eq(300 - _rival.health, 12 * 120 / 300)
	assert_eq(_player.combo, 4)


func test_cannot_block_in_the_air() -> void:
	var jump := _block()
	jump.block = false
	jump.jump = true
	_advance(null, jump)
	_advance(null, _block(), 3)
	assert_eq(_rival.status, FighterState.Status.FREE)


func test_the_fifth_block_launches_far_and_safe() -> void:
	_break_guard()
	assert_eq(_rival.status, FighterState.Status.LAUNCHED)
	assert_eq(300 - _rival.health, 5 * 4, "the fifth one is still blocked")
	assert_eq(_events.back().type, FightEvent.Type.GUARD_BREAK)
	var start := _rival.x
	var health := _rival.health
	_player.x = _rival.x - FightSimulation.BODY_WIDTH
	_end_current_attack()
	_advance(_attack(1, FIRST_BEAT_MS + _take_beat_ms()), _block())
	_advance(null, _block(), 8)
	assert_eq(_rival.health, health, "cannot be hit")
	_advance(null, _block(), FightSimulation.LAUNCH_STEPS)
	assert_almost_eq(_rival.x - start, FightSimulation.LAUNCH_DISTANCE, 100)
	assert_true(_rival.on_floor)
	assert_eq(_rival.status, FighterState.Status.FREE, "cannot block yet")


func test_can_block_again_two_seconds_after_landing() -> void:
	_break_guard()
	var locked := FightSimulation.LAUNCH_STEPS + FightSimulation.GUARD_LOCK_STEPS
	_advance(null, _block(), locked - 1)
	assert_eq(_rival.status, FighterState.Status.FREE)
	_advance(null, _block())
	assert_eq(_rival.status, FighterState.Status.BLOCKING)


func test_the_attacker_moves_back_if_there_is_a_wall() -> void:
	_rival.x = ARENA_WIDTH - FightSimulation.BODY_WIDTH / 2
	_break_guard()
	var start := _player.x
	_advance(null, null, FightSimulation.LAUNCH_STEPS)
	assert_eq(_rival.x, ARENA_WIDTH - FightSimulation.BODY_WIDTH / 2)
	assert_almost_eq(start - _player.x, FightSimulation.LAUNCH_DISTANCE, 100)


func test_blocked_hits_are_forgotten() -> void:
	for i in 4:
		_get_close()
		_hit(FIRST_BEAT_MS, _block())
	assert_eq(_rival.guard_hits, 4)
	_advance(null, null, FightSimulation.GUARD_MEMORY_STEPS)
	assert_eq(_rival.guard_hits, 0)


func test_the_third_attack_only_measures() -> void:
	_player.combo = 3
	_advance(_attack(3, OFF_BEAT_MS))
	assert_eq(_events.size(), 1)
	assert_eq(_events[0].type, FightEvent.Type.PRESS)
	assert_eq(_player.combo, 3)


func _create_attack(damage: int) -> AttackData:
	var data := AttackData.new()
	data.damage = damage
	return data


func _get_close() -> void:
	_player.x = _rival.x - FightSimulation.BODY_WIDTH


func _end_current_attack() -> void:
	_player.status = FighterState.Status.FREE
	_player.attack = 0


func _break_guard() -> void:
	for i in FightSimulation.GUARD_HITS - 1:
		_get_close()
		_hit(FIRST_BEAT_MS, _block())
	_get_close()
	_advance(_attack(1, FIRST_BEAT_MS + _take_beat_ms()), _block())
	_advance(null, _block(), 4)


## Does a whole attack and waits until everybody is free.
func _hit(song_ms := FIRST_BEAT_MS, rival: FighterCommand = null, attack := 1) -> void:
	_advance(_attack(attack, song_ms + _take_beat_ms()), rival)
	_advance(null, rival, PAUSE_STEPS)


func _take_beat_ms() -> int:
	_beat += 1
	@warning_ignore("integer_division")
	return _beat * 60_000 / 140


func _attack(number: int, song_ms := FIRST_BEAT_MS) -> FighterCommand:
	var command := FighterCommand.new()
	command.attack = number
	command.attack_song_ms = song_ms
	return command


func _block() -> FighterCommand:
	var command := FighterCommand.new()
	command.block = true
	return command


func _advance(player: FighterCommand = null, rival: FighterCommand = null, steps := 1) -> void:
	for i in steps:
		(
			_events
			. append_array(
				(
					_simulation
					. advance(
						_state,
						[
							player if player else FighterCommand.new(),
							rival if rival else FighterCommand.new(),
						]
					)
				)
			)
		)
