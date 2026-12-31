extends "res://test/combo_test.gd"


func test_the_attacks_of_the_air_take_as_long() -> void:
	for character in CHARACTERS:
		for i in character.air_attacks.size():
			var on_floor := character.attacks[i]
			var in_air := character.air_attacks[i]
			assert_eq(in_air.startup_steps, on_floor.startup_steps, character.title)
			assert_eq(in_air.active_steps, on_floor.active_steps, character.title)
			assert_eq(in_air.recovery_steps, on_floor.recovery_steps, character.title)


func test_the_moon_throws_up_and_the_beat_keeps_both_there() -> void:
	_press_keys([1, 2, 2])
	_get_close()
	_press(1)
	assert_eq(_wolf.finisher, MOON)
	_wait(WOLF.combos[MOON - 1].chain_step)
	assert_false(_rival.on_floor)
	var jump := FighterCommand.new()
	jump.jump = true
	assert_false(_wolf.on_floor, "it does not wait to fall")
	_advance(jump)
	assert_eq(_wolf.status, FighterState.Status.FREE, "the jump ends it")
	assert_lt(_wolf.velocity_y, 0)


func test_it_can_follow_the_rival_and_hit_on_the_next_beats() -> void:
	_press_keys([1, 2, 2])
	_get_close()
	_press(1)
	_wait(20)
	var jump := FighterCommand.new()
	jump.jump = true
	_advance(jump)
	_wait(BEAT_STEPS - 22)
	for i in 2:
		_press(1)
		_wait(BEAT_STEPS - 1)
		assert_eq(_rival.air_hits, i + 1)
		assert_false(_wolf.on_floor)
	_press(2)
	_wait(20)
	assert_true(_rival.on_floor, "sent down")
	assert_eq(_wolf.combo, 7)


func test_it_can_jump_while_it_attacks() -> void:
	_press(1)
	_wait(1)
	var jump := FighterCommand.new()
	jump.jump = true
	_advance(jump)
	assert_eq(_wolf.attack, 1, "it goes on")
	assert_true(_wolf.attack_in_air)
	assert_false(_wolf.on_floor)
	assert_eq(_simulation.get_attack(_wolf), WOLF.air_attacks[0])


func test_hits_in_the_air_have_a_limit() -> void:
	for i in AirFight.MAX_HITS:
		_place_in_air()
		AirFight.bounce(_wolf, _rival, WOLF.air_attacks[0])
		assert_eq(_rival.velocity_y, -AirFight.BOUNCE_SPEED)
		assert_eq(_wolf.velocity_y, -AirFight.BOUNCE_SPEED)
	_place_in_air()
	AirFight.bounce(_wolf, _rival, WOLF.air_attacks[0])
	assert_eq(_rival.velocity_y, 0, "it falls")
	_rival.on_floor = true
	AirFight.land(_rival, null)
	assert_eq(_rival.air_hits, 0)


func test_the_second_attack_sends_down_who_is_in_the_air() -> void:
	_place_in_air()
	AirFight.bounce(_wolf, _rival, WOLF.air_attacks[1])
	assert_gt(_rival.velocity_y, 0)
	_rival.on_floor = true
	_rival.velocity_y = 0
	_rival.air_hits = 0
	AirFight.bounce(_wolf, _rival, WOLF.air_attacks[1])
	assert_eq(_rival.velocity_y, 0, "not on the floor")


func test_an_attack_of_the_air_ends_on_the_floor_if_it_had_passed() -> void:
	_press(1)
	_wolf.attack_in_air = true
	_wolf.on_floor = true
	AirFight.land(_wolf, WOLF.air_attacks[0])
	assert_eq(_wolf.attack, 1, "it had not hit yet")
	_wolf.attack_in_air = true
	_wolf.attack_step = 9
	AirFight.land(_wolf, WOLF.air_attacks[0])
	assert_eq(_wolf.attack, 0)
	assert_eq(_wolf.status, FighterState.Status.FREE)


func _place_in_air() -> void:
	_wolf.attack_in_air = true
	for fighter: FighterState in [_wolf, _rival]:
		fighter.on_floor = false
		fighter.velocity_y = 0
