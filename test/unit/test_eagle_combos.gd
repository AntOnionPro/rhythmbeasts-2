extends "res://test/combo_test.gd"

const PX := FightSimulation.UNITS_PER_PIXEL


func before_each() -> void:
	_start(FightSimulation.Mode.MUSICAL, EAGLE, WOLF)


func test_the_screw_reaches_who_is_far_and_pushes_them_more_than_any_other() -> void:
	var combo := EAGLE.combos[SCREW - 1]
	for distance: int in [10, 120, 230]:
		before_each()
		_press_keys([1, 2])
		_rival.x = _wolf.x + FightSimulation.BODY_WIDTH + distance * PX
		var start := _rival.x
		_press(2)
		assert_eq(_wolf.finisher, SCREW)
		_wait(combo.startup_steps - 1)
		assert_eq(_find_combos(), [])
		assert_false(_wolf.on_floor)
		_wait(combo.active_steps + 1)
		assert_eq(_find_combos(), ["TIRABUZÓN"], "%d pixels" % distance)
		_wait(BEAT_STEPS)
		assert_true(_wolf.on_floor)
		assert_gt(_rival.x - start, 200 * PX)
	for character in CHARACTERS:
		for other in character.combos:
			if other != combo:
				assert_lt(other.knockback, combo.knockback, other.title)


func test_the_loop_throws_up_and_takes_it_away() -> void:
	_press_keys([2, 1])
	_get_close()
	var start := _wolf.x
	_press(1)
	assert_eq(_wolf.finisher, LOOP)
	_wait(20)
	assert_eq(_find_combos(), ["RIZO"])
	assert_false(_rival.on_floor)
	_wait(20)
	assert_true(_wolf.on_floor)
	assert_almost_eq(start - _wolf.x, 80 * PX, 2 * PX, "it goes back")


func test_the_loop_can_be_followed_in_the_air() -> void:
	_press_keys([2, 1])
	_get_close()
	_press(1)
	_wait(20)
	_advance(_jump())
	assert_eq(_wolf.velocity_y, -FightSimulation.JUMP_SPEED)
	assert_false(_wolf.has_air_jumped, "one key is only one jump")
	_wait(BEAT_STEPS - 22)
	for i in 2:
		_press(1)
		_wait(BEAT_STEPS - 1)
		assert_eq(_rival.air_hits, i + 1)
	_press(2)
	_wait(26)
	assert_true(_rival.on_floor, "sent down")


func test_the_storm_leaves_the_rival_dizzy() -> void:
	var combo := EAGLE.combos[STORM - 1]
	_press_keys([1, 1, 2])
	_get_close()
	_press(1)
	assert_eq(_wolf.finisher, STORM)
	_wait(combo.startup_steps + 1)
	assert_eq(_find_combos(), ["HURACÁN"])
	assert_eq(_rival.status, FighterState.Status.STUNNED)
	_wait(BEAT_STEPS - combo.startup_steps - 2)
	_get_close()
	_press(1)
	_wait(8)
	assert_eq(_rival.status, FighterState.Status.STUNNED, "a hit does not wake them up")
	_wait(combo.dizzy_steps)
	assert_eq(_rival.status, FighterState.Status.FREE)


func test_the_storm_can_be_blocked() -> void:
	_press_keys([1, 1, 2])
	_get_close()
	var guard := FighterCommand.new()
	guard.block = true
	_wait(20, guard)
	_press(1, guard)
	_wait(20, guard)
	assert_eq(_find_combos(), [])
	assert_ne(_rival.status, FighterState.Status.STUNNED)


func test_only_a_hit_in_the_air_lets_it_attack_while_it_falls() -> void:
	_wolf.x = 600 * PX
	_rival.x = 1600 * PX
	_advance(_jump())
	_wait(30)
	assert_gt(_wolf.velocity_y, 0)
	_press(1)
	assert_eq(_wolf.attack, 0)
	_wolf.is_carried = true
	assert_true(Flight.can_attack(_wolf))
	_wolf.is_gliding = true
	assert_false(Flight.can_attack(_wolf), "gliding is resting")
	_wait(60)
	assert_true(_wolf.on_floor)
	assert_false(_wolf.is_carried)


func test_it_only_turns_in_its_first_jump() -> void:
	_wolf.running = true
	_wolf.on_floor = false
	_wolf.velocity_y = 0
	assert_between(EagleFrames.get_turn_frame(_wolf), EagleFrames.TURN, EagleFrames.TURN + 4)
	_wolf.has_air_jumped = true
	assert_eq(EagleFrames.get_turn_frame(_wolf), -1)


func _jump() -> FighterCommand:
	var command := FighterCommand.new()
	command.jump = true
	return command
